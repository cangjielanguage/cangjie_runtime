/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

#ifndef _MSC_BUILD
#include "securec.h"
#else
#define EOK 0
#endif

#include <stdlib.h>

#define BUFFER_SIZE 512
/* std.convert caps float precision at 350 (MAX_FLOAT_PRECISION), so even the largest fixed-point
   output (Float64.Max with precision 350) is about 660 bytes and the first 1024-byte heap buffer
   succeeds. The 64KB cap is kept as a defensive upper bound in case that limit is relaxed. */
#define MAX_FORMAT_BUFFER_SIZE (64 * 1024)

static inline unsigned char* GetFormatString(const char* temp, const size_t size)
{
    if (size > BUFFER_SIZE) {
        return NULL;
    }
    unsigned char* ret = (unsigned char*)malloc(size);
    if (ret == NULL) {
        return NULL;
    }
    memcpy_s(ret, size, temp, size);
    return ret;
}

extern unsigned char* CJ_FORMAT_Float64Formatter(const double num, const char* format)
{
    char temp[BUFFER_SIZE];
    int size = snprintf_s(temp, BUFFER_SIZE, BUFFER_SIZE - 1, format, num);
    /* snprintf_s returns the number of characters written (>= 0, including an empty output)
       on success and -1 when the destination buffer is too small or formatting fails. */
    if (size >= 0) {
        return GetFormatString(temp, (size_t)(size + 1));
    }
    /* The formatted result may exceed the fixed stack buffer (e.g. Float64.Max with a
       precision of 250+). Retry with larger heap buffers only for a negative return, which
       indicates the output did not fit; format strings are validated by the caller. */
    size_t cap = BUFFER_SIZE * 2;
    while (cap <= MAX_FORMAT_BUFFER_SIZE) {
        char* buf = (char*)malloc(cap);
        if (buf == NULL) {
            return NULL;
        }
        size = snprintf_s(buf, cap, cap - 1, format, num);
        if (size >= 0) {
            return (unsigned char*)buf;
        }
        free(buf);
        if (cap > MAX_FORMAT_BUFFER_SIZE / 2) {
            break;
        }
        cap *= 2;
    }
    return NULL;
}
