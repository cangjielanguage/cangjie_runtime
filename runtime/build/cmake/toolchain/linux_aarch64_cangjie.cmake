# Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

# platform
set(PLATFORM_NAME "linux_aarch64_cangjie")

# environment info
set(OS "linux")

set(CPU_CORE "arm64")
set(CPU_FAMILY "arm")
set(CPU_TYPE "armarch8")
set(MEM_TYPE "mem")
set(BYTE_ORDER "le")
set(COMPILER "gnu")
set(ELF_CLASS "ELF64")

# build tools
set(CMAKE_C_COMPILER "clang")
set(CMAKE_CXX_COMPILER "clang++")
set(CMAKE_LINKER "ld")
set(CMAKE_AR "ar")
set(CMAKE_STRIP "strip")
set(CMAKE_NM "nm")
set(CMAKE_OBJCOPY "objcopy")
set(CMAKE_OBJDUMP "objdump")
set(CMAKE_ASM_COMPILER "${CMAKE_C_COMPILER}")

# compile flags
option(CANGJIE_ENABLE_WERROR "Enable -Wall -Wextra warnings" ON)
set(CANGJIE_WARNING_FLAGS "-Wall -Wextra")
if(NOT CANGJIE_ENABLE_WERROR)
    set(CANGJIE_WARNING_FLAGS)
endif()
set(CMAKE_C_FLAGS
    "-D_FORTIFY_SOURCE=2 \
    -O2 \
    ${CANGJIE_WARNING_FLAGS} \
    -Wfloat-equal \
    -Wvla \
    -Wswitch-default \
    -Wshadow \
    -Wunused \
    -Wundef \
    -Wdate-time \
    -Wformat=2 \
    -Wcast-qual \
    -Wstrict-prototypes \
    -std=c11 \
    -fgnu89-inline \
    -fno-common \
    -fno-strict-aliasing \
    -fno-builtin \
    -fno-omit-frame-pointer \
    -mlittle-endian \
    -march=armv8-a \
    -mtune=cortex-a72 \
    -pipe \
    -Wframe-larger-than=10240 \
    -fPIC \
    -fstack-protector-strong \
    --param=ssp-buffer-size=4 \
    -fsigned-char \
    -mno-outline-atomics"
)

set(CMAKE_CXX_FLAGS
    "-D_FORTIFY_SOURCE=2 \
    -O2 \
    ${CANGJIE_WARNING_FLAGS} \
    -Wfloat-equal \
    -Wvla \
    -Wswitch-default \
    -Wshadow \
    -Wunused \
    -Wundef \
    -Wdate-time \
    -Wformat=2 \
    -Wcast-qual \
    -Woverloaded-virtual \
    -Wnon-virtual-dtor \
    -Wdelete-non-virtual-dtor \
    -std=gnu++14 \
    -fno-common \
    -fno-strict-aliasing \
    -fno-builtin \
    -fno-omit-frame-pointer \
    -mlittle-endian \
    -march=armv8-a \
    -mtune=cortex-a72 \
    -pipe \
    -Wframe-larger-than=10240 \
    -fPIC \
    -fstack-protector-strong \
    --param=ssp-buffer-size=4 \
    -fno-exceptions \
    -fsigned-char \
    -mno-outline-atomics"
)

if("${DEBUG_INFO}" STREQUAL "INFO")
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -g")
    set(CMAKE_CXX_FLAGS "${CMAKE_C_FLAGS} -g")
endif()

# Attention we need to clear CMAKE_C_FLAGS_DEBUG and CMAKE_C_FLAGS_RELEASE
# otherwise cmake will add some default compile option which we may not want

# compile flags for debug version only
if("${BUILDING_STAGE}" STREQUAL "asan")
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -fsanitize=address -fsanitize-recover=address")
    set(CMAKE_C_FLAGS_DEBUG "-g")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -fsanitize=address -fsanitize-recover=address")
    set(CMAKE_CXX_FLAGS_DEBUG "-g -gdwarf-4")
else()
    set(CMAKE_C_FLAGS_DEBUG "-g -Wframe-larger-than=2048")
    set(CMAKE_CXX_FLAGS_DEBUG "-g -Wframe-larger-than=2048 -gdwarf-4")
endif()

# compile flags for release version only
set(CMAKE_C_FLAGS_RELEASE "")
set(CMAKE_CXX_FLAGS_RELEASE "")

# assemble flags
set(CMAKE_ASM_FLAGS
    "${CMAKE_C_FLAGS}"
)

# Attention we need to clear CMAKE_ASM_FLAGS_DEBUG and CMAKE_ASM_FLAGS_RELEASE
# otherwise cmake will add some default compile option which we may not want

# assemble flags for debug version only
set(CMAKE_ASM_FLAGS_DEBUG "")

# assemble flags for release version only
set(CMAKE_ASM_FLAGS_RELEASE "")

set(CMAKE_C_FLAGS_RELWITHDEBINFO "-g -D_FORTIFY_SOURCE=2 -O2")
set(CMAKE_CXX_FLAGS_RELWITHDEBINFO "-g -D_FORTIFY_SOURCE=2 -O2")

# compile definitions
add_compile_definitions(
   "GLIBC_VERSION_CODE"
   "MRT_HARDWARE_PLATFORM=MRT_ARM"
   "VOS_WORDSIZE=64"
   "VOS_BUILD_RELEASE"
   "TLS_COMMON_DYNAMIC"
   "CANGJIE"
   "MRT_LINUX"
)

# link flags
set(CMAKE_SHARED_LINKER_FLAGS
    "-Wl,-Bsymbolic \
    -Wl,--no-undefined \
    -rdynamic \
    -Wl,-EL \
    -Wl,-z,relro,-z,noexecstack \
    -Wl,-z,now \
    -lpthread"
)

# ar flags
set(CMAKE_C_CREATE_STATIC_LIBRARY "<CMAKE_AR> rcD <TARGET> <OBJECTS>")

