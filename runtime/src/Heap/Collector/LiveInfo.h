// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#ifndef MRT_LIVE_INFO_H
#define MRT_LIVE_INFO_H
#include "Base/ImmortalWrapper.h"
#include "Base/Log.h"
#include "Base/MemUtils.h"
#include "Base/SysCall.h"
#if MRT_ENABLE_GENERATIONAL_GC
#include "Heap/GenerationalGC/ObjectForwardingTable.h"
#endif
#include "Heap/Allocator/RegionFreeSlotList.h"
#include "Heap/Heap.h"
#if defined(__linux__) || defined(hongmeng) || defined(__APPLE__)
#include <sys/mman.h>
#endif

namespace MapleRuntime {
constexpr size_t kBitsPerByte = 8;
constexpr size_t kMarkedBytesPerBit = 8;
constexpr size_t kBitsPerWord = sizeof(uint64_t) * kBitsPerByte;
class RegionInfo;
struct RegionBitmap {
    static constexpr uint8_t factor = 16;
    std::atomic<uint16_t> partLiveBytes[factor];
    std::atomic<size_t> liveBytes;
    // 1 bit marks the 64 bits in region.
    // element count = region size / (8 * 64) = region size / 512, should be dynamically decided at runtime.
    std::atomic<size_t> wordCnt;
    std::atomic<uint64_t> markWords[0];

    static size_t GetRegionBitmapSize(size_t regionSize)
    {
        return sizeof(RegionBitmap) + ((regionSize / (kMarkedBytesPerBit * kBitsPerWord)) * sizeof(uint64_t));
    }

    struct BitMaskInfo {
        size_t headWordIdx;
        uint64_t headMaskBits;
        size_t tailWordCnt; // count of mask words excludes the start mask
        uint64_t lastMaskBits;
    };

    static void GetBitMaskInfo(size_t start, size_t byteCnt, BitMaskInfo& maskInfo)
    {
        size_t headWordIdx = (start / kMarkedBytesPerBit) / kBitsPerWord;
        size_t headMaskBitStart = (start / kMarkedBytesPerBit) % kBitsPerWord;
        maskInfo.headWordIdx = headWordIdx;

        size_t headBitCnt = kBitsPerWord - headMaskBitStart;
        size_t maskBitCnt = byteCnt / kMarkedBytesPerBit;
        if (maskBitCnt >= headBitCnt) {
            size_t tailBitCnt = maskBitCnt - headBitCnt;
            size_t tailWordCnt = (tailBitCnt + kBitsPerWord - 1) / kBitsPerWord;
            size_t lastBitCnt = tailBitCnt % kBitsPerWord;
            uint64_t lastMaskBits = (static_cast<uint64_t>(1) << lastBitCnt) - 1;
            maskInfo.headMaskBits = ~((static_cast<uint64_t>(1) << headMaskBitStart) - 1);
            maskInfo.tailWordCnt = tailWordCnt;
            maskInfo.lastMaskBits = lastMaskBits;
        } else {
            size_t headMaskBitEnd = headMaskBitStart + maskBitCnt;
            uint64_t headMaskBits = (static_cast<uint64_t>(1) << headMaskBitEnd) - 1;
            maskInfo.headMaskBits = (headMaskBits >> headMaskBitStart) << headMaskBitStart;
            maskInfo.tailWordCnt = 0;
            maskInfo.lastMaskBits = 0;
        }
    }

    bool ApplyBitMaskInfo(const BitMaskInfo& maskInfo, size_t byteCnt, size_t regionSize, bool markHeadOnly)
    {
        uint64_t old = markWords[maskInfo.headWordIdx].load();
        bool isMarked = ((old & maskInfo.headMaskBits) != 0);
        if (isMarked) {
            return isMarked;
        }

        old = markWords[maskInfo.headWordIdx].fetch_or(maskInfo.headMaskBits);
        isMarked = ((old & maskInfo.headMaskBits) != 0);
        if (isMarked) {
            return isMarked;
        }
        if (markHeadOnly) {
            liveBytes.fetch_add(byteCnt);
            return isMarked;
        }
        size_t markWordSize = regionSize / (kMarkedBytesPerBit * kBitsPerWord);
        uint8_t calFactor = factor > markWordSize ? markWordSize : factor;
        if (markWordSize % calFactor) {
            // The markWordSize needs to be rounded up to ensure it is divisible by calFactor.
            markWordSize = markWordSize + calFactor - markWordSize % calFactor;
        }
        partLiveBytes[maskInfo.headWordIdx / (markWordSize / calFactor)].fetch_add(
            __builtin_popcountll(maskInfo.headMaskBits));
        liveBytes.fetch_add(byteCnt);

        if (maskInfo.tailWordCnt > 0) {
            size_t lastWordIdx = maskInfo.headWordIdx + maskInfo.tailWordCnt;
            if (maskInfo.lastMaskBits != 0) {
                for (size_t idx = maskInfo.headWordIdx + 1; idx < lastWordIdx; idx++) {
                    uint64_t zeros = markWords[idx].fetch_or(~static_cast<uint64_t>(0));
                    partLiveBytes[idx / (markWordSize / calFactor)].fetch_add(kBitsPerWord);
                    DCHECK(zeros == 0);
                }
                markWords[lastWordIdx].fetch_or(maskInfo.lastMaskBits);
                partLiveBytes[lastWordIdx / (markWordSize / calFactor)].fetch_add(
                    __builtin_popcountll(maskInfo.lastMaskBits));
            } else {
                for (size_t idx = maskInfo.headWordIdx + 1; idx <= lastWordIdx; idx++) {
                    uint64_t zeros = markWords[idx].fetch_or(~static_cast<uint64_t>(0));
                    partLiveBytes[idx / (markWordSize / calFactor)].fetch_add(kBitsPerWord);
                    DCHECK(zeros == 0);
                }
            }
        }
        return isMarked;
    }

    explicit RegionBitmap(size_t regionSize) : liveBytes(0), wordCnt(regionSize / (kMarkedBytesPerBit * kBitsPerWord))
    {}

    bool MarkBits(size_t start, size_t byteCnt, size_t regionSize, bool markHeadOnly = false)
    {
        // Slot-region allocations only need the object's start bit.  Do not
        // use the complete object range as the duplicate test: another object
        // whose head happens to fall inside that range must not suppress this
        // object's head mark.
        if (markHeadOnly) {
            size_t headWordIdx = (start / kMarkedBytesPerBit) / kBitsPerWord;
            size_t headBit = (start / kMarkedBytesPerBit) % kBitsPerWord;
            uint64_t headMask = static_cast<uint64_t>(1) << headBit;
            uint64_t old = markWords[headWordIdx].fetch_or(headMask);
            if ((old & headMask) == 0) {
                liveBytes.fetch_add(byteCnt);
                return false;
            }
            return true;
        }
        BitMaskInfo maskInfo;
        GetBitMaskInfo(start, byteCnt, maskInfo);
        return ApplyBitMaskInfo(maskInfo, byteCnt, regionSize, markHeadOnly);
    }

    bool IsMarked(size_t start)
    {
        size_t headWordIdx = (start / kMarkedBytesPerBit) / kBitsPerWord;
        size_t headMaskBitStart = (start / kMarkedBytesPerBit) % kBitsPerWord;
        uint64_t mask = static_cast<uint64_t>(1) << headMaskBitStart;
        bool ret = ((markWords[headWordIdx].load() & mask) != 0);
        return ret;
    }

    struct PreMaskInfo {
        int8_t partIndex;
        uint64_t mask;
        ssize_t StepSize;
        ssize_t index;
    };

    static void GetPreMaskInfo(size_t offset, size_t regionSize, PreMaskInfo& maskInfo)
    {
        maskInfo.index = offset / (kBitsPerWord * kMarkedBytesPerBit);
        size_t markWordSize = regionSize / (kMarkedBytesPerBit * kBitsPerWord);
        uint8_t calFactor = factor > markWordSize ? markWordSize : factor;
        if (markWordSize % calFactor) {
            // The markWordSize needs to be rounded up to ensure it is divisible by calFactor.
            markWordSize = markWordSize + calFactor - markWordSize % calFactor;
        }
        maskInfo.partIndex = maskInfo.index / (markWordSize / calFactor) - 1;
        size_t bitIndex = (offset / kMarkedBytesPerBit) % kBitsPerWord;
        maskInfo.mask = (static_cast<uint64_t>(1) << bitIndex) - 1;
        maskInfo.StepSize = markWordSize / calFactor;
    }

    uint64_t GetPreLiveBytes(const PreMaskInfo& maskInfo)
    {
        uint64_t preLiveBits = 0;
        ssize_t partStartIndex = 0;
        int8_t partIndex = maskInfo.partIndex;
        while (partIndex >= 0) {
            preLiveBits += partLiveBytes[partIndex--];
            partStartIndex += maskInfo.StepSize;
        }
        ssize_t index = maskInfo.index;
        size_t liveBits = __builtin_popcountll(markWords[index].load() & maskInfo.mask);

        if (index == partStartIndex) {
            return (preLiveBits + liveBits) * kMarkedBytesPerBit;
        }
        index--;
        while (index >= partStartIndex) {
            uint64_t makeBit = markWords[index].load();
            liveBits += __builtin_popcountll(makeBit);
            index--;
        }
        return (preLiveBits + liveBits) * kMarkedBytesPerBit;
    }
};
#if MRT_ENABLE_GENERATIONAL_GC
struct AgeBitmap {
    static constexpr size_t kSlotBytes = 8;
    static constexpr size_t kAgeBits = 4;
    static constexpr size_t kSlotsPerWord = kBitsPerWord / kAgeBits;
    static constexpr uint8_t kMaxAge = static_cast<uint8_t>((1u << kAgeBits) - 1);

    std::atomic<uint64_t> ageWords[0];

    static size_t GetAgeBitmapSize(size_t regionSize)
    {
        size_t slotCnt = regionSize / kSlotBytes;
        size_t wordCnt = (slotCnt + kSlotsPerWord - 1) / kSlotsPerWord;
        return sizeof(AgeBitmap) + wordCnt * sizeof(uint64_t);
    }

    static size_t WordCount(size_t regionSize)
    {
        size_t slotCnt = regionSize / kSlotBytes;
        return (slotCnt + kSlotsPerWord - 1) / kSlotsPerWord;
    }

    static size_t WordIdx(size_t offset) { return (offset / kSlotBytes) / kSlotsPerWord; }
    static size_t Shift(size_t offset) { return ((offset / kSlotBytes) % kSlotsPerWord) * kAgeBits; }

    uint8_t GetAge(size_t offset) const
    {
        return static_cast<uint8_t>((ageWords[WordIdx(offset)].load(std::memory_order_acquire) >> Shift(offset)) &
                                    kMaxAge);
    }

    void SetAge(size_t offset, uint8_t age)
    {
        size_t w = WordIdx(offset);
        size_t s = Shift(offset);
        uint64_t mask = static_cast<uint64_t>(kMaxAge) << s;
        uint64_t oldVal;
        uint64_t newVal;
        do {
            oldVal = ageWords[w].load(std::memory_order_acquire);
            newVal = (oldVal & ~mask) | (static_cast<uint64_t>(age & kMaxAge) << s);
        } while (!ageWords[w].compare_exchange_weak(oldVal, newVal, std::memory_order_acq_rel,
                                                    std::memory_order_acquire));
    }

    uint8_t IncAge(size_t offset)
    {
        size_t w = WordIdx(offset);
        size_t s = Shift(offset);
        uint64_t mask = static_cast<uint64_t>(kMaxAge) << s;
        uint64_t oldVal;
        uint64_t newVal;
        do {
            oldVal = ageWords[w].load(std::memory_order_acquire);
            uint8_t cur = static_cast<uint8_t>((oldVal >> s) & kMaxAge);
            uint8_t next = (cur >= kMaxAge) ? kMaxAge : static_cast<uint8_t>(cur + 1);
            newVal = (oldVal & ~mask) | (static_cast<uint64_t>(next) << s);
        } while (!ageWords[w].compare_exchange_weak(oldVal, newVal, std::memory_order_acq_rel,
                                                    std::memory_order_acquire));
        return static_cast<uint8_t>((newVal >> s) & kMaxAge);
    }
};

#else
// Keep RegionInfo metadata layout identical when generational GC is excluded.
struct AgeBitmap;
#endif

struct LiveInfo {
    static constexpr MAddress TEMPORARY_PTR = 0x1234;

    RegionInfo* bindedRegion = nullptr;
    RegionBitmap* markBitmap = nullptr;
    RegionBitmap* resurrectBitmap = nullptr;
    RegionBitmap* enqueueBitmap = nullptr;

    uint64_t GetPreLiveBytes(size_t offset, size_t regionSize)
    {
        RegionBitmap::PreMaskInfo maskInfo;
        RegionBitmap::GetPreMaskInfo(offset, regionSize, maskInfo);
        uint64_t liveBytes = 0;
        if (markBitmap != nullptr) {
            liveBytes += markBitmap->GetPreLiveBytes(maskInfo);
        }
        if (resurrectBitmap != nullptr) {
            liveBytes += resurrectBitmap->GetPreLiveBytes(maskInfo);
        }
        return liveBytes;
    }
};

struct CopyRouteInfo {
    static constexpr uint32_t INVALID_VALUE = std::numeric_limits<uint32_t>::max();
    uintptr_t toRegion1StartAddress = 0;
    uint32_t toRegion1UsedBytes = 0;
    uint32_t toRegion2Idx = 0;

    uintptr_t GetRoute(uint64_t preLiveBytes);

    void SetRouteInfo(uintptr_t to1, uint32_t to1used = 0, uint32_t to2 = INVALID_VALUE)
    {
        toRegion1StartAddress = to1;
        toRegion1UsedBytes = to1used;
        toRegion2Idx = to2;
    }
};

struct RouteInfo {
    static constexpr uint32_t INVALID_VALUE = std::numeric_limits<uint32_t>::max();

    enum class RouteKind : uint8_t {
        COPY_ROUTE,
        FORWARDING_TABLE,
        FREE_SLOT_LIST,
    };

    RouteKind kind = RouteKind::COPY_ROUTE;
    union {
        CopyRouteInfo copyRoute;
#if MRT_ENABLE_GENERATIONAL_GC
        ObjectForwardingTable* forwardingTable;
#endif
        RegionFreeSlotList* freeSlotList;
    };

    RouteInfo() : copyRoute() {}

    uintptr_t GetRoute(uint64_t preLiveBytes)
    {
        return copyRoute.GetRoute(preLiveBytes);
    }

    void SetRouteInfo(uintptr_t to1, uint32_t to1used = 0, uint32_t to2 = INVALID_VALUE)
    {
        kind = RouteKind::COPY_ROUTE;
        copyRoute.SetRouteInfo(to1, to1used, to2);
    }

#if MRT_ENABLE_GENERATIONAL_GC
    void SetForwardingTable(ObjectForwardingTable* table)
    {
        kind = RouteKind::FORWARDING_TABLE;
        forwardingTable = table;
    }

    ObjectForwardingTable* GetForwardingTable() const
    {
        if (kind == RouteKind::FORWARDING_TABLE) {
            return forwardingTable;
        }
        return nullptr;
    }

#endif

    void SetFreeSlotList(RegionFreeSlotList* list)
    {
        kind = RouteKind::FREE_SLOT_LIST;
        freeSlotList = list;
    }

    RegionFreeSlotList* GetFreeSlotList() const
    {
        if (kind == RouteKind::FREE_SLOT_LIST) {
            return freeSlotList;
        }
        return nullptr;
    }
};
} // namespace MapleRuntime
#endif // MRT_LIVE_INFO_H
