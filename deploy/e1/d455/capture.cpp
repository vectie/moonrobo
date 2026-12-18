// ELF camera adapter. All geometry is in the optical frame of the rectified
// color image. The camera-to-robot transform is measured separately.
#include <librealsense2/rs.hpp>
#include <librealsense2/rsutil.h>
#include <turbojpeg.h>
#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <vector>

namespace {
constexpr int width = 640, height = 480, fps = 30, pixels = width * height;
using Ray = std::array<float, 3>;
using Pixel = std::array<int, 2>;

struct Registration {
    rs2_intrinsics color;
    rs2_extrinsics pose;
    std::vector<Pixel> source;
    std::vector<Ray> rays;
    std::vector<unsigned char> rgb;
    std::vector<uint16_t> mm;

    Registration(rs2::video_stream_profile depth, rs2::video_stream_profile video)
        : color(video.get_intrinsics()), pose(depth.get_extrinsics_to(video)),
          source(pixels), rays(pixels), rgb(3 * pixels), mm(pixels) {
        const auto intr = depth.get_intrinsics();
        // Cache both lens mappings. A depth ray needs only range scaling
        // and translation after rotation into the color coordinate frame.
        for (int i = 0; i < pixels; ++i) {
            const float uv[] = {float(i % width), float(i / width)};
            float r[3];
            rs2_deproject_pixel_to_point(r, &intr, uv, 1);
            for (int k = 0; k < 3; ++k)
                rays[i][k] = pose.rotation[k] * r[0] + pose.rotation[k+3] * r[1] + pose.rotation[k+6];
            const float ideal[] = {(uv[0]-color.ppx)/color.fx, (uv[1]-color.ppy)/color.fy, 1};
            float raw[2];
            rs2_project_point_to_pixel(raw, &color, ideal);
            source[i] = {int(std::round(raw[0])), int(std::round(raw[1]))};
        }
    }

    void match(const rs2::video_frame &video, const rs2::depth_frame &depth) {
        const auto *image = static_cast<const uint8_t *>(video.get_data());
        const auto *z16 = static_cast<const uint16_t *>(depth.get_data());
        const float units = depth.get_units();
        const int image_step = video.get_stride_in_bytes();
        const int depth_step = depth.get_stride_in_bytes()/2;
        std::fill(mm.begin(), mm.end(), 0);
        for (int i = 0; i < pixels; ++i) {
            auto [u,v] = source[i];
            if (unsigned(u) >= width || unsigned(v) >= height) {
                std::fill_n(rgb.data()+3*i, 3, 0);
            } else {
                std::copy_n(image + image_step*v + 3*u, 3, rgb.data()+3*i);
            }
            const float d = units * z16[(i / width) * depth_step + i % width];
            if (d == 0) continue;
            const auto &r = rays[i];
            const float z = d*r[2] + pose.translation[2];
            if (z <= 0 || z > 65.535f) continue;
            const int x = std::round(color.ppx + color.fx*(d*r[0] + pose.translation[0])/z);
            const int y = std::round(color.ppy + color.fy*(d*r[1] + pose.translation[1])/z);
            if (unsigned(x) >= width || unsigned(y) >= height) continue;
            auto &pixel = mm[width*y+x];
            const auto sample = static_cast<uint16_t>(std::round(1000*z));
            if (!pixel || sample < pixel) pixel = sample;
        }
    }
};

template<size_t N> void numbers(std::ostream &out, const float (&values)[N]) {
    out << "[";
    for (size_t i=0; i<N; ++i) out << (i ? "," : "") << values[i];
    out << "]";
}

void intrinsics(std::ostream &out, const rs2_intrinsics &i) {
    out << "{\"fx\":" << i.fx << ",\"fy\":" << i.fy << ",\"cx\":" << i.ppx << ",\"cy\":" << i.ppy
        << ",\"distortion\":\"" << i.model << "\",\"coefficients\":";
    numbers(out, i.coeffs);
    out << "}";
}

void capture(int count, const std::filesystem::path &dir) {
    rs2::pipeline pipe;
    rs2::config cfg;
    cfg.enable_stream(RS2_STREAM_COLOR, width, height, RS2_FORMAT_RGB8, fps);
    cfg.enable_stream(RS2_STREAM_DEPTH, width, height, RS2_FORMAT_Z16, fps);
    const auto active = pipe.start(cfg);
    auto color = active.get_stream(RS2_STREAM_COLOR).as<rs2::video_stream_profile>();
    auto depth = active.get_stream(RS2_STREAM_DEPTH).as<rs2::video_stream_profile>();
    Registration reg(depth, color);
    std::ofstream profile(dir/"profile.json");
    profile << std::setprecision(12) << "{\"width\":" << width << ",\"height\":" << height
            << ",\"rectified\":true,\"color\":";
    intrinsics(profile, reg.color);
    profile << ",\"depth\":";
    intrinsics(profile, depth.get_intrinsics());
    profile << ",\"depth_to_color_rotation_column_major\":";
    numbers(profile, reg.pose.rotation);
    profile << ",\"depth_to_color_m\":";
    numbers(profile, reg.pose.translation);
    profile << ",\"unit_m\":" << active.get_device().first<rs2::depth_sensor>().get_depth_scale() << "}\n";
    profile.close();
    std::ofstream log(dir/"pairs.csv");
    log << "camera_us,depth_us,color_frame,depth_frame,registration_us\n";
    if (!log || !profile) throw std::runtime_error("Cannot write RGB-D directory");

    auto encoder = tjInitCompress();
    unsigned char *jpeg = nullptr;
    unsigned long size = 0;
    long long last_color = 0, last_depth = 0;
    int skipped = 0;
    std::printf("#tb 0: 1/1000000\n");
    for (int index = 0; index < count;) {
        const auto frames = pipe.wait_for_frames();
        const auto c = frames.get_color_frame();
        const auto d = frames.get_depth_frame();
        // During startup the SDK may pair new color with the same stale
        // depth several times. Publish only fresh, time-matched pairs.
        const auto tc = std::llround(c.get_timestamp()*1000);
        const auto td = std::llround(d.get_timestamp()*1000);
        if (c.get_frame_timestamp_domain() != RS2_TIMESTAMP_DOMAIN_GLOBAL_TIME ||
            d.get_frame_timestamp_domain() != RS2_TIMESTAMP_DOMAIN_GLOBAL_TIME ||
            tc <= last_color || td <= last_depth || std::abs(tc-td) > 16666 ||
            c.get_frame_number() < 60) {
            if (++skipped > 240) throw std::runtime_error("No synchronized RGB-D stream");
            continue;
        }
        last_color = tc;
        last_depth = td;
        const auto start = std::chrono::steady_clock::now();
        reg.match(c,d);
        const auto elapsed = std::chrono::steady_clock::now()-start;
        std::ofstream output(dir/(std::to_string(tc)+".z16"), std::ios::binary);
        output.write(reinterpret_cast<const char *>(reg.mm.data()), pixels*2);
        output.close();
        if (!output) throw std::runtime_error("Cannot save registered depth");
        log << tc << ',' << td << ',' << c.get_frame_number() << ',' << d.get_frame_number()
            << ',' << std::chrono::duration_cast<std::chrono::microseconds>(elapsed).count() << std::endl;
        if (tjCompress2(encoder, reg.rgb.data(), width, 0, height, TJPF_RGB, &jpeg, &size,
                        TJSAMP_420, 65, TJFLAG_FASTDCT) != 0)
            throw std::runtime_error(tjGetErrorStr2(encoder));
        // Same PTS and length framing as the existing MoonRobo JPEG relay.
        std::printf("0, %lld, %lld, 33333, %lu, 0, depth_us=%lld\n", tc, tc, size, td);
        if (std::fwrite(jpeg,1,size,stdout) != size || std::fflush(stdout)) break;
        ++index;
    }
    tjFree(jpeg);
    tjDestroy(encoder);
    pipe.stop();
}
}

int main(int argc, char **argv) try {
    if (argc != 3) throw std::runtime_error("usage: capture FRAMES DEPTH_DIRECTORY");
    capture(std::stoi(argv[1]), argv[2]);
    return 0;
} catch (const std::exception &e) {
    std::cerr << e.what() << "\n";
    return 1;
}
