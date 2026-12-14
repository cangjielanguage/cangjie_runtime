# Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

# toolchain for ohos_arm32 
set(CMAKE_SYSTEM_NAME Linux)

# platform
set(PLATFORM_NAME "ohos_arm32_cangjie")

# environment info
set(OS "linux")
set(OS_VER "ohos")
set(CPU_CORE "arm32")
set(CPU_FAMILY "arm")
set(CPU_TYPE "armarch8")
set(MEM_TYPE "mem")
set(BYTE_ORDER "le")
set(COMPILER "gnu")
set(FWD_PLATFORM "MCCA")

set(CMAKE_ASM_COMPILER_WORKS 1)
set(CMAKE_ASM_ABI_COMPILED 1)

string(TOLOWER "${CMAKE_HOST_SYSTEM_NAME}" cmake_host_system_name)
string(TOLOWER "${CMAKE_HOST_SYSTEM_PROCESSOR}" cmake_host_system_processor)
if("${cmake_host_system_processor}" MATCHES "arm64")
    set(cmake_host_system_processor aarch64)
endif()
if("${cmake_host_system_processor}" MATCHES "amd64")
    set(cmake_host_system_processor x86_64)
endif()
set(EXECUTABLE_EXTENSION)
if(CMAKE_HOST_SYSTEM_NAME MATCHES "Windows")
    set(EXECUTABLE_EXTENSION ".exe")
endif()
# build tools
set(CMAKE_C_COMPILER "$ENV{OHOS_ROOT}/prebuilts/clang/ohos/${cmake_host_system_name}-${cmake_host_system_processor}/llvm/bin/clang${EXECUTABLE_EXTENSION}")
set(CMAKE_ASM_COMPILER "$ENV{OHOS_ROOT}/prebuilts/clang/ohos/${cmake_host_system_name}-${cmake_host_system_processor}/llvm/bin/clang${EXECUTABLE_EXTENSION}")
set(CMAKE_CXX_COMPILER "$ENV{OHOS_ROOT}/prebuilts/clang/ohos/${cmake_host_system_name}-${cmake_host_system_processor}/llvm/bin/clang++${EXECUTABLE_EXTENSION}")
set(CMAKE_AR "$ENV{OHOS_ROOT}/prebuilts/clang/ohos/${cmake_host_system_name}-${cmake_host_system_processor}/llvm/bin/llvm-ar${EXECUTABLE_EXTENSION}")
set(CMAKE_RANLIB "$ENV{OHOS_ROOT}/prebuilts/clang/ohos/${cmake_host_system_name}-${cmake_host_system_processor}/llvm/bin/llvm-ranlib${EXECUTABLE_EXTENSION}")

# compile flags for common
option(CANGJIE_ENABLE_WERROR "Enable -Wall -Wextra warnings" ON)
set(CANGJIE_WARNING_FLAGS "-Wextra")
if(NOT CANGJIE_ENABLE_WERROR)
    set(CANGJIE_WARNING_FLAGS)
endif()
set(CMAKE_C_FLAGS
    "-Wdeprecated-copy -fno-strict-aliasing --param=ssp-buffer-size=4 \
     -std=c11 \
     -Wdate-time -Wformat=2 -Wswitch-default -Wunused \
     -Wcast-qual \
     -Wstrict-prototypes \
     -Wno-builtin-macro-redefined -D__DATE__= -D__TIME__= -D__TIMESTAMP__= -funwind-tables -fcolor-diagnostics \
     -fmerge-all-constants -Xclang -mllvm -Xclang -instcombine-lower-dbg-declare=0 -no-canonical-prefixes \
     -ffunction-sections -fno-short-enums --target=arm-linux-ohos ${CANGJIE_WARNING_FLAGS} -Wthread-safety \
     -fdata-sections -ffunction-sections -fno-omit-frame-pointer -g2 -ggnu-pubnames -fno-common -Wheader-hygiene \
     -Wstring-conversion -Wtautological-overlap-compare -Wframe-larger-than=10240 -fPIC -fgnu89-inline -Wfloat-equal -pipe -mfpu=neon -mfloat-abi=softfp -march=armv7-a"
)

set(CMAKE_CXX_FLAGS
    "-Wdeprecated-copy -fno-strict-aliasing --param=ssp-buffer-size=4 \
     -std=gnu++14 \
     -Wdate-time -Wformat=2 -Wswitch-default -Wunused \
     -Wcast-qual -Woverloaded-virtual -Wnon-virtual-dtor -Wdelete-non-virtual-dtor \
     -Wno-builtin-macro-redefined -D__DATE__= -D__TIME__= -D__TIMESTAMP__= -funwind-tables -fcolor-diagnostics \
     -fmerge-all-constants -Xclang -mllvm -Xclang -instcombine-lower-dbg-declare=0 -no-canonical-prefixes \
     -ffunction-sections -fno-short-enums --target=arm-linux-ohos ${CANGJIE_WARNING_FLAGS} -Wthread-safety \
     -fdata-sections -ffunction-sections -fno-omit-frame-pointer -g2 -ggnu-pubnames -fno-common -Wheader-hygiene \
     -Wstring-conversion -Wtautological-overlap-compare -Wframe-larger-than=10240 -fPIC -Wfloat-equal -fno-exceptions -pipe -mfpu=neon -mfloat-abi=softfp -march=armv7-a"
)

set(OHOS_INCLUDE "-I$ENV{OHOS_ROOT}/third_party/openssl/include")

set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} ${OHOS_INCLUDE} --sysroot=$ENV{OHOS_ROOT}/out/sdk/obj/third_party/musl/sysroot")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} ${OHOS_INCLUDE} --sysroot=$ENV{OHOS_ROOT}/out/sdk/obj/third_party/musl/sysroot")

if("${DEBUG_INFO}" STREQUAL "INFO")
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -g")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -g")
endif()

# if building stage is publish, add CMAKE_C_FLAGS
# if("${BUILDING_STAGE}" STREQUAL "publish")
#     set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -flto -fvisibility=default -fsanitize=cfi -fno-sanitize=cfi-nvcall,cfi-icall -mbranch-protection=pac-ret")
#     set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -flto -fvisibility=default -fsanitize=cfi -fno-sanitize=cfi-nvcall,cfi-icall -mbranch-protection=pac-ret")
# endif()

# compile flags for debug version only
if("${BUILDING_STAGE}" STREQUAL "asan")
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -fsanitize=address -fsanitize-recover=address")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -fsanitize=address -fsanitize-recover=address")
    set(CMAKE_C_FLAGS_DEBUG "-g")
    set(CMAKE_CXX_FLAGS_DEBUG "-g -gdwarf-4")
else()
    set(CMAKE_C_FLAGS_DEBUG "-g -Wframe-larger-than=2048")
    set(CMAKE_CXX_FLAGS_DEBUG "-g -Wframe-larger-than=2048 -gdwarf-4")
endif()

# compile flags for release version only
set(CMAKE_C_FLAGS_RELEASE "-D_FORTIFY_SOURCE=2 -O2")
set(CMAKE_CXX_FLAGS_RELEASE "-D_FORTIFY_SOURCE=2 -O2")

set(CMAKE_C_FLAGS_RELWITHDEBINFO "-g -D_FORTIFY_SOURCE=2 -O2")
set(CMAKE_CXX_FLAGS_RELWITHDEBINFO "-g -D_FORTIFY_SOURCE=2 -O2")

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

# compile definitions
# ohos platform openssl need specific OPENSSL_ARM32_PLATFORM macro
add_compile_definitions(
    "_LARGEFILE_SOURCE"
    "_FILE_OFFSET_BITS=32"
    "MRT_HARDWARE_PLATFORM=MRT_ARM"
    "VOS_WORDSIZE=32"
    "TLS_COMMON_DYNAMIC"
    "CANGJIE"
    "OPENSSL_ARM32_PLATFORM"
    "__OHOS__"
    "MRT_LINUX"
)

# link flags
set(CMAKE_SHARED_LINKER_FLAGS
    "-Wl,-Bsymbolic \
    -Wl,--no-undefined \
    -rdynamic \
    -Wl,-z,noexecstack \
    -Wl,-z,relro \
    -Wl,-z,now \
    -Wl,--hash-style=gnu \
    -lpthread"
)

# ar flags
set(CMAKE_C_CREATE_STATIC_LIBRARY "<CMAKE_AR> rcD <TARGET> <OBJECTS>")
