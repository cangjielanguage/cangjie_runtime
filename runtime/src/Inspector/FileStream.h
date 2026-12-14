// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.


#ifndef MRT_FILE_STREAM_H
#define MRT_FILE_STREAM_H

#include <cstdint>
#include <fstream>
#include <iosfwd>
#include <utility>
#include "Base/Panic.h"
#include "Inspector/Stream.h"

namespace MapleRuntime {
class StreamWriter {
public:
    explicit StreamWriter(Stream* stream)
        : stream_(stream), chunkSize_(stream->GetSize()), chunk_(chunkSize_), current_(0)
    {
    }

    void WriteString(const CString &str)
    {
        auto len = str.Length();
        ASSERT(len <= static_cast<size_t>(INT_MAX));
        if (len == 0) {
            return;
        }
        const char* cur = str.Str();
        const char* end = cur + len;
        while (cur < end) {
            int dstSize = chunkSize_ - current_;
            int writeSize = std::min(static_cast<int>(end - cur), dstSize);
            ASSERT(writeSize > 0);
            if (memcpy_s(chunk_.data() + current_, dstSize, cur, writeSize) != EOK) {
                LOG(RTLOG_ERROR, "memcpy_s failed");
            }
            cur += writeSize;
            current_ += writeSize;
            MaybeWriteChunk();
        }
    }

    void WriteAtomicString(const char* data, size_t length)
    {
        ASSERT(length <= static_cast<size_t>(chunkSize_));
        if (length > static_cast<size_t>(chunkSize_ - current_)) {
            WriteChunk();
        }
        if (length == 0) {
            return;
        }
        int available = chunkSize_ - current_;
        if (memcpy_s(chunk_.data() + current_, available, data, length) != EOK) {
            LOG(RTLOG_ERROR, "memcpy_s failed");
            return;
        }
        current_ += static_cast<int>(length);
        MaybeWriteChunk();
    }

    // Heap profiler chunks are JSON strings that contain another JSON document.
    // Escape dynamic string contents for both the inner document and the outer
    // protocol message before writing them to the chunk.
    void WriteJsonStringContent(const CString &str)
    {
        static constexpr char HEX[] = "0123456789abcdef";
        const char* cur = str.Str();
        const char* end = cur + str.Length();
        while (cur < end) {
            const unsigned char ch = static_cast<unsigned char>(*cur);
            if (ch >= 0x20 && ch != '"' && ch != '\\') {
                if (ch < 0x80) {
                    const char* segment = cur++;
                    while (cur < end) {
                        const unsigned char next = static_cast<unsigned char>(*cur);
                        if (next < 0x20 || next >= 0x80 || next == '"' || next == '\\') {
                            break;
                        }
                        ++cur;
                    }
                    CString plain;
                    plain.Append(segment, static_cast<size_t>(cur - segment));
                    WriteString(plain);
                    continue;
                }
                size_t utf8Length = (ch & 0xE0) == 0xC0 ? 2 :
                    ((ch & 0xF0) == 0xE0 ? 3 : ((ch & 0xF8) == 0xF0 ? 4 : 1));
                utf8Length = std::min(utf8Length, static_cast<size_t>(end - cur));
                WriteAtomicString(cur, utf8Length);
                cur += utf8Length;
                continue;
            }
            ++cur;
            char escaped[7];
            size_t escapedLength = 0;
            switch (ch) {
                case '"':
                    memcpy_s(escaped, sizeof(escaped), "\\\\\\\"", 4);
                    escapedLength = 4;
                    break;
                case '\\':
                    memcpy_s(escaped, sizeof(escaped), "\\\\\\\\", 4);
                    escapedLength = 4;
                    break;
                case '\b':
                    memcpy_s(escaped, sizeof(escaped), "\\\\b", 3);
                    escapedLength = 3;
                    break;
                case '\f':
                    memcpy_s(escaped, sizeof(escaped), "\\\\f", 3);
                    escapedLength = 3;
                    break;
                case '\n':
                    memcpy_s(escaped, sizeof(escaped), "\\\\n", 3);
                    escapedLength = 3;
                    break;
                case '\r':
                    memcpy_s(escaped, sizeof(escaped), "\\\\r", 3);
                    escapedLength = 3;
                    break;
                case '\t':
                    memcpy_s(escaped, sizeof(escaped), "\\\\t", 3);
                    escapedLength = 3;
                    break;
                default:
                    if (ch < 0x20) {
                        escaped[0] = '\\';
                        escaped[1] = '\\';
                        escaped[2] = 'u';
                        escaped[3] = '0';
                        escaped[4] = '0';
                        escaped[5] = HEX[ch >> 4];
                        escaped[6] = HEX[ch & 0x0f];
                        escapedLength = sizeof(escaped);
                    }
                    break;
            }
            WriteAtomicString(escaped, escapedLength);
        }
    }

    void WriteChar(char c)
    {
        ASSERT(c != '\0');
        ASSERT(current_ < chunkSize_);
        chunk_[current_++] = c;
        MaybeWriteChunk();
    }

    void WriteNumber(int32_t num)
    {
        WriteString(CString(num));
    }

    void End()
    {
        if (current_ > 0) {
            WriteChunk();
        }
        stream_->EndOfStream();
    }

    void WriteContinueString(const CString &str)
    {
        auto len = str.Length();
        ASSERT(len <= static_cast<size_t>(INT_MAX));
        if (len == 0) {
            return;
        }
        int dstSize = chunkSize_ - current_;
        // To ensure that the character string is continuously written, write the data in buffer first.
        if (len > static_cast<size_t>(dstSize)) {
            End();
        }
        WriteString(str);
    }
private:
    void MaybeWriteChunk()
    {
        ASSERT(current_ <= chunkSize_);
        if (current_ >= chunkSize_) {
            WriteChunk();
        }
    }

    void WriteChunk()
    {
        stream_->WriteChunk(chunk_.data(), current_);
        current_ = 0;
    }

    Stream* stream_ {nullptr};
    int chunkSize_ {0};
    std::vector<char> chunk_;
    int current_ {0};
};

enum MsgType : uint32_t {
    DUMPHEAPSNAPSHOT = 0,
    ALLOCATION = 1,
    HEAPUSAGE = 2,
    DISABLE = 3,
    END = 4,
    STATSUPDATE = 5,
};

class HeapProfilerStream : public Stream {
public:
    static HeapProfilerStream& GetInstance()
    {
        static HeapProfilerStream instance;
        return instance;
    }
    static HeapProfilerStream& GetHeapStatsInstance()
    {
        static HeapProfilerStream heapStatsInstance;
        return heapStatsInstance;
    }
    using SendMsgCB =  std::function<void(const std::string& message)>;
    HeapProfilerStream() : sendMsg(nullptr) {}
    void SetHandler(SendMsgCB sendMsgInit);
    bool SetMessageID(const std::string &message);
    CString GetMessageID();
    void SetContext(MsgType type);
    void EndOfStream() override {}
    int GetSize() override;
    bool WriteChunk(char* data, int32_t size) override;

private:
    std::string start;
    std::string end;
    SendMsgCB sendMsg;
    CString messageId;
};
}
#endif
