// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include "GwpAsanInterface.h"

#include <array>
#include <climits>
#include <mutex>
#include <random>
#include <set>

#include "Base/Log.h"
#include "Heap/Allocator/Allocator.h"
#include "ObjectModel/MArray.inline.h"
#include "Sanitizer/SanitizerCompilerCalls.h"
#include "securec.h"

namespace MapleRuntime {
namespace Sanitizer {
using namespace std;

static bool g_gwpEnabled = false;

// sampling config
static long int g_samplingRate = 5000;
static atomic_uint g_counter = { 0 };

// Tracks each active raw-array borrow epoch. Sampling is selected once when
// the first borrow begins; nested borrows share that decision until the last
// matching release.
struct GwpAsanBorrowRecord {
    uint64_t size;
    uint64_t refCount;
    bool sampled;
};
constexpr size_t CANARY_SHARD_COUNT = 64;
constexpr size_t CANARY_SHARD_ADDRESS_SHIFT = 4;
struct GwpAsanCanaryShard {
    std::mutex lock;
    std::map<void*, GwpAsanBorrowRecord> borrows;
};
struct GwpAsanCanaryTable {
    std::array<GwpAsanCanaryShard, CANARY_SHARD_COUNT> shards;
};
static GwpAsanCanaryTable* g_canary;

static GwpAsanCanaryShard& GetCanaryShard(GwpAsanCanaryTable* table, void* addr)
{
    const auto address = reinterpret_cast<uintptr_t>(addr);
    return table->shards[(address >> CANARY_SHARD_ADDRESS_SHIFT) % CANARY_SHARD_COUNT];
}

static void PrintGwpAsanHelpMessage()
{
    PRINT_INFO("Available flags for cangjie GWP-ASan:\n");
    PRINT_INFO("\tcjEnableGwpAsan\n");
    PRINT_INFO("\t\t- If true, enable GWP-ASan for detect array overflow and acquire leak. (Current Value: %s)\n",
               g_gwpEnabled ? "true" : "false");

    PRINT_INFO("\tcjGwpAsanSampleRate\n");
    PRINT_INFO(
        "\t\t- The probability (1 / SampleRate) that an array which "
        "is acquired by using std.core.acquireArrayRawData is selected for GWP-ASan sampling.\n"
        "\t\t  Default is 5000. Sample rates up to (2^31 - 1) are supported. (Current Value: %ld)\n",
        g_samplingRate);

    PRINT_INFO("\tcjGwpAsanHelp\n");
    PRINT_INFO("\t\t- Print the flag descriptions. (Current Value: true)\n");
}

void SetupGwpAsanAsNeeded()
{
    auto enabled = std::getenv("cjEnableGwpAsan");
    if (enabled != nullptr) {
        g_gwpEnabled = CString::ParseFlagFromEnv(enabled);
    }

    auto sampling = std::getenv("cjGwpAsanSampleRate");
    if (sampling != nullptr) {
        char* pEnd{};
        auto val = std::strtol(sampling, &pEnd, 10);
        // not a negative number, full number, overflow
        if (sampling[0] == '-' || *pEnd != '\0' || val <= 0 || val > INT_MAX || errno == ERANGE) {
            LOG(RTLOG_FATAL, "Unsupported cjGwpAsanSampleRate parameter. Valid sample rates range is (0, 2^31 - 1].\n");
            BUILTIN_UNREACHABLE();
        }
        g_samplingRate = val;
    }

    // to show the configured value correctly, this must be the last one to do
    auto help = std::getenv("cjGwpAsanHelp");
    if (help != nullptr && CString::ParseFlagFromEnv(help)) {
        PrintGwpAsanHelpMessage();
    }
}

void OnHeapAllocated(void*, size_t)
{
    if (UNLIKELY(g_gwpEnabled)) {
        g_canary = new (std::nothrow) GwpAsanCanaryTable();
        CHECK_DETAIL(g_canary != nullptr, "gwpasan metadata allocation failed.");
    }
}

void OnHeapDeallocated(void*, size_t)
{
    if (LIKELY(!g_gwpEnabled)) {
        return;
    }

    bool hasUnreleasedSampledArray = false;
    GwpAsanCanaryTable* table = g_canary;
    if (table == nullptr) {
        return;
    }
    for (auto& shard : table->shards) {
        shard.lock.lock();
        for (const auto& array : shard.borrows) {
            if (array.second.sampled) {
                Logger::GetLogger().FormatLog(RTLOG_FAIL, true, "Unreleased array: %p", array.first);
                hasUnreleasedSampledArray = true;
            }
        }
        shard.lock.unlock();
    }

    if (hasUnreleasedSampledArray) {
        delete table;
        g_canary = nullptr;

        Logger::GetLogger().FormatLog(RTLOG_FATAL, true, "Detect un-released array");
        BUILTIN_UNREACHABLE();
    }

    delete table;
    g_canary = nullptr;
}

static void CheckCanary(void* addr, size_t size, uint64_t expect)
{
    auto remainSize = size - AlignDown(size, Allocator::ALLOC_ALIGN);
    uint8_t padSize = remainSize == 0 ? 0 : static_cast<uint8_t>(Allocator::ALLOC_ALIGN - remainSize);
    DLOG(SANITIZER, "gwpasan check array(%p): head canary: 0x%lx, tail canary: 0x%01x", addr, size, padSize);

    // check head canary
    if (size != expect) {
        LOG(RTLOG_FAIL, "Gwp-Asan sanity check failed on raw array addr %p", addr);
        LOG(RTLOG_FAIL, "Head canary (array[-1]) mismatch: expect: 0x%lx, actual: 0x%lx", expect, size);
        LOG(RTLOG_FATAL, "Gwp-Asan Aborted.");
        BUILTIN_UNREACHABLE();
    }

    // array is aligned, no space for tail canary
    if (remainSize == 0) {
        return;
    }

    // array is not aligned, check tail canary
    uint8_t* padding = reinterpret_cast<uint8_t*>(addr) + size;
    for (size_t i = 0; i < padSize; i++) {
        if (UNLIKELY(padding[i] != padSize)) {
            LOG(RTLOG_FAIL, "Gwp-Asan sanity check failed on raw array addr %p", addr);
            LOG(RTLOG_FAIL, "Tail canary (array[size+%d]) mismatch: expect: 0x%01x, actual: 0x%01x",
                i, padSize, padding[i]);
            LOG(RTLOG_FATAL, "Gwp-Asan Aborted.");
            BUILTIN_UNREACHABLE();
        }
    }
}

void* ArrayAcquireMemoryRegion(ArrayRef, void* addr, size_t size)
{
    if (LIKELY(!g_gwpEnabled)) {
        return addr;
    }

    GwpAsanCanaryTable* table = g_canary;
    // Region teardown clears the table. Late sanitizer callbacks must be benign.
    if (table == nullptr) {
        return addr;
    }
    GwpAsanCanaryShard& shard = GetCanaryShard(table, addr);
    shard.lock.lock();
    auto canary = shard.borrows.find(addr);
    if (canary != shard.borrows.end()) {
        auto& record = canary->second;
        if (record.sampled) {
            CheckCanary(addr, size, record.size);
        }
        CHECK_DETAIL(record.refCount != static_cast<uint64_t>(-1), "array raw-data borrow count overflow");
        ++record.refCount;
        shard.lock.unlock();
        return addr;
    }

    // Select sampling once per active borrow epoch, not once per handle.
    bool sampled = g_counter.fetch_add(1U) % static_cast<unsigned int>(g_samplingRate) == 0U;
    (void)shard.borrows.emplace(addr, GwpAsanBorrowRecord { size, 1, sampled });
    if (!sampled) {
        shard.lock.unlock();
        return addr;
    }

    LOG(RTLOG_INFO, "Gwp-Asan acquires array [%p].", addr);

    // array is aligned, no for tail canary
    auto remainSize = size - AlignDown(size, Allocator::ALLOC_ALIGN);
    if (remainSize == 0) {
        shard.lock.unlock();
        DLOG(SANITIZER, "gwpasan acquire array(%p): head canary: 0x%lx, tail canary: 0x0", addr, size);
        return addr;
    }

    // array is not aligned, generate a tail canary
    auto padSize = static_cast<uint8_t>(Allocator::ALLOC_ALIGN - remainSize);
    CHECK_DETAIL(memset_s(reinterpret_cast<uint8_t*>(addr) + AlignDown(size, Allocator::ALLOC_ALIGN) + remainSize,
        padSize, padSize, padSize) == EOK, "array padding memset failed.");
    shard.lock.unlock();
    DLOG(SANITIZER, "gwpasan acquire array(%p): head canary: 0x%lx, tail canary: 0x%01x", addr, size, padSize);
    return addr;
}

void* ArrayReleaseMemoryRegion(ArrayRef, void* addr, size_t size)
{
    if (LIKELY(!g_gwpEnabled)) {
        return addr;
    }

    GwpAsanCanaryTable* table = g_canary;
    if (table == nullptr) {
        return addr;
    }
    GwpAsanCanaryShard& shard = GetCanaryShard(table, addr);
    shard.lock.lock();
    auto canary = shard.borrows.find(addr);
    if (LIKELY(canary == shard.borrows.end())) {
        shard.lock.unlock();
        return addr;
    }

    auto& record = canary->second;
    if (record.sampled) {
        CheckCanary(addr, size, record.size);
    }
    CHECK_DETAIL(record.refCount > 0, "array raw-data borrow count underflow");
    bool sampled = record.sampled;
    if (--record.refCount == 0) {
        shard.borrows.erase(canary);
        if (sampled) {
            LOG(RTLOG_INFO, "Gwp-Asan releases array [%p].", addr);
        }
    }
    shard.lock.unlock();
#if defined(MRT_DEBUG) && (MRT_DEBUG == 1)
    auto remainSize = size - AlignDown(size, Allocator::ALLOC_ALIGN);
    uint8_t padSize = remainSize == 0 ? 0 : static_cast<uint8_t>(Allocator::ALLOC_ALIGN - remainSize);
    DLOG(SANITIZER, "gwpasan release array(%p): head canary: 0x%lx, tail canary: 0x%01x", addr, size, padSize);
#endif
    return addr;
}
} // namespace Sanitizer
} // namespace MapleRuntime
