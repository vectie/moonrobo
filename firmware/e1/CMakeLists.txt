cmake_minimum_required(VERSION 3.16)
project(moonrobo_e1_core LANGUAGES C)

# Configure the directory produced by scripts/stage_e1_core.mbtx.
add_executable(e1_core e1_core.c clock.c input.c runtime.c env.c utf.c backtrace.c)
target_include_directories(e1_core PRIVATE .)
target_compile_features(e1_core PRIVATE c_std_11)
target_compile_options(e1_core PRIVATE -fwrapv -fno-strict-aliasing -ffp-contract=off)
target_link_libraries(e1_core PRIVATE m)

enable_testing()
foreach(scenario IN ITEMS normal stop blocked)
  add_test(NAME bench-${scenario} COMMAND e1_core bench ${scenario})
endforeach()
