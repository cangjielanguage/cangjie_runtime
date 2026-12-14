# Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

# Toolchain
set(CMAKE_SYSTEM_NAME Linux)
string(TOLOWER "${CMAKE_HOST_SYSTEM_NAME}" cmake_host_system_name)
set(ANDROID_ROOT "$ENV{ANDROID_ROOT}")
set(ANDROID_ARCH "$ENV{ANDROID_ARCH}")
set(ANDROID_OS "linux")
set(ANDROID_TARGET_API "$ENV{ANDROID_TARGET_API}")
set(CMAKE_C_COMPILER "${ANDROID_ROOT}/llvm/prebuilt/${cmake_host_system_name}-x86_64/bin/${ANDROID_ARCH}-${ANDROID_OS}-${ANDROID_TARGET_API}-clang")
set(CMAKE_ASM_COMPILER "${ANDROID_ROOT}/llvm/prebuilt/${cmake_host_system_name}-x86_64/bin/${ANDROID_ARCH}-${ANDROID_OS}-${ANDROID_TARGET_API}-clang")
set(CMAKE_CXX_COMPILER "${ANDROID_ROOT}/llvm/prebuilt/${cmake_host_system_name}-x86_64/bin/${ANDROID_ARCH}-${ANDROID_OS}-${ANDROID_TARGET_API}-clang++")
set(CMAKE_AR "${ANDROID_ROOT}/llvm/prebuilt/${cmake_host_system_name}-x86_64/bin/llvm-ar")
set(CMAKE_RANLIB "${ANDROID_ROOT}/llvm/prebuilt/${cmake_host_system_name}-x86_64/bin/llvm-ranlib")

set(OS "linux")
set(CPU_FAMILY "arm")
set(CPU_CORE "arm32")
set(PLATFORM_NAME "android_arm_cangjie")
# The compile flags for common
option(CANGJIE_ENABLE_WERROR "Enable -Wall -Wextra warnings" ON)
set(CANGJIE_WARNING_FLAGS "-Wall -Wextra")
if(NOT CANGJIE_ENABLE_WERROR)
    set(CANGJIE_WARNING_FLAGS)
endif()
set(CMAKE_C_FLAGS
    "${CANGJIE_WARNING_FLAGS} \
    -Wformat=2 \
    -Wpointer-arith \
    -Wdate-time \
    -Wfloat-equal \
    -Wswitch-default \
    -Wshadow \
    -Wvla \
    -Wunused \
    -Wundef \
    -Wcast-qual \
    -Wstrict-prototypes \
    -m32 \
    -std=c11 \
    -fno-strict-aliasing \
    -fno-omit-frame-pointer \
    -fgnu89-inline \
    -fsigned-char \
    -fno-common \
    -fno-exceptions \
    -fno-rtti \
    -fstack-protector-strong \
    -Wframe-larger-than=10240 \
    -fPIC \
    -pipe \
    -mfpu=neon -mfloat-abi=softfp -march=armv7-a"
)

set(CMAKE_CXX_FLAGS
    "${CANGJIE_WARNING_FLAGS} \
    -Wformat=2 \
    -Wpointer-arith \
    -Wdate-time \
    -Wfloat-equal \
    -Wswitch-default \
    -Wshadow \
    -Wvla \
    -Wunused \
    -Wundef \
    -Wcast-qual \
    -Woverloaded-virtual \
    -Wnon-virtual-dtor \
    -Wdelete-non-virtual-dtor \
    -m32 \
    -std=gnu++14 \
    -fno-strict-aliasing \
    -fno-omit-frame-pointer \
    -fsigned-char \
    -fno-common \
    -fno-exceptions \
    -fno-rtti \
    -fstack-protector-strong \
    -Wframe-larger-than=10240 \
    -fPIC \
    -pipe \
    -mfpu=neon -mfloat-abi=softfp -march=armv7-a"
)

add_compile_definitions(
    "_LARGEFILE_SOURCE"
    "_FILE_OFFSET_BITS=32"
    "MRT_HARDWARE_PLATFORM=MRT_ARM"
    "VOS_WORDSIZE=32"
    "__WORDSIZE=32"
    "TLS_COMMON_DYNAMIC"
    "CANGJIE"
    "MRT_LINUX"
    "__ANDROID__"
)

# The link flags
set(CMAKE_SHARED_LINKER_FLAGS
    "-Wl,-Bsymbolic \
    -Wl,--no-undefined \
    -rdynamic \
    -lboundscheck \
    -Wl,-z,noexecstack \
    -Wl,-z,relro \
    -Wl,-z,now"
)

# The ar flags
set(CMAKE_C_CREATE_STATIC_LIBRARY "<CMAKE_AR> rcD <TARGET> <OBJECTS>")
