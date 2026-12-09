# Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
# This source file is part of the Cangjie project, licensed under Apache-2.0
# with Runtime Library Exception.
#
# See https://cangjie-lang.cn/pages/LICENSE for license information.

set(SRC_LIST
    "Allocator.cpp"
    "MemMap.cpp"
    "RegionFreeSlotList.cpp"
    "LocalObjectAllocator.cpp"
    "RegionSpace.cpp"
    "RegionManager.cpp"
    "CartesianTree.cpp"
)

if (MRT_GENERATIONAL_GC_ENABLED)
    list(APPEND SRC_LIST "MixedRegionSpace/MixedRegionManager.cpp")
endif()

include_directories(${CMAKE_CURRENT_SOURCE_DIR}/../)
add_library(Allocator STATIC ${SRC_LIST})
