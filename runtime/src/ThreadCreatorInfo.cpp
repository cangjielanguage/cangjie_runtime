// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include "ThreadCreatorInfo.h"

#include "Base/Macros.h"
#include "Common/StackType.h"
#include "Mutator/Mutator.h"
#include "ObjectModel/MFuncdesc.inline.h"
#include "UnwindStack/PrintStackInfo.h"
#include "UnwindStack/StackMetadataHelper.h"
#ifdef _WIN64
#include "Common/Runtime.h"
#include "UnwindWin.h"
#endif

namespace MapleRuntime {

namespace {

// Bounded unwind: walk from the current (MCC entry) frame and stop at the first MANAGED
// frame. The loop body mirrors PrintStackInfo::FillInStackTrace (including the _WIN64
// UnwindToCallerContext variant and the classification-state updates that
// AnalyseAndSetFrameType depends on) but stops at the first managed frame; the base
// constructor's usual 32-entry reserve is the only allocation on this path.
class BoundedStackInfo : public PrintStackInfo {
public:
    explicit BoundedStackInfo(FrameAddress* dispatcherFA) : PrintStackInfo(), dispatcherFA(dispatcherFA) {}

    void FillInStackTrace() override
    {
        constexpr uint32_t kMaxUnwindSteps = 16; // Preserve the original unwind budget.
        uint32_t steps = 0;
        UnwindContext uwContext;
        // Top unwind context can only be runtime or Cangjie context.
        CheckTopUnwindContextAndInit(uwContext);
        while (!uwContext.frameInfo.mFrame.IsAnchorFrame(anchorFA)) {
            // The fast-path dispatcher adds one runtime frame to the old path.
            // Do not charge that implementation frame to the original budget.
            if (uwContext.frameInfo.mFrame.GetFA() != dispatcherFA) {
                if (steps >= kMaxUnwindSteps) {
                    return; // give up
                }
                ++steps;
            }
            AnalyseAndSetFrameType(uwContext);
            FrameType currentFrameType = uwContext.frameInfo.GetFrameType();
            if (currentFrameType == FrameType::MANAGED) {
                stack.emplace_back(uwContext.frameInfo); // into the reserved base vector
                return; // stop at the first managed frame
            }
#ifdef INTERPRETER_ENABLED
            if (currentFrameType == FrameType::INTERPRETER) {
                return; // the immediate caller is interpreted: give up, do not fall through
            }
#endif
            UnwindContext caller;
            lastFrameType = uwContext.frameInfo.GetFrameType();
#ifndef _WIN64
            if (!uwContext.UnwindToCallerContext(caller)) {
#else
            if (!uwContext.UnwindToCallerContext(caller, uwCtxStatus)) {
#endif
                return; // give up
            }
            uwContext = caller;
        }
    }

    FrameInfo* FirstManagedFrame()
    {
        auto& frames = GetStack();
        return frames.empty() ? nullptr : &frames.front();
    }
private:
    FrameAddress* dispatcherFA;
};

ATTR_NO_INLINE CreatorFrameInfo CaptureCreatorWithUnwind(FrameAddress* dispatcherFA)
{
    // The parent thread's unwind context must be RELIABLE, otherwise give up (thread
    // creation itself is unchanged).
    Mutator* mutator = Mutator::GetMutator();
    if (mutator == nullptr ||
        mutator->GetUnwindContext().GetUnwindContextStatus() != UnwindContextStatus::RELIABLE) {
        return CreatorFrameInfo{};
    }

    BoundedStackInfo stackInfo(dispatcherFA);
    stackInfo.FillInStackTrace();
    FrameInfo* frame = stackInfo.FirstManagedFrame();
    if (frame == nullptr) {
        return CreatorFrameInfo{}; // stop rules: interpreter caller / anchor / unwind failure / bound
    }

    // Verbatim copy of the frame's identity triple (see CreatorFrameInfo).
    CreatorFrameInfo info;
    info.ip = reinterpret_cast<uintptr_t>(frame->mFrame.GetIP());
    info.funcStart = reinterpret_cast<uintptr_t>(frame->GetFuncStartPC());
    info.funcDesc = reinterpret_cast<uint64_t>(StackMetadataHelper::ResolveFuncDesc(*frame));
    if (info.funcDesc == 0) {
        return CreatorFrameInfo{}; // cannot resolve the descriptor: give up
    }
    return info;
}
} // namespace

#ifdef _WIN64
CreatorFrameInfo CaptureCreator(uintptr_t entryPC, uintptr_t entrySP)
#else
CreatorFrameInfo CaptureCreator(FrameAddress* entryFA)
#endif
{
    Mutator* mutator = Mutator::GetMutator();
    if (mutator == nullptr ||
        mutator->GetUnwindContext().GetUnwindContextStatus() != UnwindContextStatus::RELIABLE) {
        return {};
    }
#ifdef _WIN64
    // The Windows builtin frame address need not point to the saved RBP slot.
    const FrameInfo entryFrame = GetCurFrameInfo(Runtime::Current().GetWinModuleManager(), entryPC, entrySP);
    const auto* entryFA = entryFrame.mFrame.GetFA();
    if (entryFA == nullptr) {
        return {};
    }
    const MachineFrame caller(entryFA->callerFrameAddress, entryFA->returnAddress);
    if (caller.GetFA() == nullptr || caller.GetIP() == nullptr) {
        return {};
    }
    if (caller.IsUnsupportedFrameForCreatorCapture()) {
        Uptr dispatcherPC = 0;
        Uptr dispatcherSP = 0;
        GetContextWin64(&dispatcherPC, &dispatcherSP);
        const FrameInfo dispatcher =
            GetCurFrameInfo(Runtime::Current().GetWinModuleManager(), dispatcherPC, dispatcherSP);
        return CaptureCreatorWithUnwind(dispatcher.mFrame.GetFA());
    }
    FrameInfo frame(caller, FrameType::MANAGED);
    // The direct caller has passed the special-frame checks above. Reuse the
    // existing Windows resolver to populate startProc and the managed FA.
    UnwindContextStatus status = UnwindContextStatus::RELIABLE;
    if (!entryFrame.mFrame.UnwindToCallerMachineFrame(frame, status)) {
        return {};
    }
    frame.SetFrameType(FrameType::MANAGED);
#else
    if (entryFA == nullptr) {
        return {};
    }
    // Use the existing single-frame extraction. In particular,
    // preserve its saved-return-PC representation and platform PAC handling.
    const MachineFrame entry(entryFA, nullptr);
    MachineFrame caller;
    if (!entry.UnwindToCallerMachineFrame(caller)) {
        return {};
    }
    if (caller.GetFA() == nullptr || caller.GetIP() == nullptr) {
        return {};
    }
    if (caller.IsUnsupportedFrameForCreatorCapture()) {
        return CaptureCreatorWithUnwind(static_cast<FrameAddress*>(__builtin_frame_address(0)));
    }
    FrameInfo frame(caller, FrameType::MANAGED);
#endif
    if (frame.mFrame.IsAnchorFrame(mutator->GetUnwindContext().anchorFA)) {
        return {};
    }
    auto* funcDesc = StackMetadataHelper::ResolveFuncDesc(frame);
    if (funcDesc == nullptr) {
        return {};
    }
    CreatorFrameInfo result;
    result.ip = reinterpret_cast<uintptr_t>(frame.mFrame.GetIP());
    result.funcStart = reinterpret_cast<uintptr_t>(frame.GetFuncStartPC());
    result.funcDesc = reinterpret_cast<uint64_t>(funcDesc);
    return result;
}

} // namespace MapleRuntime
