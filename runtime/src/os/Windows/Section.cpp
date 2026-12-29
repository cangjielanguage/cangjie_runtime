// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.

#include <algorithm>
#include <cstdint>
#include <windows.h>
#include <iostream>

extern "C" {
// CJMetadataHeader
unsigned long __CJMetadataSize;
uintptr_t __CJMetadataStart;

// CJSDKVersion
unsigned long __CJSDKVersionSize;
uintptr_t __CJSDKVersion;

// CJMethodInfo
unsigned long __CJMethodInfoSize;
uintptr_t __CJMethodInfo;

// CJGlobalInitFunc
unsigned long __CJGlobalInitFuncSize;
uintptr_t __CJGlobalInitFunc;

// CJStringPoolDict
unsigned long __CJStringPoolDictSize;
uintptr_t __CJStringPoolDict;

// CJStringPool
unsigned long __CJStringPoolSize;
uintptr_t __CJStringPool;

// CJStackMap
unsigned long __CJStackMapSize;
uintptr_t __CJStackMap;

// CJGCTib
unsigned long __CJGCTibSize;
uintptr_t __CJGCTib;

// CJGCRoots
unsigned long __CJGCRootsSize;
uintptr_t __CJGCRoots;

// CJTypeTemplate
unsigned long __CJTypeTemplateSize;
uintptr_t __CJTypeTemplate;

// CJTypeInfo
unsigned long __CJTypeInfoSize;
uintptr_t __CJTypeInfo;

// CJTypeInfoFields
unsigned long __CJTypeFieldsSize;
uintptr_t __CJTypeFields;

// CJMTable
unsigned long __CJMTableSize;
uintptr_t __CJMTable;

unsigned long __CJInnerTypeExtensionsSize;
uintptr_t __CJInnerTypeExtensions;

unsigned long __CJOuterTypeExtensionsSize;
uintptr_t __CJOuterTypeExtensions;

// Static GI
unsigned long __CJStaticGITableSize;
uintptr_t __CJStaticGITable;

// CJGCFlags
unsigned long __CJGCFlagsSize;
uintptr_t __CJGCFlags;

// CJReflectPkgInfo
unsigned long __CJGCReflectPkgInfoSize;
uintptr_t __CJReflectPkgInfo;

// CJReflectGV
unsigned long __CJReflectGVSize;
uintptr_t __CJReflectGV;

// CJReflectGI
unsigned long __CJReflectGISize;
uintptr_t __CJReflectGI;

// CJTypeExt
unsigned long __CJTypeExtSize;
uintptr_t __CJTypeExt;

uintptr_t g_runtimeStaticStart;
uintptr_t g_runtimeStaticEnd;
uintptr_t g_cjThreadStaticStart;
uintptr_t g_cjThreadStaticEnd;

__attribute__((constructor(0))) __declspec(dllexport) void InitData()
{
    HMODULE hModule = NULL;
    if (!GetModuleHandleEx(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS,
                           reinterpret_cast<LPCSTR>(&InitData),
                           &hModule)) {
        return;
    }
    if (hModule == NULL) {
        return;
    }

    PIMAGE_DOS_HEADER dosHeader = (PIMAGE_DOS_HEADER)hModule;
    if (dosHeader->e_magic != IMAGE_DOS_SIGNATURE) {
        return;
    }

    PIMAGE_NT_HEADERS ntHeaders = reinterpret_cast<PIMAGE_NT_HEADERS>(
        reinterpret_cast<uintptr_t>(hModule) + static_cast<uintptr_t>(dosHeader->e_lfanew));
    if (ntHeaders->Signature != IMAGE_NT_SIGNATURE) {
        return;
    }

    PIMAGE_SECTION_HEADER sectionHeader = IMAGE_FIRST_SECTION(ntHeaders);

    for (UINT i = 0; i < ntHeaders->FileHeader.NumberOfSections; i++) {
        const char* secName = reinterpret_cast<const char*>(sectionHeader->Name);

        if (strncmp(secName, ".header", sizeof(".header") - 1) == 0) {
            __CJMetadataStart = reinterpret_cast<uintptr_t>(hModule) +
                                sectionHeader->VirtualAddress;
            __CJMetadataSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjsdkv", sizeof(".cjsdkv") - 1) == 0) {
            __CJSDKVersion = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJSDKVersionSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjmthd", sizeof(".cjmthd") - 1) == 0) {
            __CJMethodInfo = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJMethodInfoSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjinitF", sizeof(".cjinitF") - 1) == 0) {
            __CJGlobalInitFunc = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJGlobalInitFuncSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjspdct", sizeof(".cjspdct") - 1) == 0) {
            __CJStringPoolDict = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJStringPoolDictSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjsp", sizeof(".cjsp") - 1) == 0) {
            __CJStringPool = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJStringPoolSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjsm", sizeof(".cjsm") - 1) == 0) {
            __CJStackMap = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJStackMapSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjgctib", sizeof(".cjgctib") - 1) == 0) {
            __CJGCTib = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJGCTibSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjgcrts", sizeof(".cjgcrts") - 1) == 0) {
            __CJGCRoots = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJGCRootsSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjtt", sizeof(".cjtt") - 1) == 0) {
            __CJTypeTemplate = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJTypeTemplateSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjti", sizeof(".cjti") - 1) == 0) {
            __CJTypeInfo = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJTypeInfoSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjfield", sizeof(".cjfield") - 1) == 0) {
            __CJTypeFields = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJTypeFieldsSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjmtlb", sizeof(".cjmtlb") - 1) == 0) {
            __CJMTable = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJMTableSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjinty", sizeof(".cjinty") - 1) == 0) {
            __CJInnerTypeExtensions = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJInnerTypeExtensionsSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjouty", sizeof(".cjouty") - 1) == 0) {
            __CJOuterTypeExtensions = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJOuterTypeExtensionsSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjsgt", sizeof(".cjsgt") - 1) == 0) {
            __CJStaticGITable = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJStaticGITableSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjgcflg", sizeof(".cjgcflg") - 1) == 0) {
            __CJGCFlags = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJGCFlagsSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjrflp", sizeof(".cjrflp") - 1) == 0) {
            __CJReflectPkgInfo = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJGCReflectPkgInfoSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjrflv", sizeof(".cjrflv") - 1) == 0) {
            __CJReflectGV = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJReflectGVSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjrflg", sizeof(".cjrflg") - 1) == 0) {
            __CJReflectGI = reinterpret_cast<uintptr_t>(hModule) +
                             sectionHeader->VirtualAddress;
            __CJReflectGISize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".cjtpe", sizeof(".cjtpe") - 1) == 0) {
            __CJTypeExt = reinterpret_cast<uintptr_t>(hModule) +
                sectionHeader->VirtualAddress;
            __CJTypeExtSize = sectionHeader->Misc.VirtualSize;
        } else if (strncmp(secName, ".text_rt", sizeof(".text_rt") - 1) == 0) {
            g_runtimeStaticStart = reinterpret_cast<uintptr_t>(hModule) +
                sectionHeader->VirtualAddress;
            g_runtimeStaticEnd =
                g_runtimeStaticStart + sectionHeader->Misc.VirtualSize;
        // Note: Windows PE section names are limited to 8 characters, so ".text_thread" is truncated to ".text_th"
        // This section contains Cangjie cjthread code
        } else if (strncmp(secName, ".text_th", sizeof(".text_th") - 1) == 0) {
            g_cjThreadStaticStart = reinterpret_cast<uintptr_t>(hModule) +
                sectionHeader->VirtualAddress;
            g_cjThreadStaticEnd =
                g_cjThreadStaticStart + sectionHeader->Misc.VirtualSize;
        }
        ++sectionHeader;
    }

    uintptr_t start = UINTPTR_MAX;
    uintptr_t end = 0;
    auto updateRange = [&start, &end](uintptr_t addr, uintptr_t size) {
        if (addr != 0) {
            start = (std::min)(start, addr);
            end = (std::max)(end, addr + size);
        }
    };
    updateRange(__CJSDKVersion, __CJSDKVersionSize);
    updateRange(__CJMethodInfo, __CJMethodInfoSize);
    updateRange(__CJGlobalInitFunc, __CJGlobalInitFuncSize);
    updateRange(__CJStringPoolDict, __CJStringPoolDictSize);
    updateRange(__CJStringPool, __CJStringPoolSize);
    updateRange(__CJStackMap, __CJStackMapSize);
    updateRange(__CJGCTib, __CJGCTibSize);
    updateRange(__CJGCRoots, __CJGCRootsSize);
    updateRange(__CJTypeTemplate, __CJTypeTemplateSize);
    updateRange(__CJTypeInfo, __CJTypeInfoSize);
    updateRange(__CJTypeFields, __CJTypeFieldsSize);
    updateRange(__CJMTable, __CJMTableSize);
    updateRange(__CJInnerTypeExtensions, __CJInnerTypeExtensionsSize);
    updateRange(__CJOuterTypeExtensions, __CJOuterTypeExtensionsSize);
    updateRange(__CJStaticGITable, __CJStaticGITableSize);
    updateRange(__CJGCFlags, __CJGCFlagsSize);
    updateRange(__CJReflectPkgInfo, __CJGCReflectPkgInfoSize);
    updateRange(__CJReflectGV, __CJReflectGVSize);
    updateRange(__CJReflectGI, __CJReflectGISize);
    updateRange(__CJTypeExt, __CJTypeExtSize);
    __CJMetadataSize = end == 0 ? 0 : static_cast<unsigned long>(end - start);
}
}
