// Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
// This source file is part of the Cangjie project, licensed under Apache-2.0
// with Runtime Library Exception.
//
// See https://cangjie-lang.cn/pages/LICENSE for license information.


#include <cinttypes>

#include "Base/Log.h"
#include "Heap/Heap.h"
#include "ObjectManager.inline.h"
#include "ExceptionManager.inline.h"
#include "ObjectModel/FieldInfo.h"
#include "Mutator/Mutator.h"

namespace MapleRuntime {
static bool IsKnownLayoutStruct(TypeInfo* type)
{
    // Version 0 does not describe whether a generic struct has a fixed layout.
    return type->IsStruct() && type->GetReflectionVersion() != 0 && !type->IsUnknownSize();
}

ScopedAllocBuffer::~ScopedAllocBuffer()
{
    if (mutator != nullptr) {
        // Remove roots in reverse registration order. Native frame roots are
        // appended to the Mutator list, so this normally lets Mutator remove
        // each root with pop_back() instead of searching the list.
        for (auto root = nativeFrameRoots.rbegin(); root != nativeFrameRoots.rend(); ++root) {
            mutator->RemoveNativeFrameRoot(*root);
        }
    }
    // Every AddRawPointerObject call has one matching removal. Keep duplicates:
    // the collector counts pins per registration, so each increment needs a decrement.
    for (BaseObject* obj : pinnedObjects) {
        Heap::GetHeap().GetCollector().RemoveRawPointerObject(obj);
    }
    AllocBuffer* buffer = AllocBuffer::GetAllocBuffer();
    if (buffer != nullptr) {
        buffer->CommitRawPointerRegions();
    }
    // Free off-heap struct snapshots created by AddCJArg via ReadStruct.
    for (void* buf : argBuffers) {
        if (buf != nullptr) {
            free(buf);
        }
    }
    argBuffers.clear();
}

ObjectRef* ScopedAllocBuffer::AddNativeFrameRoot(BaseObject* obj)
{
    if (mutator == nullptr) {
        mutator = ThreadLocal::GetMutator();
    }
    CHECK_DETAIL(mutator != nullptr, "reflected invocation has no mutator");
    ObjectRef* root = mutator->AddNativeFrameRoot(obj);
    nativeFrameRoots.emplace_back(root);
    return root;
}

void ScopedAllocBuffer::AddNativeFrameRootAndPin(BaseObject* obj)
{
    if (obj == nullptr) {
        return;
    }
    // Do not coalesce repeated references: each pin registration is paired with
    // one root and one RemoveRawPointerObject call in the destructor.
    pinnedObjects.emplace_back(obj);
    Heap::GetHeap().GetCollector().AddRawPointerObject(obj);
    AddNativeFrameRoot(obj);
}

void ScopedAllocBuffer::AddNativeValueRootsAndPin(TypeInfo* typeInfo, void* value)
{
    if (typeInfo == nullptr || value == nullptr || !typeInfo->HasRefField()) {
        return;
    }
    typeInfo->GetGCTib().ForEachBitmapWord(reinterpret_cast<MAddress>(value), [this](RefField<>& field) {
        BaseObject* obj = field.GetTargetObject();
        // Some reference-bearing value types can contain references to static
        // or otherwise non-managed storage. Such addresses are already stable
        // and cannot be passed to AddRawPointerObject, which expects a heap
        // address with region metadata.
        if (obj != nullptr && Heap::IsHeapAddress(obj)) {
            AddNativeFrameRootAndPin(obj);
        }
    });
}
void* ParameterInfo::GetAnnotations(TypeInfo* arrayTi)
{
    ScopedAllocBuffer scopedAllocBuffer;
    CHECK_DETAIL(arrayTi != nullptr, "arrayTi is nullptr");
    U32 size = arrayTi->GetInstanceSize();
    MSize objSize = MRT_ALIGN(size + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
    MObject* obj = ObjectManager::NewObject(arrayTi, objSize, AllocType::RAW_POINTER_OBJECT);
    if (obj == nullptr) {
        ExceptionManager::OutOfMemory();
        return nullptr;
    }
    if (annotationMethod == 0) {
        return obj;
    }
    ArgValue values;
    uintptr_t structRet[ARRAY_STRUCT_SIZE];
    values.AddReference(reinterpret_cast<BaseObject*>(structRet));
    uintptr_t threadData = MapleRuntime::MRT_GetThreadLocalData();
#if defined(__aarch64__)
    ApplyCangjieMethodStub(values.GetData(), reinterpret_cast<void*>(values.GetStackSize()),
                           reinterpret_cast<void*>(annotationMethod), reinterpret_cast<void*>(threadData), structRet);
#else
    ApplyCangjieMethodStub(values.GetData(), values.GetStackSize(), annotationMethod, threadData);
#endif

    Heap::GetBarrier().WriteStruct(obj, reinterpret_cast<Uptr>(obj) + TYPEINFO_PTR_SIZE,
        size, reinterpret_cast<Uptr>(structRet), size);
    return obj;
}

void ParameterInfo::SetName(const char* paraName)
{
    name.refOffset = reinterpret_cast<Uptr>(paraName) - reinterpret_cast<Uptr>(&name);
}

void* MethodInfo::MemoryAlloc(size_t cnt, size_t size)
{
    if (size == 0) {
        return nullptr;
    }
    void* mem = calloc(cnt, size);
    CHECK_DETAIL(mem != nullptr, "MethodInfo::MemoryAlloc failed");
    return mem;
}

void MethodInfo::MemoryFree(void* ptr)
{
    if (ptr != nullptr) {
        free(ptr);
        ptr = nullptr;
    }
}

void* MethodInfo::GetEntryPoint()
{
    void* funcEntryPoint = reinterpret_cast<void*>(entryPoint);
    return funcEntryPoint;
}

void MethodInfo::SetMethodName(const char* methodName)
{
    name.refOffset = reinterpret_cast<Uptr>(methodName) - reinterpret_cast<Uptr>(&name);
}

void MethodInfo::SetActualParameterInfos(Uptr actualParaInfosAddr)
{
    actualParameterInfos.refOffset = actualParaInfosAddr - reinterpret_cast<Uptr>(&actualParameterInfos);
}

void MethodInfo::SetGenericParameterInfos(Uptr genericParamInfosAddr)
{
    genericParameterInfos.refOffset = genericParamInfosAddr - reinterpret_cast<Uptr>(&genericParameterInfos);
}

void* MethodInfo::GetAnnotations(TypeInfo* arrayTi)
{
    ScopedAllocBuffer scopedAllocBuffer;
    CHECK_DETAIL(arrayTi != nullptr, "arrayTi is nullptr");
    U32 size = arrayTi->GetInstanceSize();
    MSize objSize = MRT_ALIGN(size + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
    MObject* obj = ObjectManager::NewObject(arrayTi, objSize, AllocType::RAW_POINTER_OBJECT);
    if (obj == nullptr) {
        ExceptionManager::OutOfMemory();
        return nullptr;
    }
    if (annotationMethod == 0) {
        return obj;
    }
    ArgValue values;
    uintptr_t structRet[ARRAY_STRUCT_SIZE];
    values.AddReference(reinterpret_cast<BaseObject*>(structRet));
    uintptr_t threadData = MapleRuntime::MRT_GetThreadLocalData();
#if defined(__aarch64__)
    ApplyCangjieMethodStub(values.GetData(), reinterpret_cast<void*>(values.GetStackSize()),
                           reinterpret_cast<void*>(annotationMethod), reinterpret_cast<void*>(threadData), structRet);
#else
    ApplyCangjieMethodStub(values.GetData(), values.GetStackSize(), annotationMethod, threadData);
#endif

    Heap::GetBarrier().WriteStruct(obj, reinterpret_cast<Uptr>(obj) + TYPEINFO_PTR_SIZE,
        size, reinterpret_cast<Uptr>(structRet), size);
    return obj;
}

// class CA<T> {}
// class A<T> {
//     public foo0(x: T) { 1 }
//     public foo0(x: CA<T>) { 1 }
// }
// The type of the generic parameter is determined when the CA instantiates
ParameterInfoRef MethodInfo::GetActualParameterInfo(U32 index, bool isFromTypeTemplate)
{
    if (index >= GetNumOfActualParameterInfos()) {
        return nullptr;
    }
    ParameterInfoRef pi = actualParameterInfos.GetDataRef() + index;
    if (declaringTi == nullptr || isFromTypeTemplate) {
        return pi;
    }
    TypeInfo* actualParameterType = pi->GetType();
    if (!actualParameterType->IsGeneric()) {
        return pi;
    }
    GenericTypeInfo* genericTi = reinterpret_cast<GenericTypeInfo*>(actualParameterType);
    TypeInfo* ti = GetActualTypeFromGenericType(genericTi, nullptr);
    if (ti != nullptr) {
        // A bare type parameter still uses the boxed ABI, even when instantiated
        // with a fixed-layout struct. Composite fixed-layout structs use payloads.
        if (genericTi->IsGeneric() || !IsKnownLayoutStruct(ti)) {
            pi->SetGeneric();
        }
        pi->SetType(ti);
    }
    return pi;
}

bool MethodInfo::HasSRet()
{
    return (static_cast<bool>(modifier & MODIFIER_HAS_SRET0) ||
            static_cast<bool>(modifier & MODIFIER_HAS_SRET1) ||
            static_cast<bool>(modifier & MODIFIER_HAS_SRET2) ||
            static_cast<bool>(modifier & MODIFIER_HAS_SRET3));
}

GenericTypeInfo* MethodInfo::GetGenericParameterInfo(U32 index)
{
    if (index >= GetNumOfGenericParameterInfos()) {
        return nullptr;
    }
    GenericParameterInfo* genericParameterInfo = genericParameterInfos.GetDataRef() + index;
    return genericParameterInfo->GetType();
}

bool MethodInfo::CheckGenericConstraint(GenericTypeInfo* genericTi, TypeInfo* ti, void* genericArgsArray)
{
    U32 genericConstraintCnt = genericTi->GetGenericConstraintNum();
    for (U32 idx = 0; idx < genericConstraintCnt; ++idx) {
        TypeInfo* genericConstraintTi = genericTi->GetGenericConstraint(idx);
        if (genericConstraintTi->IsGeneric()) {
            genericConstraintTi =
                GetActualTypeFromGenericType(reinterpret_cast<GenericTypeInfo*>(genericConstraintTi), genericArgsArray);
        }
        if (ti == nullptr || !ti->IsGenericConstraintSatisfied(genericConstraintTi)) {
            return false;
        }
    }
    return true;
}

bool MethodInfo::CheckMethodActualArgs(void* genericArgsArray, void* actualArgsArray)
{
    // check Generic Constrains
    U16 genericArgCnt = GetNumOfGenericParameterInfos();
    for (U16 genericIdx = 0; genericIdx < genericArgCnt; ++genericIdx) {
        GenericTypeInfo* genericTi = GetGenericParameterInfo(genericIdx);
        TypeInfo* ti = GetActualTypeFromGenericType(genericTi, genericArgsArray);
        // Compiled methods require concrete types, not unbound generic metadata.
        if (ti == nullptr || ti->IsGeneric()) {
            return false;
        }
        if (genericTi->GetGenericConstraintNum() > 0 && !CheckGenericConstraint(genericTi, ti, genericArgsArray)) {
            return false;
        }
    }

    CJArray* actualArgs = static_cast<CJArray*>(actualArgsArray);
    RefField<false>* actualRawPtrField = reinterpret_cast<RefField<false>*>(&(actualArgs->rawPtr));
    CJRawArray* cjRawArray = reinterpret_cast<CJRawArray*>(
        Heap::GetBarrier().ReadReference(nullptr, *actualRawPtrField));
    if (!IsValidArrayView(actualArgs, cjRawArray)) {
        return false;
    }
    U64 actualArgCnt = actualArgs->length;
    if (actualArgCnt != GetNumOfActualParameterInfos()) {
        return false;
    }
    ObjRef rawArray = reinterpret_cast<ObjRef>(cjRawArray);
    RefField<false>* refField = reinterpret_cast<RefField<false>*>(&(cjRawArray->data)) + actualArgs->start;
    for (U64 actualArgIdx = 0; actualArgIdx < actualArgCnt; ++actualArgIdx) {
        ObjRef argObj = static_cast<ObjRef>(Heap::GetBarrier().ReadReference(rawArray, *refField));
        ParameterInfo* actualParameterInfo = GetActualParameterInfo(actualArgIdx);
        TypeInfo* argType = actualParameterInfo->GetType();
        if (argType->IsGeneric()) {
            argType = GetActualTypeFromGenericType(reinterpret_cast<GenericTypeInfo*>(argType), genericArgsArray);
        }
        if (argType == nullptr) {
            return false;
        }
        refField++;
        if (!argObj->GetTypeInfo()->IsSubType(argType)) {
            return false;
        }
    }
    return true;
}

TypeInfo* MethodInfo::GetActualTypeFromGenericTypeImpl(GenericTypeInfo* genericTi, void* genericArgs)
{
    TypeTemplate* tt = genericTi->GetSourceGeneric();
    U8 argsCnt = genericTi->GetGenericArgsNum();
    void* tmp = MemoryAlloc(argsCnt, TYPEINFO_PTR_SIZE);
    TypeInfo** args = static_cast<TypeInfo**>(tmp);

    CHECK_DETAIL(argsCnt <= 0 || args != nullptr,
                 "GetActualTypeFromGenericType: allocate type args failed");

    for (U8 idx = 0; idx < argsCnt; ++idx) {
        TypeInfo* ti = reinterpret_cast<TypeInfo*>(genericTi->GetGenericArg(idx));
        if (ti->IsGeneric()) {
            TypeInfo* argTi = GetActualTypeFromGenericType(reinterpret_cast<GenericTypeInfo*>(ti), genericArgs);
            if (argTi == nullptr) {
                argTi = GetActualTypeFromGenericType(reinterpret_cast<GenericTypeInfo*>(ti), nullptr);
            }
            if (argTi == nullptr || argTi->IsGeneric()) {
                free(tmp);
                return nullptr;
            }
            args[idx] = argTi;
        } else {
            args[idx] = ti;
        }
    }
    TypeInfo* actualTi = TypeInfoManager::GetTypeInfoManager().GetOrCreateTypeInfo(tt, argsCnt, args);
    free(tmp);
    return actualTi;
}

TypeInfo* MethodInfo::GetReturnType()
{
    if (!returnType->IsGeneric()) {
        return returnType;
    }
    GenericTypeInfo* genericTi = reinterpret_cast<GenericTypeInfo*>(returnType);
    TypeInfo* actualTypeInfo = GetActualTypeFromGenericType(genericTi, nullptr);
    if (actualTypeInfo != nullptr) {
        return actualTypeInfo;
    }
    return returnType;
}

TypeInfo* MethodInfo::GetActualTypeFromGenericType(GenericTypeInfo* genericTi, void* genericArgs)
{
    if (genericTi->IsGeneric() && genericArgs != nullptr) {
        for (U32 idx = 0; idx < genericParametersCnt; ++idx) {
            GenericTypeInfo* genericParamType = GetGenericParameterInfo(idx);
            if (genericTi == genericParamType) {
                CJArray* genericArray = static_cast<CJArray*>(genericArgs);
                RefField<false>* genericRawPtrField = reinterpret_cast<RefField<false>*>(&(genericArray->rawPtr));
                CJRawArray* genericRawArray = reinterpret_cast<CJRawArray*>(
                    Heap::GetBarrier().ReadReference(nullptr, *genericRawPtrField));
                CHECK_DETAIL(IsValidArrayView(genericArray, genericRawArray),
                             "GetActualTypeFromGenericType: invalid generic argument view");
                CHECK_DETAIL(idx < genericArray->length,
                             "GetActualTypeFromGenericType: generic argument index out of bounds");
                Uptr base = reinterpret_cast<Uptr>(&(genericRawArray->data)) + genericArray->start * TYPEINFO_PTR_SIZE;
                TypeInfo* ti = *reinterpret_cast<TypeInfo**>(base + idx * TYPEINFO_PTR_SIZE);
                return ti;
            }
        }
    }

    if (genericTi->IsGeneric() && genericArgs == nullptr) {
        if (declaringTi == nullptr) {
            return nullptr;
        }
        // genericTi is not generic parameter
        ReflectInfo* reflectInfo = declaringTi->GetReflectInfo();
        if (!declaringTi->IsGenericTypeInfo()) {
            return nullptr;
        }
        GenericTypeInfo* genericTypeInfo =
            reinterpret_cast<GenericTypeInfo*>(reflectInfo->GetDeclaringGenericTypeInfo());
        for (U8 idx = 0; idx < genericTypeInfo->GetGenericArgsNum(); ++idx) {
            GenericTypeInfo* genericArg = static_cast<GenericTypeInfo*>(genericTypeInfo->GetGenericArg(idx));
            if (genericArg == genericTi) {
                TypeInfo** typeArgs = declaringTi->GetTypeArgs();
                TypeInfo* ti = typeArgs[idx];
                return ti;
            }
        }
    }

    if (genericTi->IsGenericCustom()) {
        TypeInfo* ti = GetActualTypeFromGenericTypeImpl(genericTi, genericArgs);
        return ti;
    }
    return nullptr;
}

void MethodInfo::AddCJArg(ArgValue *argValues, TypeInfo *argType, ObjRef argObj,
                          ScopedAllocBuffer& allocBuffer)
{
    I8 type = argType->GetType();
    size_t offset = 8;
    switch (type) {
        case TypeKind::TYPE_KIND_NOTHING:
        case TypeKind::TYPE_KIND_UNIT: {
            argValues->AddInt64(0);
            break;
        }
        case TypeKind::TYPE_KIND_BOOL:
        case TypeKind::TYPE_KIND_RUNE:
        case TypeKind::TYPE_KIND_UINT8:
        case TypeKind::TYPE_KIND_UINT16:
        case TypeKind::TYPE_KIND_UINT32:
        case TypeKind::TYPE_KIND_UINT64:
        case TypeKind::TYPE_KIND_UINT_NATIVE:
        case TypeKind::TYPE_KIND_INT8:
        case TypeKind::TYPE_KIND_INT16:
        case TypeKind::TYPE_KIND_INT32:
        case TypeKind::TYPE_KIND_INT64:
        case TypeKind::TYPE_KIND_INT_NATIVE:
        case TypeKind::TYPE_KIND_CSTRING:
        case TypeKind::TYPE_KIND_CPOINTER:
        case TypeKind::TYPE_KIND_CFUNC: {
            argValues->AddInt64(argObj->Load<I64>(offset));
            break;
        }
        case TypeKind::TYPE_KIND_FLOAT16:
        case TypeKind::TYPE_KIND_FLOAT32:
        case TypeKind::TYPE_KIND_FLOAT64: {
            argValues->AddFloat64(argObj->Load<F64>(offset));
            break;
        }
        case TypeKind::TYPE_KIND_CLASS:
        case TypeKind::TYPE_KIND_EXPORTED_REF:
        case TypeKind::TYPE_KIND_FOREIGN_PROXY:
        case TypeKind::TYPE_KIND_WEAKREF_CLASS:
        case TypeKind::TYPE_KIND_INTERFACE:
        case TypeKind::TYPE_KIND_TEMP_ENUM:
        case TypeKind::TYPE_KIND_RAWARRAY:
        case TypeKind::TYPE_KIND_FUNC: {
            argValues->AddReference(argObj);
            break;
        }
        case TypeKind::TYPE_KIND_ENUM: {
            if (argType->IsZeroSizedEnum()) {
                // Zero-sized enum same as Unit and Nothing, its payload is empty.
                argValues->AddInt64(0);
            } else if (argType->IsEnumKind0()) {
                // When enumkind0, except zero-sized enum, is used as a function parameter,
                // the actual argument passed is the tag value of the enum.
                argValues->AddInt64(argObj->Load<I32>(offset));
            } else if (argType->IsOptionLikeRefEnum()) {
                // When option-like-ref is used as a function parameter,
                // the actual argument passed is the object pointed to by the ref.
                ObjRef innerRef = static_cast<ObjRef>(
                    Heap::GetBarrier().ReadReference(argObj, argObj->GetRefField(offset)));
                argValues->AddReference(innerRef);
            } else {
                MSize typeSize = argType->GetInstanceSize();
                // Enum constructor objects are allocated using the selected
                // constructor's payload size, while their object header points
                // at the parent enum TypeInfo, whose size is the largest case.
                // Copy only the active constructor layout into a zeroed ABI
                // snapshot large enough for both layouts.
                EnumInfo* enumInfo = argType->GetEnumInfo();
                if (enumInfo == nullptr && argType->IsEnumCtor()) {
                    enumInfo = argType->GetSuperTypeInfo()->GetEnumInfo();
                }
                CHECK_DETAIL(enumInfo != nullptr, "MethodInfo::AddCJArg enum info is null");
                I32 tag = FieldInitializer::GetEnumTag(argObj, argType);
                CHECK_DETAIL(tag >= 0 && static_cast<U32>(tag) < enumInfo->GetNumOfEnumCtor(),
                             "MethodInfo::AddCJArg enum tag is invalid");
                TypeInfo* ctorType = enumInfo->GetCtorTypeInfo(static_cast<U32>(tag));
                MSize payloadSize = ctorType->GetInstanceSize();
                MSize snapshotSize = payloadSize > typeSize ? payloadSize : typeSize;
                void* dst = MemoryAlloc(1, snapshotSize);
                allocBuffer.GetArgBuffers().push_back(dst);
                Heap::GetBarrier().ReadStruct(
                    reinterpret_cast<MAddress>(dst),
                    argObj,
                    reinterpret_cast<MAddress>(reinterpret_cast<Uptr>(argObj) + TYPEINFO_PTR_SIZE),
                    payloadSize);
                allocBuffer.AddNativeValueRootsAndPin(ctorType, dst);
                argValues->AddInt64(reinterpret_cast<Uptr>(dst));
            }
            break;
        }
        case TypeKind::TYPE_KIND_TUPLE:
        case TypeKind::TYPE_KIND_STRUCT:
        case TypeKind::TYPE_KIND_VARRAY: {
            MSize typeSize = argType->GetInstanceSize();
            if (typeSize == 0) {
                argValues->AddInt64(0);
                break;
            }
            void* dst = nullptr;
            if (argType->HasRefField()) {
                dst = MemoryAlloc(1, typeSize);
                allocBuffer.GetArgBuffers().push_back(dst);
                Heap::GetBarrier().ReadStruct(
                    reinterpret_cast<MAddress>(dst),
                    argObj,
                    reinterpret_cast<MAddress>(reinterpret_cast<Uptr>(argObj) + TYPEINFO_PTR_SIZE),
                    typeSize);
                allocBuffer.AddNativeValueRootsAndPin(argType, dst);
            } else {
                dst = MemoryAlloc(1, typeSize);
                allocBuffer.GetArgBuffers().push_back(dst);
                Heap::GetBarrier().ReadStruct(
                    reinterpret_cast<MAddress>(dst),
                    argObj,
                    reinterpret_cast<MAddress>(reinterpret_cast<Uptr>(argObj) + TYPEINFO_PTR_SIZE),
                    typeSize);
            }
            argValues->AddInt64(reinterpret_cast<Uptr>(dst));
            break;
        }
        default:
            LOG(RTLOG_FATAL, "MethodInfo::AddCJArg no type matched");
    }
    return;
}

void MethodInfo::PrepareCJMethodActualArgs(ArgValue* argValues, void* actualArgsArray, void *genericArgsArray,
                                           ScopedAllocBuffer& allocBuffer)
{
    // Read rawPtr (ref to CJRawArray) through the GC read barrier instead of a raw
    // cast: if GC concurrently moves the CJRawArray, the raw read would return a
    // stale pointer and all downstream argObj reads would be garbage.
    CJArray* actualArgs = static_cast<CJArray*>(actualArgsArray);
    RefField<false>* rawPtrField = reinterpret_cast<RefField<false>*>(&(actualArgs->rawPtr));
    CJRawArray* cjRawArray = reinterpret_cast<CJRawArray*>(
        Heap::GetBarrier().ReadReference(nullptr, *rawPtrField));
    CHECK_DETAIL(IsValidArrayView(actualArgs, cjRawArray), "PrepareCJMethodActualArgs: invalid argument view");
    // Array slices share raw storage; only the view's range contains actual arguments.
    U64 actualArgCnt = actualArgs->length;
    ObjRef rawArray = reinterpret_cast<ObjRef>(cjRawArray);
    RefField<false>* refField = reinterpret_cast<RefField<false>*>(&(cjRawArray->data)) + actualArgs->start;
    for (U64 actualArgIdx = 0; actualArgIdx < actualArgCnt; ++actualArgIdx) {
        ObjRef argObj = static_cast<ObjRef>(Heap::GetBarrier().ReadReference(rawArray, *refField));
        ParameterInfo* actualParameterInfo = GetActualParameterInfo(actualArgIdx);
        TypeInfo* argType = actualParameterInfo->GetType();
        refField++;
        if (argType->IsGeneric()) {
            auto* genericTi = reinterpret_cast<GenericTypeInfo*>(argType);
            if (genericTi->IsGeneric()) {
                argValues->AddReference(argObj);
                continue;
            }
            TypeInfo* resolvedType = GetActualTypeFromGenericType(genericTi, genericArgsArray);
            CHECK_DETAIL(resolvedType != nullptr, "PrepareCJMethodActualArgs: unresolved parameter type");
            if (!IsKnownLayoutStruct(resolvedType)) {
                argValues->AddReference(argObj);
                continue;
            }
            argType = resolvedType;
        } else if (actualParameterInfo->IsGeneric()) {
            argValues->AddReference(argObj);
            continue;
        }
        if (argType->IsVArray()) {
            LOG(RTLOG_FATAL, "not support varray now!!!!\n");
        }
        AddCJArg(argValues, argType, argObj, allocBuffer);
    }
}

void MethodInfo::PrepareCJMethodGenericArgs(ArgValue* argValues, void* genericArgsArray)
{
    CJArray* genericArgs = static_cast<CJArray*>(genericArgsArray);
    RefField<false>* genericRawPtrField = reinterpret_cast<RefField<false>*>(&(genericArgs->rawPtr));
    CJRawArray* genericRawArray = reinterpret_cast<CJRawArray*>(
        Heap::GetBarrier().ReadReference(nullptr, *genericRawPtrField));
    CHECK_DETAIL(IsValidArrayView(genericArgs, genericRawArray), "PrepareCJMethodGenericArgs: invalid argument view");
    Uptr base = reinterpret_cast<Uptr>(&(genericRawArray->data)) + genericArgs->start * TYPEINFO_PTR_SIZE;
    U64 genericArgCnt = genericArgs->length;
    for (U64 idx = 0; idx < genericArgCnt; ++idx) {
        TypeInfo* ti = *reinterpret_cast<TypeInfo**>(base + idx * TYPEINFO_PTR_SIZE);
        argValues->AddInt64(reinterpret_cast<Uptr>(ti));
    }
}

void* MethodInfo::RetValueToAny(Value ret, void* sret, TypeInfo* retType)
{
    if (retType->IsRef()) {
        return ret.ref;
    } else if (retType->IsStruct() || retType->IsTuple() || retType->IsEnum()) {
        MSize typeSize = retType->GetInstanceSize();
        MSize size = MRT_ALIGN(typeSize + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
        MObject* obj = ObjectManager::NewObject(retType, size, AllocType::RAW_POINTER_OBJECT);
        if (obj == nullptr) {
            ExceptionManager::CheckAndThrowPendingException("ObjectManager::NewObject return nullptr");
            return nullptr;
        }
        if (typeSize == 0) {
            return obj;
        }
        if (HasSRetNotGeneric() || HasSRetWithKnowGenericStruct()) {
            Heap::GetBarrier().WriteStruct(obj, reinterpret_cast<Uptr>(obj) + TYPEINFO_PTR_SIZE,
                                           typeSize, reinterpret_cast<Uptr>(sret), typeSize);
        } else if (retType->IsEnum() && !HasSRetWithKnowGenericStruct()) {
            // Return type is enum type, and don't have sret, function actually returns the object body.
            Heap::GetBarrier().WriteStruct(obj, reinterpret_cast<Uptr>(obj) + TYPEINFO_PTR_SIZE,
                                           typeSize, reinterpret_cast<Uptr>(&ret), typeSize);
        } else {
            Heap::GetBarrier().WriteStruct(obj, reinterpret_cast<Uptr>(obj) + TYPEINFO_PTR_SIZE,
                                           typeSize, reinterpret_cast<Uptr>(ret.ref), typeSize);
        }
        return obj;
    } else if (retType->IsPrimitiveType()) {
        MSize size = MRT_ALIGN(retType->GetInstanceSize() + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
        MObject* obj = ObjectManager::NewObject(retType, size, AllocType::RAW_POINTER_OBJECT);
        if (obj == nullptr) {
            ExceptionManager::CheckAndThrowPendingException("ObjectManager::NewObject return nullptr");
            return nullptr;
        }
        if (retType->IsUnit()) {
            return obj;
        }
        if (memcpy_s(reinterpret_cast<void*>(reinterpret_cast<Uptr>(obj) + TYPEINFO_PTR_SIZE),
                     retType->GetInstanceSize(), &ret, retType->GetInstanceSize()) != EOK) {
            LOG(RTLOG_ERROR, "RetValueToAny memcpy_s fail");
        }
        return obj;
    } else if (retType->IsVArray()) {
        // VArray is only used to store value types,
        // so we can copy the memory directly
        MSize vArraySize = retType->GetFieldNum() * retType->GetComponentTypeInfo()->GetInstanceSize();
        MSize size = MRT_ALIGN(vArraySize + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
        MObject* obj = ObjectManager::NewObject(retType, size, AllocType::RAW_POINTER_OBJECT);
        if (obj == nullptr) {
            ExceptionManager::CheckAndThrowPendingException("ObjectManager::NewObject return nullptr");
            return nullptr;
        }
        if (vArraySize == 0) {
            return obj;
        }
        const void* source = (HasSRetNotGeneric() || HasSRetWithKnowGenericStruct())
            ? sret : reinterpret_cast<const void*>(ret.ref);
        if (memcpy_s(reinterpret_cast<void*>(reinterpret_cast<Uptr>(obj) + TYPEINFO_PTR_SIZE), vArraySize,
            source, vArraySize) != EOK) {
            LOG(RTLOG_ERROR, "RetValueToAny memcpy_s fail");
        }
        return obj;
    } else {
        LOG(RTLOG_FATAL, "%s not to supported", retType->GetName());
    }
    return nullptr;
}

Value MethodInfo::ApplyCJMethodImpl(ArgValue* argValues, void** sretSlot)
{
    Value ret;
    ret.ref = nullptr;
    uintptr_t threadData = MapleRuntime::MRT_GetThreadLocalData();
    if (returnType->IsFloat16() || returnType->IsFloat32()) {
        ret.f = ApplyCangjieMethodStubFloat32(argValues->GetData(), reinterpret_cast<void*>(argValues->GetStackSize()),
            GetEntryPoint(), reinterpret_cast<void*>(threadData));
    } else if (returnType->IsFloat64()) {
        ret.d = ApplyCangjieMethodStubFloat64(argValues->GetData(), reinterpret_cast<void*>(argValues->GetStackSize()),
            GetEntryPoint(), reinterpret_cast<void*>(threadData));
#if defined(__aarch64__)
    } else if (HasSRetWithGeneric()) {
        ret.l = reinterpret_cast<Uptr>(ApplyCangjieMethodStub(argValues->GetData(),
            reinterpret_cast<void*>(argValues->GetStackSize()), GetEntryPoint(),
            reinterpret_cast<void*>(threadData), sretSlot));
    } else {
        ret.l = reinterpret_cast<Uptr>(ApplyCangjieMethodStub(argValues->GetData(),
            reinterpret_cast<void*>(argValues->GetStackSize()), GetEntryPoint(),
            reinterpret_cast<void*>(threadData), sretSlot == nullptr ? nullptr : *sretSlot));
    }
#else
    } else {
        ret.l = reinterpret_cast<Uptr>(ApplyCangjieMethodStub(argValues->GetData(), argValues->GetStackSize(),
            GetEntryPoint(), threadData));
    }
#endif
    if (ExceptionManager::HasPendingException()) {
        ExceptionManager::ThrowPendingException();
    }
    if (GetReturnType()->IsUnit()) {
        ret.ref = nullptr;
    }
    return ret;
}

void MethodInfo::PrepareSRet(ArgValue* argValues, void**& sretSlot, TypeInfo* retType)
{
    U32 size = retType->IsVArray() ? retType->GetFieldNum() *
        retType->GetComponentTypeInfo()->GetInstanceSize() : retType->GetInstanceSize();
    sretSlot = static_cast<void**>(MemoryAlloc(1, sizeof(void*)));
    CHECK_DETAIL(sretSlot != nullptr, "PrepareSRet: allocate native sret slot failed");
    if (sretSlot == nullptr) {
        return;
    }
    if (HasSRetNotGeneric() || HasSRetWithKnowGenericStruct()) {
        *sretSlot = MemoryAlloc(1, size);
        CHECK_DETAIL(size == 0 || *sretSlot != nullptr, "PrepareSRet: allocate native sret buffer failed");
#if defined(__aarch64__)
#else
        argValues->AddReference(static_cast<BaseObject*>(*sretSlot));
#endif
        return;
    } else if (HasSRetWithGeneric()) {
        U32 objSize = MRT_ALIGN(size + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
        *sretSlot = ObjectManager::NewObject(retType, objSize, AllocType::RAW_POINTER_OBJECT);
        CHECK_DETAIL(*sretSlot != nullptr, "PrepareSRet: allocate sret object failed");
#if defined(__aarch64__)
#else
        argValues->AddInt64(reinterpret_cast<Uptr>(sretSlot));
#endif
        return;
    } else if (HasSRetWithUnknowGenericStruct()) {
        U32 objSize = MRT_ALIGN(size + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
        *sretSlot = ObjectManager::NewObject(retType, objSize, AllocType::RAW_POINTER_OBJECT);
        CHECK_DETAIL(*sretSlot != nullptr, "PrepareSRet: allocate sret object failed");
#if defined(__aarch64__)
#else
        argValues->AddInt64(reinterpret_cast<Uptr>(*sretSlot));
#endif
        return;
    }
    LOG(RTLOG_FATAL, "unreachable!!!");
}

void* MethodInfo::ApplyCJMethod(ObjRef instanceObj, void* genericArgs, void* actualArgs, TypeInfo* thisTypeInfo)
{
    ScopedAllocBuffer scopedAllocBuffer;
    // Off-heap struct snapshots created by AddCJArg via ReadStruct; freed after
    // ApplyCJMethodImpl returns since the cjc setter consumes them synchronously.
    std::vector<void*>& argBuffers = scopedAllocBuffer.GetArgBuffers();
    ArgValue argValues;
    void** sretSlot = nullptr;
    TypeInfo* retType = GetReturnType();
    U8 reflectVersion = 0;
    if (declaringTi != nullptr) {
        reflectVersion = declaringTi->GetReflectionVersion();
    }
    if (HasSRet()) {
        if (retType->IsGeneric()) {
            retType = GetActualTypeFromGenericType(reinterpret_cast<GenericTypeInfo*>(retType), genericArgs);
        }
        PrepareSRet(&argValues, sretSlot, retType);
        if ((HasSRetWithGeneric() || HasSRetWithUnknowGenericStruct()) && sretSlot != nullptr && *sretSlot != nullptr) {
            scopedAllocBuffer.AddNativeFrameRootAndPin(static_cast<BaseObject*>(*sretSlot));
        }
    }
    if (instanceObj != nullptr) {
        // Generic enum metadata lacks the receiver's unknown-size ABI flag. Keep the managed
        // object header so methods compiled for a type-dependent layout can read it safely.
        // For backward compatibility, version 0 uses IsGenericTypeInfo() instead of IsUnknownSize().
        bool isUnknownSize = (reflectVersion == 0) ? declaringTi->IsGenericTypeInfo() : declaringTi->IsUnknownSize();
        bool isEnum = declaringTi->IsEnum() || declaringTi->IsTempEnum();
        if (isEnum && !isUnknownSize &&
            (!declaringTi->IsGenericTypeInfo() || declaringTi->IsEnumKind0())) {
            // Enum receiver ABI depends on the enum representation. EnumKind0 is passed as its
            // i32 tag, option-like reference enums are passed as their associated reference,
            // and the remaining known-size value layouts use a copied payload pointer.
            if (declaringTi->IsZeroSizedEnum()) {
                argValues.AddInt64(0);
            } else if (declaringTi->IsEnumKind0()) {
                argValues.AddInt64(instanceObj->Load<I32>(TYPEINFO_PTR_SIZE));
            } else if (declaringTi->IsOptionLikeRefEnum()) {
                ObjRef associatedRef = static_cast<ObjRef>(Heap::GetBarrier().ReadReference(
                    instanceObj, instanceObj->GetRefField(TYPEINFO_PTR_SIZE)));
                argValues.AddReference(associatedRef);
            } else if (declaringTi->IsEnumKind1()) {
                argValues.AddReference(instanceObj);
            } else {
                MSize thisSize = declaringTi->GetInstanceSize();
                void* thisDst = MemoryAlloc(1, thisSize);
                PRINT_FATAL_IF(thisDst == nullptr, "ApplyCJMethod enum this MemoryAlloc failed");
                argBuffers.push_back(thisDst);
                Heap::GetBarrier().ReadStruct(
                    reinterpret_cast<MAddress>(thisDst),
                    instanceObj,
                    reinterpret_cast<MAddress>(reinterpret_cast<Uptr>(instanceObj) + TYPEINFO_PTR_SIZE),
                    thisSize);
                argValues.AddInt64(reinterpret_cast<Uptr>(thisDst));
            }
        } else if (declaringTi->IsStruct() && !isUnknownSize) {
            bool needsBasePtr = static_cast<bool>(modifier & MODIFIER_MUT);
            MSize thisSize = declaringTi->GetInstanceSize();
            if (thisSize == 0) {
                argValues.AddInt64(0);
                if (needsBasePtr) {
                    argValues.AddInt64(0);
                }
            } else {
                // Keep the value receiver in a typed, pinned heap object. The callee may
                // write reference fields into its mutable `this` value after entry; a
                // one-time scan of an off-heap copy cannot keep those new references alive.
                // Root a managed input receiver before allocation, which can trigger GC.
                ObjectRef* sourceRoot = nullptr;
                if (Heap::IsHeapAddress(instanceObj)) {
                    sourceRoot = scopedAllocBuffer.AddNativeFrameRoot(instanceObj);
                }
                MSize thisObjSize = MRT_ALIGN(thisSize + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
                ObjRef thisObject = ObjectManager::NewObject(declaringTi, thisObjSize,
                    AllocType::RAW_POINTER_OBJECT);
                if (thisObject == nullptr) {
                    ExceptionManager::CheckAndThrowPendingException("failed to allocate reflected struct receiver");
                }
                scopedAllocBuffer.AddNativeFrameRootAndPin(thisObject);

                // Read the root's updated value after allocation. Non-heap receivers are stable.
                BaseObject* sourceObject = sourceRoot == nullptr ? instanceObj : sourceRoot->object;
                MAddress thisDst = reinterpret_cast<MAddress>(thisObject) + TYPEINFO_PTR_SIZE;
                MAddress source = reinterpret_cast<MAddress>(sourceObject) + TYPEINFO_PTR_SIZE;
                Heap::GetBarrier().WriteStruct(thisObject, thisDst, thisSize, source, thisSize);
                argValues.AddInt64(thisDst);
                if (needsBasePtr) {
                    // The value receiver is a managed snapshot, but the mutable value ABI
                    // expects a null base pointer for reference-field write barriers.
                    argValues.AddInt64(0);
                }
            }
        } else {
            argValues.AddReference(instanceObj);
        }
    } else {
        if (IsInitializer() && (declaringTi->IsClass() || (declaringTi->IsStruct() &&
            ((reflectVersion == 0) ? declaringTi->IsGenericTypeInfo() : declaringTi->IsUnknownSize())))) {
            U32 size = declaringTi->GetInstanceSize();
            MSize objSize = MRT_ALIGN(size + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
            instanceObj = ObjectManager::NewObject(declaringTi, objSize, AllocType::RAW_POINTER_OBJECT);
            if (instanceObj == nullptr) {
                ExceptionManager::CheckAndThrowPendingException("failed to allocate reflected receiver");
            }
            if (declaringTi->HasRefField()) {
                scopedAllocBuffer.AddNativeFrameRoot(instanceObj);
            }
            argValues.AddReference(instanceObj);
        } else if (IsInitializer() && declaringTi != nullptr && declaringTi->IsStruct()) {
            U32 size = declaringTi->GetInstanceSize();
            MSize objSize = MRT_ALIGN(size + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
            ObjRef receiverObj = ObjectManager::NewObject(declaringTi, objSize, AllocType::RAW_POINTER_OBJECT);
            if (receiverObj == nullptr) {
                ExceptionManager::CheckAndThrowPendingException("failed to allocate reflected struct receiver");
            }
            scopedAllocBuffer.AddNativeFrameRootAndPin(receiverObj);
            instanceObj = reinterpret_cast<ObjRef>(reinterpret_cast<Uptr>(receiverObj) + TYPEINFO_PTR_SIZE);
            argValues.AddInt64(reinterpret_cast<Uptr>(instanceObj));
            argValues.AddReference(nullptr); // add bp
        }
    }

    if (actualArgs != nullptr) {
        PrepareCJMethodActualArgs(&argValues, actualArgs, genericArgs, scopedAllocBuffer);
    }
    if (genericArgs != nullptr) {
        PrepareCJMethodGenericArgs(&argValues, genericArgs);
    }

    if (IsStaticMethod()) {
        argValues.AddInt64(reinterpret_cast<I64>(declaringTi));
        argValues.AddInt64(reinterpret_cast<I64>(thisTypeInfo));
    } else {
        argValues.AddInt64(reinterpret_cast<I64>(declaringTi));
    }
    // The stack parameters are increased by 8 bytes each time,
    // guaranteed $rbp 16-byte alignment, keep stackIdx is even
    if (argValues.GetStackIdx() % 2 != 0) {
        argValues.AddReference(nullptr);
    }
    Value ret = ApplyCJMethodImpl(&argValues, sretSlot);

    if (HasSRetWithGeneric()) {
        CHECK_DETAIL(sretSlot != nullptr, "ApplyCJMethod: sret slot is null");
        void* retObj = *sretSlot;
        MemoryFree(sretSlot);
        return retObj;
    }
    if (HasSRetWithUnknowGenericStruct()) {
#if defined(__aarch64__)
        CHECK_DETAIL(sretSlot != nullptr, "ApplyCJMethod: sret slot is null");
        void* retObj = *sretSlot;
        MemoryFree(sretSlot);
        return retObj;
#else
        MemoryFree(sretSlot);
        return ret.ref;
#endif
    }
    if (IsInitializer() && declaringTi != nullptr && (declaringTi->IsClass() || (declaringTi->IsStruct() &&
        ((reflectVersion == 0) ? declaringTi->IsGenericTypeInfo() : declaringTi->IsUnknownSize())))) {
        return instanceObj;
    } else if (IsInitializer() && declaringTi != nullptr && declaringTi->IsStruct()) {
        ret.ref = instanceObj;
        void* any = RetValueToAny(ret, sretSlot == nullptr ? nullptr : *sretSlot, declaringTi);
        MemoryFree(sretSlot == nullptr ? nullptr : *sretSlot);
        MemoryFree(sretSlot);
        return any;
    }
    void* any = RetValueToAny(ret, sretSlot == nullptr ? nullptr : *sretSlot, retType);
    MemoryFree(sretSlot == nullptr ? nullptr : *sretSlot);
    MemoryFree(sretSlot);
    return any;
}

DynamicMethodInfo::DynamicMethodInfo(ObjRef obj)
{
    this->instanceObj = obj;
    this->functionTi = obj->GetTypeInfo();
    TypeInfo* ti = nullptr;
    auto super = this->functionTi->GetSuperTypeInfo();
    if (this->functionTi->IsFunc()) {
        ti = this->functionTi;
    } else if (super != nullptr && super->IsFunc()) {
        ti = super;
    } else {
        LOG(RTLOG_FATAL, "DynamicMethodInfo: functionTi is not a function type");
    }

    TypeInfo* funcType = ti->GetTypeArgs()[0];
    this->parameterCount = funcType->GetTypeArgNum() - 1;
    this->entryPoint = *reinterpret_cast<Uptr*>(reinterpret_cast<Uptr>(obj) + TYPEINFO_PTR_SIZE);
    this->returnType = funcType->GetTypeArgs()[0];
    this->parameterTypes = &(funcType->GetTypeArgs()[1]);
}

void* DynamicMethodInfo::ApplyCangjieMethod(void* argsArray)
{
    if (argsArray == nullptr) {
        LOG(RTLOG_ERROR, "DynamicMethodInfo: argsArray is null");
        return nullptr;
    }
    ScopedAllocBuffer scopedAllocBuffer;
    ArgValue argValues;
    CJArray* args = static_cast<CJArray*>(argsArray);
    CJRawArray* cjRawArray = nullptr;
    if (!Heap::IsHeapAddress(argsArray)) {
        cjRawArray = args->rawPtr;
    } else {
        RefField<false>* rawPtrField = reinterpret_cast<RefField<false>*>(&(args->rawPtr));
        cjRawArray = reinterpret_cast<CJRawArray*>(Heap::GetBarrier().ReadReference(nullptr, *rawPtrField));
    }
    CHECK_DETAIL(IsValidArrayView(args, cjRawArray), "ApplyCangjieMethod: invalid argument view");
    U64 actualArgCount = args->length;
    if (actualArgCount != parameterCount) {
        LOG(RTLOG_FATAL, "DynamicMethodInfo: actualArgCount %" PRIu64 " != parameterCount %u",
            actualArgCount, parameterCount);
    }

    size_t retObjSize = MRT_ALIGN(returnType->GetInstanceSize() + TYPEINFO_PTR_SIZE, TYPEINFO_PTR_SIZE);
    ObjRef retObj = ObjectManager::NewObject(returnType, retObjSize, AllocType::RAW_POINTER_OBJECT);
    if (retObj == nullptr) {
        VLOG(REPORT, "ApplyCangjieMethod: new object failed and throw OutOfMemoryError");
        ExceptionManager::CheckAndThrowPendingException("ObjectManager::NewObject return nullptr");
    }
    scopedAllocBuffer.AddNativeFrameRootAndPin(retObj);
#if defined(__aarch64__)
#else
    argValues.AddInt64(reinterpret_cast<I64>(&retObj));
#endif
    argValues.AddReference(instanceObj);

    ObjRef rawArray = reinterpret_cast<ObjRef>(cjRawArray);
    RefField<false>* refField = reinterpret_cast<RefField<false>*>(&(cjRawArray->data)) + args->start;
    for (U64 actualArgIdx = 0; actualArgIdx < actualArgCount; ++actualArgIdx) {
        ObjRef argObj = static_cast<ObjRef>(Heap::GetBarrier().ReadReference(rawArray, *refField));
        argValues.AddReference(argObj);
        refField++;
    }

    // add outerTi
    argValues.AddInt64(reinterpret_cast<I64>(functionTi));
    // The stack parameters are increased by 8 bytes each time,
    // guaranteed $rbp 16-byte alignment, keep stackIdx is even
    if (argValues.GetStackIdx() % 2 != 0) {
        argValues.AddReference(nullptr);
    }
    uintptr_t threadData = MapleRuntime::MRT_GetThreadLocalData();
#if defined(__aarch64__)
    ApplyCangjieMethodStub(argValues.GetData(), reinterpret_cast<void*>(argValues.GetStackSize()),
        reinterpret_cast<void*>(entryPoint), reinterpret_cast<void*>(threadData), &retObj);
#else
    ApplyCangjieMethodStub(argValues.GetData(), argValues.GetStackSize(), entryPoint, threadData);
#endif

    if (ExceptionManager::HasPendingException()) {
        ExceptionManager::ThrowPendingException();
    }
    return retObj;
}
} // namespace MapleRuntime
