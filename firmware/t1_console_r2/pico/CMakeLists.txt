cmake_minimum_required(VERSION 3.17)
set(PICO_BOARD adafruit_feather_rp2040 CACHE STRING "R2 carrier controller" FORCE)
set(PICO_NO_PICOTOOL 1 CACHE BOOL "" FORCE)
set(PICO_SDK_FETCH_FROM_GIT OFF CACHE BOOL "" FORCE)
include("${PICO_SDK_PATH}/pico_sdk_init.cmake")
project(t1_console_r2 LANGUAGES C CXX ASM)
pico_sdk_init()

if(NOT PICO_SDK_VERSION_STRING VERSION_EQUAL "2.3.1")
    message(FATAL_ERROR "T1 R2 expects Pico SDK 2.3.1 with its TinyUSB submodule")
endif()
if(NOT TARGET pico_stdio_usb)
    message(FATAL_ERROR "Pico SDK TinyUSB is missing. Initialize lib/tinyusb.")
endif()

option(T1_USE_TFT "Drive the R2 SPI status screen" ON)
add_executable(t1_console_r2 main.c console.c)
if(T1_USE_TFT)
    target_sources(t1_console_r2 PRIVATE display.c)
    target_compile_definitions(t1_console_r2 PRIVATE T1_USE_TFT=1)
    set(console_usb_product "T1 R2")
    set(console_program "Vectie T1 Console R2")
else()
    set(console_usb_product "Robot Console R01")
    set(console_program "Vectie Robot Console Input R01")
endif()
target_compile_features(t1_console_r2 PRIVATE c_std_11)
target_compile_options(t1_console_r2 PRIVATE -Wall -Wextra)
target_compile_definitions(t1_console_r2 PRIVATE
    PICO_STDIO_USB_ENABLE_IRQ_BACKGROUND_TASK=0
    PICO_STDIO_USB_ENABLE_RESET_VIA_BAUD_RATE=0
    PICO_STDIO_USB_ENABLE_RESET_VIA_VENDOR_INTERFACE=0
    CFG_TUD_CDC_TX_BUFSIZE=128
    USBD_MANUFACTURER="Vectie"
    USBD_PRODUCT="${console_usb_product}"
)
target_link_libraries(t1_console_r2 PRIVATE pico_stdlib pico_unique_id hardware_adc hardware_i2c)
if(T1_USE_TFT)
    target_link_libraries(t1_console_r2 PRIVATE hardware_spi)
endif()
pico_enable_stdio_uart(t1_console_r2 0)
pico_enable_stdio_usb(t1_console_r2 1)
pico_set_program_name(t1_console_r2 "${console_program}")
pico_set_program_version(t1_console_r2 "2")
