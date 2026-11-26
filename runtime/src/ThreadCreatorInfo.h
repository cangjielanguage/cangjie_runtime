// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#ifndef MRT_THREAD_CREATOR_INFO_H
#define MRT_THREAD_CREATOR_INFO_H

#include <cstdint>

#include "schedule.h"

namespace MapleRuntime {

#ifndef _WIN64
struct FrameAddress;
#endif

// Identity of the creator frame: the same three values an ordinary frame's pcArray
// triple carries (ip / funcStart / funcDesc; see StackInfo.cpp
// ExtractLiteFrameInfoFromStack for how ordinary frames store them), captured verbatim
// at spawn time on the
// parent thread, copied into the child cjthread's tail fields before publish, and
// copied again into the exception's pcArray at fill time. Pure values: no runtime-owned
// memory, no lifetime coupling with any thread; the funcDesc points into module memory
// and therefore shares the module-lifetime semantics of every ordinary frame triple.
struct CreatorFrameInfo {
    uintptr_t ip;         // call-site return address (the spawn call instruction); 0 = not captured
    uintptr_t funcStart;  // creator function start (stack-map lookup base)
    uint64_t funcDesc;    // creator frame FuncDesc pointer value
};

// Captures the first managed creator frame, using the direct caller when possible.
// The entry context must be sampled in the MCC entry itself.
// Returns an empty triple for unsupported frames, an unreliable context, the
// unwind boundary or an unresolved FuncDesc. Special callers use bounded unwind
// with the original frame classification and interpreter stop rules.
#ifdef _WIN64
CreatorFrameInfo CaptureCreator(uintptr_t entryPC, uintptr_t entrySP);
#else
CreatorFrameInfo CaptureCreator(FrameAddress* entryFA);
#endif

// Returns the current cjthread's creator frame; ip == 0 when absent
// (main/CFFI threads, capture given up, or non-spawn creation paths).
CreatorFrameInfo CJThreadGetCreatorFrame();

} // namespace MapleRuntime

#ifdef __cplusplus
extern "C" {
#endif

// Runtime-internal creation helper used only by the two MCC entries. Kept out of the
// public schedule.h. creatorFrame points to a parent-stack CreatorFrameInfo (or nullptr):
// the three values are copied into the child's tail fields inside this synchronous call
// before publish; the pointer itself is never stored (the parent stack object dies on
// return). Defined in cjthread.cpp where struct CJThread is visible.
CJThreadHandle CJThreadNewWithCreatorFrameInfo(ScheduleHandle schedule, const struct CJThreadAttr *attrUser,
                                               CJThreadFunc func, const void *argStart, unsigned int argSize,
                                               CJThreadCreateSource createSource, const void *creatorFrame);

#ifdef __cplusplus
}
#endif

#endif // MRT_THREAD_CREATOR_INFO_H
