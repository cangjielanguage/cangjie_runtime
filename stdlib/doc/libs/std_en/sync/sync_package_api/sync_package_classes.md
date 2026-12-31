# Classes

## class AtomicBool

```cangjie
public class AtomicBool {
    public init(val: Bool)
}
```

Function: Provides atomic operation functions for the [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) type.

### init(Bool)

```cangjie
public init(val: Bool)
```

Function: Constructs an instance of the atomic type [AtomicBool](sync_package_classes.md#class-atomicbool) encapsulating a [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) data type, with its internal data initialized to the value of parameter `val`.

Parameters:

- val: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The initial value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicBool instance with initial value false
    let atomicBool = AtomicBool(false)
    println("Created an AtomicBool instance with initial value: ${atomicBool.load()}")

    // Set the value to true
    atomicBool.store(true)
    println("Value after modification: ${atomicBool.load()}")
}
```

Execution Result:

```text
Created an AtomicBool instance with initial value: false
Value after modification: true
```

### func compareAndSwap(Bool, Bool)

```cangjie
public func compareAndSwap(old: Bool, new: Bool): Bool
```

Function: CAS (Compare and Swap) operation using the [default memory ordering](sync_package_constants_vars.md#let-defaultmemoryorder-deprecated).

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

Parameters:

- old: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The value to compare with the current atomic type.
- new: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The value to write to the atomic type if the comparison is equal.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the compare-and-swap succeeds, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicBool instance with initial value false
    let atomicBool = AtomicBool(false)
    println("Initial value: ${atomicBool.load()}")

    // Attempt CAS: expect current value false, set new value true
    let result1 = atomicBool.compareAndSwap(false, true)
    println("Result of first CAS operation: ${result1}")
    println("Value after operation: ${atomicBool.load()}")

    // Attempt CAS again: expect current value false, but the actual value is already true, so it will fail
    let result2 = atomicBool.compareAndSwap(false, false)
    println("Result of second CAS operation: ${result2}")
    println("Value after operation: ${atomicBool.load()}")
}
```

Execution Result:

```text
Initial value: false
Result of first CAS operation: true
Value after operation: true
Result of second CAS operation: false
Value after operation: true
```

### func compareAndSwap(Bool, Bool, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: Bool, new: Bool, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: CAS operation using the memory ordering specified by `successOrder` on success and `failureOrder` on failure.

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

> **Note:**
>
> This will be deprecated in future versions. Use [compareAndSwap(Bool, Bool)](#func-compareandswapbool-bool) instead.

Parameters:

- old: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The value to compare with the current atomic type.
- new: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The value to write to the atomic type if the comparison is equal.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read-modify-write" operation if the CAS succeeds.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read" operation if the CAS fails.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the compare-and-swap succeeds, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicBool instance
    let atomicBool = AtomicBool(false)
    println("Initial value: ${atomicBool.load()}")

    // Use the deprecated compareAndSwap method with the MemoryOrder parameter
    let result = atomicBool.compareAndSwap(false, true, successOrder: SeqCst, failureOrder: SeqCst)
    println("Result of deprecated compareAndSwap method: ${result}")
    println("Value after operation: ${atomicBool.load()}")
}
```

Execution Result:

```text
Initial value: false
Result of deprecated compareAndSwap method: true
Value after operation: true
```

### func load()

```cangjie
public func load(): Bool
```

Function: Read operation using default memory ordering to read the value of the atomic type.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicBool instance with initial value true
    let atomicBool = AtomicBool(true)
    println("AtomicBool instance value: ${atomicBool.load()}")

    // Modify the value
    atomicBool.store(false)
    println("Value after modification: ${atomicBool.load()}")
}
```

Execution Result:

```text
AtomicBool instance value: true
Value after modification: false
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): Bool
```

Function: Read operation using the memory ordering specified by parameter `memoryOrder` to read the value of the atomic type.

> **Note:**
>
> This will be deprecated in future versions. Use [load()](#func-load) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicBool instance with initial value true
    let atomicBool = AtomicBool(true)
    println("AtomicBool instance value: ${atomicBool.load()}")

    // Use the deprecated load method with the MemoryOrder parameter
    let value = atomicBool.load(memoryOrder: SeqCst)
    println("Value read by deprecated load: ${value}")
}
```

Execution Result:

```text
AtomicBool instance value: true
Value read by deprecated load: true
```

### func store(Bool)

```cangjie
public func store(val: Bool): Unit
```

Function: Write operation using default memory ordering to write the value specified by parameter `val` to the atomic type.

Parameters:

- val: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The value to write to the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicBool instance with initial value false
    let atomicBool = AtomicBool(false)
    println("Initial value: ${atomicBool.load()}")

    // Use store to set the value to true
    atomicBool.store(true)
    println("Value after store: ${atomicBool.load()}")
}
```

Execution Result:

```text
Initial value: false
Value after store: true
```

### func store(Bool, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: Bool, memoryOrder!: MemoryOrder): Unit
```

Function: Write operation using the memory ordering specified by parameter `memoryOrder` to write the value specified by parameter `val` to the atomic type.

> **Note:**
>
> This will be deprecated in future versions. Use [store(Bool)](#func-storebool) instead.

Parameters:

- val: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The value to write to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicBool instance with initial value false
    let atomicBool = AtomicBool(false)
    println("Initial value: ${atomicBool.load()}")

    // Use the deprecated store method with the MemoryOrder parameter
    atomicBool.store(true, memoryOrder: SeqCst)
    println("Value after deprecated store: ${atomicBool.load()}")
}
```

Execution Result:

```text
Initial value: false
Value after deprecated store: true
```

### func swap(Bool)

```cangjie
public func swap(val: Bool): Bool
```

Function: Swap operation using default memory ordering to write the value specified by parameter `val` to the atomic type and return the value before the write.

Parameters:

- val: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The value to write to the atomic type.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The value before the write.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicBool instance with initial value false
    let atomicBool = AtomicBool(false)
    println("Initial value: ${atomicBool.load()}")

    // Use swap to replace the value with true and return the previous value
    let oldValue = atomicBool.swap(true)
    println("Previous value before swap: ${oldValue}")
    println("Current value after swap: ${atomicBool.load()}")

    // Swap the value again with false
    let oldValue2 = atomicBool.swap(false)
    println("Previous value before second swap: ${oldValue2}")
    println("Current value after second swap: ${atomicBool.load()}")
}
```

Execution Result:

```text
Initial value: false
Previous value before swap: false
Current value after swap: true
Previous value before second swap: true
Current value after second swap: false
```

### func swap(Bool, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: Bool, memoryOrder!: MemoryOrder): Bool
```

Function: Swap operation using the memory ordering specified by parameter `memoryOrder` to write the value specified by parameter `val` to the atomic type and return the value before the write.

> **Note:**
>
> This will be deprecated in future versions. Use [swap(Bool)](#func-swapbool) instead.

Parameters:

- val: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The value to write to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - The value before the write.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicBool instance with initial value false
    let atomicBool = AtomicBool(false)
    println("Initial value: ${atomicBool.load()}")

    // Use the deprecated swap method with the MemoryOrder parameter
    let oldValue = atomicBool.swap(true, memoryOrder: SeqCst)
    println("Previous value before deprecated swap: ${oldValue}")
    println("Current value after swap: ${atomicBool.load()}")
}
```

Execution Result:

```text
Initial value: false
Previous value before deprecated swap: false
Current value after swap: true
```

## class AtomicInt16

```cangjie
public class AtomicInt16 {
    public init(val: Int16)
}
```

Function: Provides atomic operation-related functions for the [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) type.

### init(Int16)

```cangjie
public init(val: Int16)
```

Function: Constructs an instance of the atomic type [AtomicInt16](sync_package_classes.md#class-atomicint16) encapsulating the [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) data type, with its internal data initialized to the value of parameter `val`.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The initial value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("Created an AtomicInt16 instance with initial value: ${atomicInt16.load()}")

    // Set the value to 20
    atomicInt16.store(20)
    println("Value after modification: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Created an AtomicInt16 instance with initial value: 10
Value after modification: 20
```

### func compareAndSwap(Int16, Int16)

```cangjie
public func compareAndSwap(old: Int16, new: Int16): Bool
```

Function: CAS (Compare-And-Swap) operation using the default memory ordering.

Compares whether the current value of the atomic type is equal to the value specified by parameter `old`. If equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

Parameters:

- old: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to compare with the current atomic type.
- new: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to write to the atomic type if the comparison is equal.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap is successful after comparison, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("Initial value: ${atomicInt16.load()}")

    // Attempt CAS: expect current value 10, set new value 20
    let result1 = atomicInt16.compareAndSwap(10, 20)
    println("Result of first CAS operation: ${result1}")
    println("Value after operation: ${atomicInt16.load()}")

    // Attempt CAS again: expect current value 10, but the actual value is already 20, so it will fail
    let result2 = atomicInt16.compareAndSwap(10, 30)
    println("Result of second CAS operation: ${result2}")
    println("Value after operation: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of first CAS operation: true
Value after operation: 20
Result of second CAS operation: false
Value after operation: 20
```

### func compareAndSwap(Int16, Int16, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: Int16, new: Int16, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: CAS operation using the memory ordering specified by `successOrder` on success and `failureOrder` on failure.

Compares whether the current value of the atomic type is equal to the value specified by parameter `old`. If equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

> **Note:**
>
> This method will be deprecated in future versions. Use [compareAndSwap(Int16, Int16)](#func-compareandswapint16-int16) instead.

Parameters:

- old: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to compare with the current atomic type.
- new: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to write to the atomic type if the comparison is equal.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read-modify-write" operation upon successful CAS.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read" operation upon failed CAS.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap is successful after comparison, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("Initial value: ${atomicInt16.load()}")

    // Use the deprecated compareAndSwap method with the MemoryOrder parameter
    let result = atomicInt16.compareAndSwap(10, 20, successOrder: SeqCst, failureOrder: SeqCst)
    println("Result of deprecated compareAndSwap method: ${result}")
    println("Value after operation: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of deprecated compareAndSwap method: true
Value after operation: 20
```

### func fetchAdd(Int16)

```cangjie
public func fetchAdd(val: Int16): Int16
```

Function: Performs an addition operation between the atomic type's value and the value specified by parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the addition.

If the arithmetic result is outside the representable range of Int16, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to be added to the atomic type.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("Initial value: ${atomicInt16.load()}")

    // Use fetchAdd to add 5 to the value and return the value before addition
    let oldValue = atomicInt16.fetchAdd(5)
    println("Previous value before addition: ${oldValue}")
    println("Current value after addition: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before addition: 10
Current value after addition: 15
```

### func fetchAdd(Int16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAdd(val: Int16, memoryOrder!: MemoryOrder): Int16
```

Function: Performs an addition operation between the atomic type's value and the value specified by parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the addition.

If the arithmetic result is outside the representable range of Int16, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAdd(Int16)](#func-fetchaddint16) instead.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to be added to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("Initial value: ${atomicInt16.load()}")

    // Use the deprecated fetchAdd method with the MemoryOrder parameter
    let oldValue = atomicInt16.fetchAdd(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAdd: ${oldValue}")
    println("Current value after addition: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated fetchAdd: 10
Current value after addition: 15
```

### func fetchAnd(Int16)

```cangjie
public func fetchAnd(val: Int16): Int16
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and the value specified by parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the AND operation.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to perform the bitwise AND operation with the atomic type.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 15
    let atomicInt16 = AtomicInt16(15)
    println("Initial value: ${atomicInt16.load()}")

    // Use fetchAnd to bitwise AND the value with 7 and return the value before the operation
    let oldValue = atomicInt16.fetchAnd(7)
    println("Previous value before bitwise AND: ${oldValue}")
    println("Current value after bitwise AND: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise AND: 15
Current value after bitwise AND: 7
```

### func fetchAnd(Int16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAnd(val: Int16, memoryOrder!: MemoryOrder): Int16
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and the value specified by parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the AND operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAnd(Int16)](#func-fetchandint16) instead.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to perform the bitwise AND operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 15
    let atomicInt16 = AtomicInt16(15)
    println("Initial value: ${atomicInt16.load()}")

    // Use the deprecated fetchAnd method with the MemoryOrder parameter
    let oldValue = atomicInt16.fetchAnd(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAnd: ${oldValue}")
    println("Current value after bitwise AND: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchAnd: 15
Current value after bitwise AND: 7
```

### func fetchOr(Int16)

```cangjie
public func fetchOr(val: Int16): Int16
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the OR operation.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to perform OR operation with the atomic type.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before performing the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 15
    let atomicInt16 = AtomicInt16(15)
    println("Initial value: ${atomicInt16.load()}")

    // Use fetchOr to bitwise OR the value with 7 and return the value before the operation
    let oldValue = atomicInt16.fetchOr(7)
    println("Previous value before bitwise OR: ${oldValue}")
    println("Current value after bitwise OR: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise OR: 15
Current value after bitwise OR: 15
```

### func fetchOr(Int16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchOr(val: Int16, memoryOrder!: MemoryOrder): Int16
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the OR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchOr(Int16)](#func-fetchorint16) instead.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to perform OR operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before performing the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 15
    let atomicInt16 = AtomicInt16(15)
    println("Initial value: ${atomicInt16.load()}")

    // Use the deprecated fetchOr method with the MemoryOrder parameter
    let oldValue = atomicInt16.fetchOr(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchOr: ${oldValue}")
    println("Current value after bitwise OR: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchOr: 15
Current value after bitwise OR: 15
```

### func fetchSub(Int16)

```cangjie
public func fetchSub(val: Int16): Int16
```

Function: Performs a subtraction operation using the default memory ordering, where the atomic type's value is the minuend and parameter `val` is the subtrahend. Writes the result to the current atomic type instance and returns the value before the subtraction.

If the arithmetic result is outside the representable range of Int16, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to subtract from the atomic type.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before performing the subtraction.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 20
    let atomicInt16 = AtomicInt16(20)
    println("Initial value: ${atomicInt16.load()}")

    // Use fetchSub to subtract 5 from the value and return the value before subtraction
    let oldValue = atomicInt16.fetchSub(5)
    println("Previous value before subtraction: ${oldValue}")
    println("Current value after subtraction: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before subtraction: 20
Current value after subtraction: 15
```

### func fetchSub(Int16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchSub(val: Int16, memoryOrder!: MemoryOrder): Int16
```

Function: Performs a subtraction operation using the memory ordering specified by `memoryOrder`, where the atomic type's value is the minuend and parameter `val` is the subtrahend. Writes the result to the current atomic type instance and returns the value before the subtraction.

If the arithmetic result is outside the representable range of Int16, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchSub(Int16)](#func-fetchsubint16) instead.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to subtract from the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before performing the subtraction.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 20
    let atomicInt16 = AtomicInt16(20)
    println("Initial value: ${atomicInt16.load()}")

    // Use the deprecated fetchSub method with the MemoryOrder parameter
    let oldValue = atomicInt16.fetchSub(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchSub: ${oldValue}")
    println("Current value after subtraction: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before deprecated fetchSub: 20
Current value after subtraction: 15
```

### func fetchXor(Int16)

```cangjie
public func fetchXor(val: Int16): Int16
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the XOR operation.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to perform XOR operation with the atomic type.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before performing the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 15
    let atomicInt16 = AtomicInt16(15)
    println("Initial value: ${atomicInt16.load()}")

    // Use fetchXor to bitwise XOR the value with 7 and return the value before the operation
    let oldValue = atomicInt16.fetchXor(7)
    println("Previous value before bitwise XOR: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise XOR: 15
Current value after bitwise XOR: 8
```

### func fetchXor(Int16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchXor(val: Int16, memoryOrder!: MemoryOrder): Int16
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the XOR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchXor(Int16)](#func-fetchxorint16) instead.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to perform XOR operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before performing the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 15
    let atomicInt16 = AtomicInt16(15)
    println("Initial value: ${atomicInt16.load()}")

    // Use the deprecated fetchXor method with the MemoryOrder parameter
    let oldValue = atomicInt16.fetchXor(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchXor: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchXor: 15
Current value after bitwise XOR: 8
```

### func load()

```cangjie
public func load(): Int16
```

Function: Read operation using the default memory ordering to retrieve the atomic type's value.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("AtomicInt16 instance value: ${atomicInt16.load()}")

    // Modify the value
    atomicInt16.store(20)
    println("Value after modification: ${atomicInt16.load()}")
}
```

Execution Result:

```text
AtomicInt16 instance value: 10
Value after modification: 20
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): Int16
```

Function: Read operation using the memory ordering specified by `memoryOrder` to retrieve the atomic type's value.

> **Note:**
>
> This method will be deprecated in future versions. Use [load()](#func-load-1) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("AtomicInt16 instance value: ${atomicInt16.load()}")

    // Use the deprecated load method with the MemoryOrder parameter
    let value = atomicInt16.load(memoryOrder: SeqCst)
    println("Value read by deprecated load: ${value}")
}
```

Execution Result:

```text
AtomicInt16 instance value: 10
Value read by deprecated load: 10
```

### func store(Int16)

```cangjie
public func store(val: Int16): Unit
```

Function: Write operation. Writes the value specified by parameter `val` to the atomic type using the default memory ordering.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to be written to the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("Initial value: ${atomicInt16.load()}")

    // Use store to set the value to 20
    atomicInt16.store(20)
    println("Value after store: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after store: 20
```

### func store(Int16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: Int16, memoryOrder!: MemoryOrder): Unit
```

Function: Write operation. Writes the value specified by parameter `val` to the atomic type using the memory ordering specified by parameter `memoryOrder`.

> **Note:**
>
> This method will be deprecated in future versions. Use [store(Int16)](#func-storeint16) instead.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to be written to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("Initial value: ${atomicInt16.load()}")

    // Use the deprecated store method with the MemoryOrder parameter
    atomicInt16.store(20, memoryOrder: SeqCst)
    println("Value after deprecated store: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after deprecated store: 20
```

### func swap(Int16)

```cangjie
public func swap(val: Int16): Int16
```

Function: Swap operation. Writes the value specified by parameter `val` to the atomic type using the default memory ordering, and returns the value before the write.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to be written to the atomic type.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before the write.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("Initial value: ${atomicInt16.load()}")

    // Use swap to replace the value with 20 and return the previous value
    let oldValue = atomicInt16.swap(20)
    println("Previous value before swap: ${oldValue}")
    println("Current value after swap: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before swap: 10
Current value after swap: 20
```

### func swap(Int16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: Int16, memoryOrder!: MemoryOrder): Int16
```

Function: Swap operation. Writes the value specified by parameter `val` to the atomic type using the memory ordering specified by parameter `memoryOrder`, and returns the value before the write.

> **Note:**
>
> This method will be deprecated in future versions. Use [swap(Int16)](#func-swapint16) instead.

Parameters:

- val: [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value to be written to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [Int16](../../core/core_package_api/core_package_intrinsics.md#int16) - The value before the write.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt16 instance with initial value 10
    let atomicInt16 = AtomicInt16(10)
    println("Initial value: ${atomicInt16.load()}")

    // Use the deprecated swap method with the MemoryOrder parameter
    let oldValue = atomicInt16.swap(20, memoryOrder: SeqCst)
    println("Previous value before deprecated swap: ${oldValue}")
    println("Current value after swap: ${atomicInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated swap: 10
Current value after swap: 20
```

## class AtomicInt32

```cangjie
public class AtomicInt32 {
    public init(val: Int32)
}
```

Function: Provides atomic operations for the [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) data type.

### init(Int32)

```cangjie
public init(val: Int32)
```

Function: Constructs an instance of [AtomicInt32](sync_package_classes.md#class-atomicint32) that encapsulates an [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) data type, with its internal data initialized to the value of parameter `val`.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The initial value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("Created an AtomicInt32 instance with initial value: ${atomicInt32.load()}")

    // Set the value to 20
    atomicInt32.store(20)
    println("Value after modification: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Created an AtomicInt32 instance with initial value: 10
Value after modification: 20
```

### func compareAndSwap(Int32, Int32)

```cangjie
public func compareAndSwap(old: Int32, new: Int32): Bool
```

Function: CAS (Compare-And-Swap) operation using the default memory ordering.

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

Parameters:

- old: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to compare with the current atomic type.
- new: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to write to the atomic type if the comparison succeeds.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap was successful, otherwise `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("Initial value: ${atomicInt32.load()}")

    // Attempt CAS: expect current value 10, set new value 20
    let result1 = atomicInt32.compareAndSwap(10, 20)
    println("Result of first CAS operation: ${result1}")
    println("Value after operation: ${atomicInt32.load()}")

    // Attempt CAS again: expect current value 10, but the actual value is already 20, so it will fail
    let result2 = atomicInt32.compareAndSwap(10, 30)
    println("Result of second CAS operation: ${result2}")
    println("Value after operation: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of first CAS operation: true
Value after operation: 20
Result of second CAS operation: false
Value after operation: 20
```

### func compareAndSwap(Int32, Int32, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: Int32, new: Int32, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: CAS (Compare-And-Swap) operation. Uses the memory ordering specified by `successOrder` on success and `failureOrder` on failure.

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

> **Note:**
>
> This method will be deprecated in future versions. Use [compareAndSwap(Int32, Int32)](#func-compareandswapint32-int32) instead.

Parameters:

- old: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to compare with the current atomic type.
- new: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to write to the atomic type if the comparison succeeds.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read-modify-write" operation upon successful CAS.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read" operation upon failed CAS.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap was successful, otherwise `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("Initial value: ${atomicInt32.load()}")

    // Use the deprecated compareAndSwap method with the MemoryOrder parameter
    let result = atomicInt32.compareAndSwap(10, 20, successOrder: SeqCst, failureOrder: SeqCst)
    println("Result of deprecated compareAndSwap method: ${result}")
    println("Value after operation: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of deprecated compareAndSwap method: true
Value after operation: 20
```

### func fetchAdd(Int32)

```cangjie
public func fetchAdd(val: Int32): Int32
```

Function: Performs an addition operation between the atomic type's value and parameter `val` using the default memory ordering, writes the result to the current atomic type instance, and returns the value before the addition.

If the arithmetic result is outside the representable range of Int32, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to be added to the atomic type.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the addition.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("Initial value: ${atomicInt32.load()}")

    // Use fetchAdd to add 5 to the value and return the value before addition
    let oldValue = atomicInt32.fetchAdd(5)
    println("Previous value before addition: ${oldValue}")
    println("Current value after addition: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before addition: 10
Current value after addition: 15
```

### func fetchAdd(Int32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAdd(val: Int32, memoryOrder!: MemoryOrder): Int32
```

Function: Performs an addition operation between the atomic type's value and the parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the addition operation.

If the arithmetic result is outside the representable range of Int32, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAdd(Int32)](#func-fetchaddint32) instead.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to be added to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("Initial value: ${atomicInt32.load()}")

    // Use the deprecated fetchAdd method with the MemoryOrder parameter
    let oldValue = atomicInt32.fetchAdd(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAdd: ${oldValue}")
    println("Current value after addition: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated fetchAdd: 10
Current value after addition: 15
```

### func fetchAnd(Int32)

```cangjie
public func fetchAnd(val: Int32): Int32
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and parameter `val` using default memory ordering. Writes the result to the current atomic type instance and returns the value before the AND operation.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to perform bitwise AND with the atomic type.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 15
    let atomicInt32 = AtomicInt32(15)
    println("Initial value: ${atomicInt32.load()}")

    // Use fetchAnd to bitwise AND the value with 7 and return the value before the operation
    let oldValue = atomicInt32.fetchAnd(7)
    println("Previous value before bitwise AND: ${oldValue}")
    println("Current value after bitwise AND: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise AND: 15
Current value after bitwise AND: 7
```

### func fetchAnd(Int32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAnd(val: Int32, memoryOrder!: MemoryOrder): Int32
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the AND operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAnd(Int32)](#func-fetchandint32) instead.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to perform bitwise AND with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 15
    let atomicInt32 = AtomicInt32(15)
    println("Initial value: ${atomicInt32.load()}")

    // Use the deprecated fetchAnd method with the MemoryOrder parameter
    let oldValue = atomicInt32.fetchAnd(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAnd: ${oldValue}")
    println("Current value after bitwise AND: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchAnd: 15
Current value after bitwise AND: 7
```

### func fetchOr(Int32)

```cangjie
public func fetchOr(val: Int32): Int32
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and parameter `val` using default memory ordering. Writes the result to the current atomic type instance and returns the value before the OR operation.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to perform bitwise OR with the atomic type.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 15
    let atomicInt32 = AtomicInt32(15)
    println("Initial value: ${atomicInt32.load()}")

    // Use fetchOr to bitwise OR the value with 7 and return the value before the operation
    let oldValue = atomicInt32.fetchOr(7)
    println("Previous value before bitwise OR: ${oldValue}")
    println("Current value after bitwise OR: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise OR: 15
Current value after bitwise OR: 15
```

### func fetchOr(Int32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchOr(val: Int32, memoryOrder!: MemoryOrder): Int32
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the OR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchOr(Int32)](#func-fetchorint32) instead.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to perform bitwise OR with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 15
    let atomicInt32 = AtomicInt32(15)
    println("Initial value: ${atomicInt32.load()}")

    // Use the deprecated fetchOr method with the MemoryOrder parameter
    let oldValue = atomicInt32.fetchOr(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchOr: ${oldValue}")
    println("Current value after bitwise OR: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchOr: 15
Current value after bitwise OR: 15
```

### func fetchSub(Int32)

```cangjie
public func fetchSub(val: Int32): Int32
```

Function: Performs a subtraction operation using the atomic type's value as the minuend and parameter `val` as the subtrahend, with default memory ordering. Writes the result to the current atomic type instance and returns the value before the subtraction operation.

If the arithmetic result is outside the representable range of Int32, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to be subtracted from the atomic type.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the subtraction operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 20
    let atomicInt32 = AtomicInt32(20)
    println("Initial value: ${atomicInt32.load()}")

    // Use fetchSub to subtract 5 from the value and return the value before subtraction
    let oldValue = atomicInt32.fetchSub(5)
    println("Previous value before subtraction: ${oldValue}")
    println("Current value after subtraction: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before subtraction: 20
Current value after subtraction: 15
```

### func fetchSub(Int32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchSub(val: Int32, memoryOrder!: MemoryOrder): Int32
```

Function: Performs a subtraction operation using the atomic type's value as the minuend and parameter `val` as the subtrahend, with the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the subtraction operation.

If the arithmetic result is outside the representable range of Int32, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchSub(Int32)](#func-fetchsubint32) instead.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to be subtracted from the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the subtraction operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 20
    let atomicInt32 = AtomicInt32(20)
    println("Initial value: ${atomicInt32.load()}")

    // Use the deprecated fetchSub method with the MemoryOrder parameter
    let oldValue = atomicInt32.fetchSub(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchSub: ${oldValue}")
    println("Current value after subtraction: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before deprecated fetchSub: 20
Current value after subtraction: 15
```

### func fetchXor(Int32)

```cangjie
public func fetchXor(val: Int32): Int32
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and parameter `val` using default memory ordering. Writes the result to the current atomic type instance and returns the value before the XOR operation.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to perform bitwise XOR with the atomic type.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 15
    let atomicInt32 = AtomicInt32(15)
    println("Initial value: ${atomicInt32.load()}")

    // Use fetchXor to bitwise XOR the value with 7 and return the value before the operation
    let oldValue = atomicInt32.fetchXor(7)
    println("Previous value before bitwise XOR: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise XOR: 15
Current value after bitwise XOR: 8
```

### func fetchXor(Int32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchXor(val: Int32, memoryOrder!: MemoryOrder): Int32
```

Function: Performs a bitwise XOR operation between the value of the current atomic type instance and the parameter `val`, using the memory ordering specified by `memoryOrder`. The result is written back to the current atomic type instance, and the value before the XOR operation is returned.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchXor(Int32)](#func-fetchxorint32) instead.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to perform the XOR operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the XOR operation was performed.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 15
    let atomicInt32 = AtomicInt32(15)
    println("Initial value: ${atomicInt32.load()}")

    // Use the deprecated fetchXor method with the MemoryOrder parameter
    let oldValue = atomicInt32.fetchXor(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchXor: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchXor: 15
Current value after bitwise XOR: 8
```

### func load()

```cangjie
public func load(): Int32
```

Function: A read operation that retrieves the value of the atomic type using the default memory ordering.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("AtomicInt32 instance value: ${atomicInt32.load()}")

    // Modify the value
    atomicInt32.store(20)
    println("Value after modification: ${atomicInt32.load()}")
}
```

Execution Result:

```text
AtomicInt32 instance value: 10
Value after modification: 20
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): Int32
```

Function: A read operation that retrieves the value of the atomic type using the memory ordering specified by `memoryOrder`.

> **Note:**
>
> This method will be deprecated in future versions. Use [load()](#func-load-2) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("AtomicInt32 instance value: ${atomicInt32.load()}")

    // Use the deprecated load method with the MemoryOrder parameter
    let value = atomicInt32.load(memoryOrder: SeqCst)
    println("Value read by deprecated load: ${value}")
}
```

Execution Result:

```text
AtomicInt32 instance value: 10
Value read by deprecated load: 10
```

### func store(Int32)

```cangjie
public func store(val: Int32): Unit
```

Function: A write operation that stores the value specified by `val` into the atomic type using the default memory ordering.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to be stored in the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("Initial value: ${atomicInt32.load()}")

    // Use store to set the value to 20
    atomicInt32.store(20)
    println("Value after store: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after store: 20
```

### func store(Int32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: Int32, memoryOrder!: MemoryOrder): Unit
```

Function: A write operation that stores the value specified by `val` into the atomic type using the memory ordering specified by `memoryOrder`.

> **Note:**
>
> This method will be deprecated in future versions. Use [store(Int32)](#func-storeint32) instead.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to be stored in the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("Initial value: ${atomicInt32.load()}")

    // Use the deprecated store method with the MemoryOrder parameter
    atomicInt32.store(20, memoryOrder: SeqCst)
    println("Value after deprecated store: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after deprecated store: 20
```

### func swap(Int32)

```cangjie
public func swap(val: Int32): Int32
```

Function: A swap operation that stores the value specified by `val` into the atomic type using the default memory ordering and returns the previous value.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to be stored in the atomic type.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the swap operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("Initial value: ${atomicInt32.load()}")

    // Use swap to replace the value with 20 and return the previous value
    let oldValue = atomicInt32.swap(20)
    println("Previous value before swap: ${oldValue}")
    println("Current value after swap: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before swap: 10
Current value after swap: 20
```

### func swap(Int32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: Int32, memoryOrder!: MemoryOrder): Int32
```

Function: A swap operation that stores the value specified by `val` into the atomic type using the memory ordering specified by `memoryOrder` and returns the previous value.

> **Note:**
>
> This method will be deprecated in future versions. Use [swap(Int32)](#func-swapint32) instead.

Parameters:

- val: [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value to be stored in the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int32](../../core/core_package_api/core_package_intrinsics.md#int32) - The value before the swap operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt32 instance with initial value 10
    let atomicInt32 = AtomicInt32(10)
    println("Initial value: ${atomicInt32.load()}")

    // Use the deprecated swap method with the MemoryOrder parameter
    let oldValue = atomicInt32.swap(20, memoryOrder: SeqCst)
    println("Previous value before deprecated swap: ${oldValue}")
    println("Current value after swap: ${atomicInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated swap: 10
Current value after swap: 20
```

## class AtomicInt64

```cangjie
public class AtomicInt64 {
    public init(val: Int64)
}
```

Function: Provides atomic operations for the [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) data type.

### init(Int64)

```cangjie
public init(val: Int64)
```

Function: Constructs an instance of the atomic type [AtomicInt64](sync_package_classes.md#class-atomicint64) encapsulating an [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) data type, with its initial internal value set to the value of the parameter `val`.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The initial value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("Created an AtomicInt64 instance with initial value: ${atomicInt64.load()}")

    // Set the value to 20
    atomicInt64.store(20)
    println("Value after modification: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Created an AtomicInt64 instance with initial value: 10
Value after modification: 20
```

### func compareAndSwap(Int64, Int64)

```cangjie
public func compareAndSwap(old: Int64, new: Int64): Bool
```

Function: A CAS (Compare-And-Swap) operation using the default memory ordering.

Compares the current value of the atomic type with the value specified by `old`. If they are equal, the value specified by `new` is written, and `true` is returned; otherwise, no value is written, and `false` is returned.

Parameters:

- old: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to compare with the current atomic type.
- new: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to write to the atomic type if the comparison is successful.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the compare-and-swap operation succeeds, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("Initial value: ${atomicInt64.load()}")

    // Attempt CAS: expect current value 10, set new value 20
    let result1 = atomicInt64.compareAndSwap(10, 20)
    println("Result of first CAS operation: ${result1}")
    println("Value after operation: ${atomicInt64.load()}")

    // Attempt CAS again: expect current value 10, but the actual value is already 20, so it will fail
    let result2 = atomicInt64.compareAndSwap(10, 30)
    println("Result of second CAS operation: ${result2}")
    println("Value after operation: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of first CAS operation: true
Value after operation: 20
Result of second CAS operation: false
Value after operation: 20
```

### func compareAndSwap(Int64, Int64, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: Int64, new: Int64, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: Performs a CAS (Compare-And-Swap) operation. On success, uses the memory ordering specified by `successOrder`; on failure, uses the memory ordering specified by `failureOrder`.

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

> **Note:**
>
> This method will be deprecated in future versions. Use [compareAndSwap(Int64, Int64)](#func-compareandswapint64-int64) instead.

Parameters:

- old: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to compare with the current atomic type.
- new: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to write to the atomic type if the comparison succeeds.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read-modify-write" operation upon successful CAS.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read" operation upon failed CAS.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the compare-and-swap operation succeeds, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("Initial value: ${atomicInt64.load()}")

    // Use the deprecated compareAndSwap method with the MemoryOrder parameter
    let result = atomicInt64.compareAndSwap(10, 20, successOrder: SeqCst, failureOrder: SeqCst)
    println("Result of deprecated compareAndSwap method: ${result}")
    println("Value after operation: ${atomicInt64.load()}")

    // Failure case
    let failedResult = atomicInt64.compareAndSwap(10, 30, successOrder: SeqCst, failureOrder: SeqCst)
    println("Result of deprecated compareAndSwap failure case: ${failedResult}")
    println("Value after operation: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of deprecated compareAndSwap method: true
Value after operation: 20
Result of deprecated compareAndSwap failure case: false
Value after operation: 20
```

### func fetchAdd(Int64)

```cangjie
public func fetchAdd(val: Int64): Int64
```

Function: Performs an addition operation between the atomic type's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the addition.

If the arithmetic result is outside the representable range of Int64, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to add to the atomic type.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("Initial value: ${atomicInt64.load()}")

    // Use fetchAdd to add 5 to the value and return the value before addition
    let oldValue = atomicInt64.fetchAdd(5)
    println("Previous value before addition: ${oldValue}")
    println("Current value after addition: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before addition: 10
Current value after addition: 15
```

### func fetchAdd(Int64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAdd(val: Int64, memoryOrder!: MemoryOrder): Int64
```

Function: Performs an addition operation between the atomic type's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the addition.

If the arithmetic result is outside the representable range of Int64, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAdd(Int64)](#func-fetchaddint64) instead.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to add to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("Initial value: ${atomicInt64.load()}")

    // Use the deprecated fetchAdd method with the MemoryOrder parameter
    let oldValue = atomicInt64.fetchAdd(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAdd: ${oldValue}")
    println("Current value after addition: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated fetchAdd: 10
Current value after addition: 15
```

### func fetchAnd(Int64)

```cangjie
public func fetchAnd(val: Int64): Int64
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the AND operation.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to perform the AND operation with the atomic type.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 15
    let atomicInt64 = AtomicInt64(15)
    println("Initial value: ${atomicInt64.load()}")

    // Use fetchAnd to bitwise AND the value with 7 and return the value before the operation
    let oldValue = atomicInt64.fetchAnd(7)
    println("Previous value before bitwise AND: ${oldValue}")
    println("Current value after bitwise AND: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise AND: 15
Current value after bitwise AND: 7
```

### func fetchAnd(Int64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAnd(val: Int64, memoryOrder!: MemoryOrder): Int64
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the AND operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAnd(Int64)](#func-fetchandint64) instead.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to perform the AND operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 15
    let atomicInt64 = AtomicInt64(15)
    println("Initial value: ${atomicInt64.load()}")

    // Use the deprecated fetchAnd method with the MemoryOrder parameter
    let oldValue = atomicInt64.fetchAnd(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAnd: ${oldValue}")
    println("Current value after bitwise AND: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchAnd: 15
Current value after bitwise AND: 7
```

### func fetchOr(Int64)

```cangjie
public func fetchOr(val: Int64): Int64
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the OR operation.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to perform the OR operation with the atomic type.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 15
    let atomicInt64 = AtomicInt64(15)
    println("Initial value: ${atomicInt64.load()}")

    // Use fetchOr to bitwise OR the value with 7 and return the value before the operation
    let oldValue = atomicInt64.fetchOr(7)
    println("Previous value before bitwise OR: ${oldValue}")
    println("Current value after bitwise OR: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise OR: 15
Current value after bitwise OR: 15
```

### func fetchOr(Int64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchOr(val: Int64, memoryOrder!: MemoryOrder): Int64
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the OR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchOr(Int64)](#func-fetchorint64) instead.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to perform the OR operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 15
    let atomicInt64 = AtomicInt64(15)
    println("Initial value: ${atomicInt64.load()}")

    // Use the deprecated fetchOr method with the MemoryOrder parameter
    let oldValue = atomicInt64.fetchOr(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchOr: ${oldValue}")
    println("Current value after bitwise OR: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchOr: 15
Current value after bitwise OR: 15
```

### func fetchSub(Int64)

```cangjie
public func fetchSub(val: Int64): Int64
```

Function: Performs a subtraction operation using the atomic type's value as the minuend and parameter `val` as the subtrahend, with the default memory ordering. Writes the result to the current atomic type instance and returns the value before the subtraction.

If the arithmetic result is outside the representable range of Int64, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to be subtracted from the atomic type.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the subtraction operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 20
    let atomicInt64 = AtomicInt64(20)
    println("Initial value: ${atomicInt64.load()}")

    // Use fetchSub to subtract 5 from the value and return the value before subtraction
    let oldValue = atomicInt64.fetchSub(5)
    println("Previous value before subtraction: ${oldValue}")
    println("Current value after subtraction: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before subtraction: 20
Current value after subtraction: 15
```

### func fetchSub(Int64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchSub(val: Int64, memoryOrder!: MemoryOrder): Int64
```

Function: Performs a subtraction operation using the memory order specified by the `memoryOrder` parameter, with the atomic type's value as the minuend and the parameter `val` as the subtrahend. Writes the result to the current atomic type instance and returns the value before the subtraction operation.

If the arithmetic result is outside the representable range of Int64, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchSub(Int64)](#func-fetchsubint64) instead.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to be subtracted from the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the subtraction operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 20
    let atomicInt64 = AtomicInt64(20)
    println("Initial value: ${atomicInt64.load()}")

    // Use the deprecated fetchSub method with the MemoryOrder parameter
    let oldValue = atomicInt64.fetchSub(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchSub: ${oldValue}")
    println("Current value after subtraction: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before deprecated fetchSub: 20
Current value after subtraction: 15
```

### func fetchXor(Int64)

```cangjie
public func fetchXor(val: Int64): Int64
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and the parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the XOR operation.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to perform the XOR operation with the atomic type.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 15
    let atomicInt64 = AtomicInt64(15)
    println("Initial value: ${atomicInt64.load()}")

    // Use fetchXor to bitwise XOR the value with 7 and return the value before the operation
    let oldValue = atomicInt64.fetchXor(7)
    println("Previous value before bitwise XOR: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise XOR: 15
Current value after bitwise XOR: 8
```

### func fetchXor(Int64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchXor(val: Int64, memoryOrder!: MemoryOrder): Int64
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and the parameter `val` using the memory order specified by the `memoryOrder` parameter. Writes the result to the current atomic type instance and returns the value before the XOR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchXor(Int64)](#func-fetchxorint64) instead.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to perform the XOR operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 15
    let atomicInt64 = AtomicInt64(15)
    println("Initial value: ${atomicInt64.load()}")

    // Use the deprecated fetchXor method with the MemoryOrder parameter
    let oldValue = atomicInt64.fetchXor(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchXor: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchXor: 15
Current value after bitwise XOR: 8
```

### func load()

```cangjie
public func load(): Int64
```

Function: Performs a read operation using the default memory ordering to read the value of the atomic type.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("AtomicInt64 instance value: ${atomicInt64.load()}")

    // Modify the value
    atomicInt64.store(20)
    println("Value after modification: ${atomicInt64.load()}")
}
```

Execution Result:

```text
AtomicInt64 instance value: 10
Value after modification: 20
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): Int64
```

Function: Performs a read operation using the memory order specified by the `memoryOrder` parameter to read the value of the atomic type.

> **Note:**
>
> This method will be deprecated in future versions. Use [load()](#func-load-3) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("AtomicInt64 instance value: ${atomicInt64.load()}")

    // Use the deprecated load method with the MemoryOrder parameter
    let value = atomicInt64.load(memoryOrder: SeqCst)
    println("Value read by deprecated load: ${value}")
}
```

Execution Result:

```text
AtomicInt64 instance value: 10
Value read by deprecated load: 10
```

### func store(Int64)

```cangjie
public func store(val: Int64): Unit
```

Function: Performs a write operation using the default memory ordering to write the value specified by the parameter `val` to the atomic type.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to be written to the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("Initial value: ${atomicInt64.load()}")

    // Use store to set the value to 20
    atomicInt64.store(20)
    println("Value after store: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after store: 20
```

### func store(Int64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: Int64, memoryOrder!: MemoryOrder): Unit
```

Function: Performs a write operation using the memory order specified by the `memoryOrder` parameter to write the value specified by the parameter `val` to the atomic type.

> **Note:**
>
> This method will be deprecated in future versions. Use [store(Int64)](#func-storeint64) instead.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to be written to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("Initial value: ${atomicInt64.load()}")

    // Use the deprecated store method with the MemoryOrder parameter
    atomicInt64.store(20, memoryOrder: SeqCst)
    println("Value after deprecated store: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after deprecated store: 20
```

### func swap(Int64)

```cangjie
public func swap(val: Int64): Int64
```

Function: Performs an exchange operation using the default memory ordering to write the value specified by the parameter `val` to the atomic type and returns the value before the write operation.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to be written to the atomic type.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the write operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("Initial value: ${atomicInt64.load()}")

    // Use swap to replace the value with 20 and return the previous value
    let oldValue = atomicInt64.swap(20)
    println("Previous value before swap: ${oldValue}")
    println("Current value after swap: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before swap: 10
Current value after swap: 20
```

### func swap(Int64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: Int64, memoryOrder!: MemoryOrder): Int64
```

Function: Performs an exchange operation using the memory order specified by the `memoryOrder` parameter to write the value specified by the parameter `val` to the atomic type and returns the value before the write operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [swap(Int64)](#func-swapint64) instead.

Parameters:

- val: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to be written to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value before the write operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt64 instance with initial value 10
    let atomicInt64 = AtomicInt64(10)
    println("Initial value: ${atomicInt64.load()}")

    // Use the deprecated swap method with the MemoryOrder parameter
    let oldValue = atomicInt64.swap(20, memoryOrder: SeqCst)
    println("Previous value before deprecated swap: ${oldValue}")
    println("Current value after swap: ${atomicInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated swap: 10
Current value after swap: 20
```

## class AtomicInt8

```cangjie
public class AtomicInt8 {
    public init(val: Int8)
}
```

Function: Provides atomic operation functions for the [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) data type.

### init(Int8)

```cangjie
public init(val: Int8)
```

Function: Constructs an instance of the atomic type [AtomicInt8](sync_package_classes.md#class-atomicint8) encapsulating an [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) data type, with its internal data initialized to the value of the parameter `val`.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The initial value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("Created an AtomicInt8 instance with initial value: ${atomicInt8.load()}")

    // Set the value to 20
    atomicInt8.store(20)
    println("Value after modification: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Created an AtomicInt8 instance with initial value: 10
Value after modification: 20
```

### func compareAndSwap(Int8, Int8)

```cangjie
public func compareAndSwap(old: Int8, new: Int8): Bool
```

Function: Performs a CAS (Compare-And-Swap) operation using the default memory ordering.

Compares the current value of the atomic type with the value specified by the parameter `old`. If they are equal, writes the value specified by `new` and returns `true`; otherwise, does not write the value and returns `false`.

Parameters:

- old: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to compare with the current atomic type.
- new: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to write to the atomic type if the comparison succeeds.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap succeeds, otherwise `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("Initial value: ${atomicInt8.load()}")

    // Attempt CAS: expect current value 10, set new value 20
    let result1 = atomicInt8.compareAndSwap(10, 20)
    println("Result of first CAS operation: ${result1}")
    println("Value after operation: ${atomicInt8.load()}")

    // Attempt CAS again: expect current value 10, but the actual value is already 20, so it will fail
    let result2 = atomicInt8.compareAndSwap(10, 30)
    println("Result of second CAS operation: ${result2}")
    println("Value after operation: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of first CAS operation: true
Value after operation: 20
Result of second CAS operation: false
Value after operation: 20
```

### func compareAndSwap(Int8, Int8, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: Int8, new: Int8, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: Performs a CAS operation using the memory ordering specified by `successOrder` on success and `failureOrder` on failure.

Compares the current value of the atomic type with the value specified by `old`. If they are equal, writes the value specified by `new` and returns `true`; otherwise, does not write the value and returns `false`.

> **Note:**
>
> This method will be deprecated in future versions. Use [compareAndSwap(Int8, Int8)](#func-compareandswapint8-int8) instead.

Parameters:

- old: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to compare with the current atomic type.
- new: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to write to the atomic type if the comparison succeeds.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the "read-modify-write" operation upon successful CAS.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the "read" operation upon failed CAS.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap succeeds, otherwise `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("Initial value: ${atomicInt8.load()}")

    // Use the deprecated compareAndSwap method with the MemoryOrder parameter
    let result = atomicInt8.compareAndSwap(10, 20, successOrder: SeqCst, failureOrder: SeqCst)
    println("Result of deprecated compareAndSwap method: ${result}")
    println("Value after operation: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of deprecated compareAndSwap method: true
Value after operation: 20
```

### func fetchAdd(Int8)

```cangjie
public func fetchAdd(val: Int8): Int8
```

Function: Performs an addition operation between the atomic type's value and the parameter `val` using the default memory ordering, writes the result to the current atomic instance, and returns the value before the addition.

If the arithmetic result is outside the representable range of Int8, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to be added to the atomic type.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("Initial value: ${atomicInt8.load()}")

    // Use fetchAdd to add 5 to the value and return the value before addition
    let oldValue = atomicInt8.fetchAdd(5)
    println("Previous value before addition: ${oldValue}")
    println("Current value after addition: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before addition: 10
Current value after addition: 15
```

### func fetchAdd(Int8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAdd(val: Int8, memoryOrder!: MemoryOrder): Int8
```

Function: Performs an addition operation between the atomic type's value and the parameter `val` using the memory ordering specified by `memoryOrder`, writes the result to the current atomic instance, and returns the value before the addition.

If the arithmetic result is outside the representable range of Int8, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAdd(Int8)](#func-fetchaddint8) instead.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to add to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("Initial value: ${atomicInt8.load()}")

    // Use the deprecated fetchAdd method with the MemoryOrder parameter
    let oldValue = atomicInt8.fetchAdd(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAdd: ${oldValue}")
    println("Current value after addition: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated fetchAdd: 10
Current value after addition: 15
```

### func fetchAnd(Int8)

```cangjie
public func fetchAnd(val: Int8): Int8
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the AND operation.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to perform bitwise AND operation with the atomic type.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 15
    let atomicInt8 = AtomicInt8(15)
    println("Initial value: ${atomicInt8.load()}")

    // Use fetchAnd to bitwise AND the value with 7 and return the value before the operation
    let oldValue = atomicInt8.fetchAnd(7)
    println("Previous value before bitwise AND: ${oldValue}")
    println("Current value after bitwise AND: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise AND: 15
Current value after bitwise AND: 7
```

### func fetchAnd(Int8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAnd(val: Int8, memoryOrder!: MemoryOrder): Int8
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the AND operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAnd(Int8)](#func-fetchandint8) instead.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to perform bitwise AND operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 15
    let atomicInt8 = AtomicInt8(15)
    println("Initial value: ${atomicInt8.load()}")

    // Use the deprecated fetchAnd method with the MemoryOrder parameter
    let oldValue = atomicInt8.fetchAnd(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAnd: ${oldValue}")
    println("Current value after bitwise AND: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchAnd: 15
Current value after bitwise AND: 7
```

### func fetchOr(Int8)

```cangjie
public func fetchOr(val: Int8): Int8
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the OR operation.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to perform bitwise OR operation with the atomic type.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 15
    let atomicInt8 = AtomicInt8(15)
    println("Initial value: ${atomicInt8.load()}")

    // Use fetchOr to bitwise OR the value with 7 and return the value before the operation
    let oldValue = atomicInt8.fetchOr(7)
    println("Previous value before bitwise OR: ${oldValue}")
    println("Current value after bitwise OR: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise OR: 15
Current value after bitwise OR: 15
```

### func fetchOr(Int8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchOr(val: Int8, memoryOrder!: MemoryOrder): Int8
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the OR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchOr(Int8)](#func-fetchorint8) instead.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to perform bitwise OR operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 15
    let atomicInt8 = AtomicInt8(15)
    println("Initial value: ${atomicInt8.load()}")

    // Use the deprecated fetchOr method with the MemoryOrder parameter
    let oldValue = atomicInt8.fetchOr(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchOr: ${oldValue}")
    println("Current value after bitwise OR: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchOr: 15
Current value after bitwise OR: 15
```

### func fetchSub(Int8)

```cangjie
public func fetchSub(val: Int8): Int8
```

Function: Performs a subtraction operation using the current atomic type's value as the minuend and parameter `val` as the subtrahend, with default memory ordering. Writes the result to the current atomic type instance and returns the value before the subtraction.

If the arithmetic result is outside the representable range of Int8, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to subtract from the atomic type.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the subtraction operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 20
    let atomicInt8 = AtomicInt8(20)
    println("Initial value: ${atomicInt8.load()}")

    // Use fetchSub to subtract 5 from the value and return the value before subtraction
    let oldValue = atomicInt8.fetchSub(5)
    println("Previous value before subtraction: ${oldValue}")
    println("Current value after subtraction: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before subtraction: 20
Current value after subtraction: 15
```

### func fetchSub(Int8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchSub(val: Int8, memoryOrder!: MemoryOrder): Int8
```

Function: Performs a subtraction operation using the current atomic type's value as the minuend and parameter `val` as the subtrahend, with memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the subtraction.

If the arithmetic result is outside the representable range of Int8, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchSub(Int8)](#func-fetchsubint8) instead.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to subtract from the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the subtraction operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 20
    let atomicInt8 = AtomicInt8(20)
    println("Initial value: ${atomicInt8.load()}")

    // Use the deprecated fetchSub method with the MemoryOrder parameter
    let oldValue = atomicInt8.fetchSub(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchSub: ${oldValue}")
    println("Current value after subtraction: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before deprecated fetchSub: 20
Current value after subtraction: 15
```

### func fetchXor(Int8)

```cangjie
public func fetchXor(val: Int8): Int8
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the XOR operation.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to perform bitwise XOR operation with the atomic type.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 15
    let atomicInt8 = AtomicInt8(15)
    println("Initial value: ${atomicInt8.load()}")

    // Use fetchXor to bitwise XOR the value with 7 and return the value before the operation
    let oldValue = atomicInt8.fetchXor(7)
    println("Previous value before bitwise XOR: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise XOR: 15
Current value after bitwise XOR: 8
```

### func fetchXor(Int8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchXor(val: Int8, memoryOrder!: MemoryOrder): Int8
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the XOR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchXor(Int8)](#func-fetchxorint8) instead.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to perform bitwise XOR operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 15
    let atomicInt8 = AtomicInt8(15)
    println("Initial value: ${atomicInt8.load()}")

    // Use the deprecated fetchXor method with the MemoryOrder parameter
    let oldValue = atomicInt8.fetchXor(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchXor: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchXor: 15
Current value after bitwise XOR: 8
```

### func load()

```cangjie
public func load(): Int8
```

Function: Read operation using the default memory ordering mode to retrieve the value of the atomic type.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("AtomicInt8 instance value: ${atomicInt8.load()}")

    // Modify the value
    atomicInt8.store(20)
    println("Value after modification: ${atomicInt8.load()}")
}
```

Execution Result:

```text
AtomicInt8 instance value: 10
Value after modification: 20
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): Int8
```

Function: Read operation using the memory ordering mode specified by parameter `memoryOrder` to retrieve the value of the atomic type.

> **Note:**
>
> This method will be deprecated in future versions. Use [load()](#func-load-4) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("AtomicInt8 instance value: ${atomicInt8.load()}")

    // Use the deprecated load method with the MemoryOrder parameter
    let value = atomicInt8.load(memoryOrder: SeqCst)
    println("Value read by deprecated load: ${value}")
}
```

Execution Result:

```text
AtomicInt8 instance value: 10
Value read by deprecated load: 10
```

### func store(Int8)

```cangjie
public func store(val: Int8): Unit
```

Function: Write operation using the default memory ordering mode to store the value specified by parameter `val` into the atomic type.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to be stored in the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("Initial value: ${atomicInt8.load()}")

    // Use store to set the value to 20
    atomicInt8.store(20)
    println("Value after store: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after store: 20
```

### func store(Int8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: Int8, memoryOrder!: MemoryOrder): Unit
```

Function: Write operation using the memory ordering mode specified by parameter `memoryOrder` to store the value specified by parameter `val` into the atomic type.

> **Note:**
>
> This method will be deprecated in future versions. Use [store(Int8)](#func-storeint8) instead.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to be stored in the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("Initial value: ${atomicInt8.load()}")

    // Use the deprecated store method with the MemoryOrder parameter
    atomicInt8.store(20, memoryOrder: SeqCst)
    println("Value after deprecated store: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after deprecated store: 20
```

### func swap(Int8)

```cangjie
public func swap(val: Int8): Int8
```

Function: Swap operation using the default memory ordering mode to store the value specified by parameter `val` into the atomic type and return the value before the write.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to be stored in the atomic type.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the write.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("Initial value: ${atomicInt8.load()}")

    // Use swap to replace the value with 20 and return the previous value
    let oldValue = atomicInt8.swap(20)
    println("Previous value before swap: ${oldValue}")
    println("Current value after swap: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before swap: 10
Current value after swap: 20
```

### func swap(Int8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: Int8, memoryOrder!: MemoryOrder): Int8
```

Function: Swap operation using the memory ordering mode specified by parameter `memoryOrder` to store the value specified by parameter `val` into the atomic type and return the value before the write.

> **Note:**
>
> This method will be deprecated in future versions. Use [swap(Int8)](#func-swapint8) instead.

Parameters:

- val: [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value to be stored in the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering mode for the current operation.

Returns:

- [Int8](../../core/core_package_api/core_package_intrinsics.md#int8) - The value before the write.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicInt8 instance with initial value 10
    let atomicInt8 = AtomicInt8(10)
    println("Initial value: ${atomicInt8.load()}")

    // Use the deprecated swap method with the MemoryOrder parameter
    let oldValue = atomicInt8.swap(20, memoryOrder: SeqCst)
    println("Previous value before deprecated swap: ${oldValue}")
    println("Current value after swap: ${atomicInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated swap: 10
Current value after swap: 20
```

## class AtomicOptionReference\<T> where T <: Object

```cangjie
public class AtomicOptionReference<T> where T <: Object {
    public init()
    public init(val: Option<T>)
}
```

Function: Provides atomic operation functions for reference types.

The reference type must be a subclass of [Object](../../core/core_package_api/core_package_classes.md#class-object).

### init()

```cangjie
public init()
```

Function: Constructs an empty [AtomicOptionReference](sync_package_classes.md#class-atomicoptionreferencet-where-t--object) instance.

Example:

<!-- run -->
```cangjie
import std.sync.*

class TestClass {}

main(): Unit {
    // Create an empty AtomicOptionReference instance
    let atomicOptionRef = AtomicOptionReference<TestClass>()
}
```

### init(Option\<T>)

```cangjie
public init(val: Option<T>)
```

Function: Constructs an atomic type [AtomicOptionReference](sync_package_classes.md#class-atomicoptionreferencet-where-t--object) instance encapsulating the [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> data type, with its internal data initialized to the value of parameter `val`.

Parameters:

- val: [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The initial value of the atomic type.

Example:

<!-- run -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init() {
    }

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create a TestClass instance
    let testObj = TestClass(42)

    // Use Some to create an Option containing a TestClass instance
    let optionObj = Some(testObj)

    // Use the init(Option<T>) constructor to create an AtomicOptionReference instance wrapping Option data (the instance can also be passed directly)
    let atomicOptionRef = AtomicOptionReference<TestClass>(optionObj)
}
```

### func compareAndSwap(Option\<T>, Option\<T>)

```cangjie
public func compareAndSwap(old: Option<T>, new: Option<T>): Bool
```

Function: CAS (Compare-And-Swap) operation using default memory ordering.

Compares the current atomic type's value with the value specified by parameter `old`. If equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write and returns `false`.

Parameters:

- old: [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The value to compare with the current atomic type.
- new: [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The value to write to the atomic type if the comparison succeeds.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap succeeds, otherwise `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init() {
    }

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create two TestClass instances
    let testObj1 = TestClass(42)
    let testObj2 = TestClass(84)

    // Use Some to create an Option containing a TestClass instance
    let optionObj1 = Some(testObj1)
    let optionObj2 = Some(testObj2)

    // Create an AtomicOptionReference instance with initial value optionObj1 (the instance can also be passed directly)
    let atomicOptionRef = AtomicOptionReference<TestClass>(optionObj1)

    // Use compareAndSwap to try replacing optionObj1 with optionObj2
    let result = atomicOptionRef.compareAndSwap(optionObj1, optionObj2)

    println("CAS operation result: ${result}")
    println("Replacement value exists: ${atomicOptionRef.load().isSome()}")
}
```

Execution Result:

```text
CAS operation result: true
Replacement value exists: true
```

### func compareAndSwap(Option\<T>, Option\<T>, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: Option<T>, new: Option<T>, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: CAS operation using `successOrder` memory ordering on success and `failureOrder` on failure.

Compares the current atomic type's value with the value specified by parameter `old`. If equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write and returns `false`.

> **Note:**
>
> This will be deprecated in future versions. Use [compareAndSwap(Option\<T>, Option\<T>)](#func-compareandswapoptiont-optiont) instead.

Parameters:

- old: [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The value to compare with the current atomic type.
- new: [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The value to write to the atomic type if the comparison succeeds.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - Memory ordering for the "read-modify-write" operation on successful CAS.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - Memory ordering for the "read" operation on failed CAS.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap succeeds, otherwise `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init() {
    }

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create two TestClass instances
    let testObj1 = TestClass(42)
    let testObj2 = TestClass(84)

    // Use Some to create an Option containing a TestClass instance
    let optionObj1 = Some(testObj1)
    let optionObj2 = Some(testObj2)

    // Create an AtomicOptionReference instance with initial value optionObj1 (the instance can also be passed directly)
    let atomicOptionRef = AtomicOptionReference<TestClass>(optionObj1)

    // Use compareAndSwap to try replacing optionObj1 with optionObj2
    let result = atomicOptionRef.compareAndSwap(optionObj1, optionObj2)

    println("CAS operation result: ${result}")
    println("Value after replacement: ${atomicOptionRef.load().getOrThrow().value}")
}
```

Execution Result:

```text
CAS operation result: true
Value after replacement: 84
```

### func load()

```cangjie
public func load(): Option<T>
```

Function: Read operation using default memory ordering to retrieve the atomic type's value.

Returns:

- [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init() {
    }

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create a TestClass instance
    let testObj = TestClass(42)

    // Use Some to create an Option containing a TestClass instance
    let optionObj = Some(testObj)

    // Create an AtomicOptionReference instance with initial value optionObj (the instance can also be passed directly)
    let atomicOptionRef = AtomicOptionReference<TestClass>(optionObj)

    // Use load to read the value of the atomic reference
    let loadedValue = atomicOptionRef.load()

    // Use match to handle the Option value
    match (loadedValue) {
        case Some(obj) => println("Loaded value: ${obj.value}")
        case Option.None => println("No value loaded")
    }
}
```

Execution Result:

```text
Loaded value: 42
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): Option<T>
```

Function: Read operation using the memory ordering specified by parameter `memoryOrder` to retrieve the atomic type's value.

> **Note:**
>
> This will be deprecated in future versions. Use [load()](#func-load-5) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init() {
    }

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create a TestClass instance
    let testObj = TestClass(42)

    // Use Some to create an Option containing a TestClass instance
    let optionObj = Some(testObj)

    // Create an AtomicOptionReference instance with initial value optionObj (the instance can also be passed directly)
    let atomicOptionRef = AtomicOptionReference<TestClass>(optionObj)

    // Use the deprecated load method to read the value of the atomic reference
    let loadedValue = atomicOptionRef.load(memoryOrder: SeqCst)

    // Use match to handle the Option value
    match (loadedValue) {
        case Some(obj) => println("Loaded value: ${obj.value}")
        case Option.None => println("No value loaded")
    }
}
```

Execution Result:

```text
Loaded value: 42
```

### func store(Option\<T>)

```cangjie
public func store(val: Option<T>): Unit
```

Function: Write operation using default memory ordering to store the value specified by parameter `val` into the atomic type.

Parameters:

- val: [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The value to write to the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init() {
    }

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create two TestClass instances
    let testObj1 = TestClass(42)
    let testObj2 = TestClass(84)

    // Use Some to create an Option containing a TestClass instance
    let optionObj1 = Some(testObj1)
    let optionObj2 = Some(testObj2)

    // Create an AtomicOptionReference instance with initial value optionObj1 (the instance can also be passed directly)
    let atomicOptionRef = AtomicOptionReference<TestClass>(optionObj1)

    // Use load to read the initial value
    let initialValue = atomicOptionRef.load()
    match (initialValue) {
        case Some(obj) => println("Initial value: ${obj.value}")
        case Option.None => println("No initial value")
    }

    // Use store to set the new value
    atomicOptionRef.store(optionObj2)

    // Use load to read the new value
    let newValue = atomicOptionRef.load()
    match (newValue) {
        case Some(obj) => println("New value: ${obj.value}")
        case Option.None => println("No new value")
    }
}
```

Execution Result:

```text
Initial value: 42
New value: 84
```

### func store(Option\<T>, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: Option<T>, memoryOrder!: MemoryOrder): Unit
```

Function: Write operation using the memory ordering specified by parameter `memoryOrder` to store the value specified by parameter `val` into the atomic type.

> **Note:**
>
> This will be deprecated in future versions. Use [store(Option\<T>)](#func-storeoptiont) instead.

Parameters:

- val: [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The value to write to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init() {
    }

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create two TestClass instances
    let testObj1 = TestClass(42)
    let testObj2 = TestClass(84)

    // Use Some to create an Option containing a TestClass instance
    let optionObj1 = Some(testObj1)
    let optionObj2 = Some(testObj2)

    // Create an AtomicOptionReference instance with initial value optionObj1 (the instance can also be passed directly)
    let atomicOptionRef = AtomicOptionReference<TestClass>(optionObj1)

    // Use load to read the initial value
    let initialValue = atomicOptionRef.load()
    match (initialValue) {
        case Some(obj) => println("Initial value: ${obj.value}")
        case Option.None => println("No initial value")
    }

    // Use the deprecated store method to set the new value
    atomicOptionRef.store(optionObj2, memoryOrder: SeqCst)

    // Use load to read the new value
    let newValue = atomicOptionRef.load()
    match (newValue) {
        case Some(obj) => println("New value: ${obj.value}")
        case Option.None => println("No new value")
    }
}
```

Execution Result:

```text
Initial value: 42
New value: 84
```

### func swap(Option\<T>)

```cangjie
public func swap(val: Option<T>): Option<T>
```

Function: Swap operation using default memory ordering to store the value specified by parameter `val` into the atomic type and return the previous value.

Parameters:

- val: [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The value to write to the atomic type.

Returns:

- [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The previous value before writing.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init() {
    }

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create two TestClass instances
    let testObj1 = TestClass(42)
    let testObj2 = TestClass(84)

    // Use Some to create an Option containing a TestClass instance
    let optionObj1 = Some(testObj1)
    let optionObj2 = Some(testObj2)

    // Create an AtomicOptionReference instance with initial value optionObj1 (the instance can also be passed directly)
    let atomicOptionRef = AtomicOptionReference<TestClass>(optionObj1)

    // Use load to read the initial value
    let initialValue = atomicOptionRef.load()
    match (initialValue) {
        case Some(obj) => println("Initial value: ${obj.value}")
        case Option.None => println("No initial value")
    }

    // Use swap to swap the value
    let oldValue = atomicOptionRef.swap(optionObj2)

    match (oldValue) {
        case Some(obj) => println("Previous value before swap: ${obj.value}")
        case Option.None => println("No previous value")
    }

    // Use load to read the new value
    let newValue = atomicOptionRef.load()
    match (newValue) {
        case Some(obj) => println("New value: ${obj.value}")
        case Option.None => println("No new value")
    }
}
```

Execution Result:

```text
Initial value: 42
Previous value before swap: 42
New value: 84
```

### func swap(Option\<T>, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: Option<T>, memoryOrder!: MemoryOrder): Option<T>
```

Function: Swap operation using the memory ordering specified by parameter `memoryOrder` to store the value specified by parameter `val` into the atomic type and return the previous value.

> **Note:**
>
> This will be deprecated in future versions. Use [swap(Option\<T>)](#func-swapoptiont) instead.

Parameters:

- val: [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The value to write to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<T> - The previous value before writing.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init() {
    }

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create two TestClass instances
    let testObj1 = TestClass(42)
    let testObj2 = TestClass(84)

    // Use Some to create an Option containing a TestClass instance
    let optionObj1 = Some(testObj1)
    let optionObj2 = Some(testObj2)

    // Create an AtomicOptionReference instance with initial value optionObj1 (the instance can also be passed directly)
    let atomicOptionRef = AtomicOptionReference<TestClass>(optionObj1)

    // Use load to read the initial value
    let initialValue = atomicOptionRef.load()
    match (initialValue) {
        case Some(obj) => println("Initial value: ${obj.value}")
        case Option.None => println("No initial value")
    }

    // Use the deprecated swap method to swap the value
    let oldValue = atomicOptionRef.swap(optionObj2, memoryOrder: SeqCst)

    match (oldValue) {
        case Some(obj) => println("Previous value before swap: ${obj.value}")
        case Option.None => println("No previous value")
    }

    // Use load to read the new value
    let newValue = atomicOptionRef.load()
    match (newValue) {
        case Some(obj) => println("New value: ${obj.value}")
        case Option.None => println("No new value")
    }
}
```

Execution Result:

```text
Initial value: 42
Previous value before swap: 42
New value: 84
```

## class AtomicReference\<T> where T <: Object

```cangjie
public class AtomicReference<T> where T <: Object {
    public init(val: T)
}
```

Function: Provides atomic operation functions for reference types.

The reference type must be a subclass of [Object](../../core/core_package_api/core_package_classes.md#class-object).

### init(T)

```cangjie
public init(val: T)
```

Function: Constructs an atomic type [AtomicReference](sync_package_classes.md#class-atomicreferencet-where-t--object) instance encapsulating the `T` data type, with its internal data initialized to the value of parameter `val`.

Parameters:

- val: T - The initial value of the atomic type.

Example:

<!-- run -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create a TestClass instance
    let testObj = TestClass(42)

    // Use the init(T) constructor to create an AtomicReference wrapping a TestClass instance
    let atomicRef = AtomicReference<TestClass>(testObj)
}
```

### func compareAndSwap(T, T)

```cangjie
public func compareAndSwap(old: T, new: T): Bool
```

Function: CAS operation using default memory ordering.

Compares the current atomic type's value with the value specified by parameter `old`. If equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write and returns `false`.

Parameters:

- old: T - The value to compare with the current atomic type.
- new: T - The value to write to the atomic type if the comparison succeeds.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap succeeds, otherwise `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create two TestClass instances
    let testObj1 = TestClass(42)
    let testObj2 = TestClass(84)

    // Create an AtomicReference instance with initial value testObj1
    let atomicRef = AtomicReference<TestClass>(testObj1)

    // Use compareAndSwap to try replacing testObj1 with testObj2
    let result = atomicRef.compareAndSwap(testObj1, testObj2)

    println("CAS operation result: ${result}")
}
```

Execution Result:

```text
CAS operation result: true
```

### func compareAndSwap(T, T, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: T, new: T, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: CAS operation using `successOrder` memory ordering on success and `failureOrder` on failure.

Compares the current atomic type's value with the value specified by parameter `old`. If equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write and returns `false`.

> **Note:**
>
> This will be deprecated in future versions. Use [compareAndSwap(T, T)](#func-compareandswapt-t) instead.

Parameters:

- old: T - The value to compare with the current atomic type.
- new: T - The value to write to the atomic type if the comparison succeeds.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - Memory ordering for the "read-modify-write" operation on successful CAS.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - Memory ordering for the "read" operation on failed CAS.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap succeeds, otherwise `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create two TestClass instances
    let testObj1 = TestClass(42)
    let testObj2 = TestClass(84)

    // Create an AtomicReference instance with initial value testObj1
    let atomicRef = AtomicReference<TestClass>(testObj1)

    // Use the deprecated compareAndSwap method to try replacing testObj1 with testObj2
    let result = atomicRef.compareAndSwap(testObj1, testObj2, successOrder: SeqCst, failureOrder: SeqCst)

    println("CAS operation result: ${result}")
}
```

Execution Result:

```text
CAS operation result: true
```

### func load()

```cangjie
public func load(): T
```

Function: Read operation using default memory ordering to retrieve the atomic type's value.

Returns:

- T - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create a TestClass instance
    let testObj = TestClass(42)

    // Create an AtomicReference instance with initial value testObj
    let atomicRef = AtomicReference<TestClass>(testObj)

    // Use load to read the value of the atomic reference
    let loadedValue = atomicRef.load()

    println("Loaded value: ${loadedValue.value}")
}
```

Execution Result:

```text
Loaded value: 42
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): T
```

Function: Read operation using the memory ordering specified by parameter `memoryOrder` to retrieve the atomic type's value.

> **Note:**
>
> This will be deprecated in future versions. Use [load()](#func-load-6) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- T - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create a TestClass instance
    let testObj = TestClass(42)

    // Create an AtomicReference instance with initial value testObj
    let atomicRef = AtomicReference<TestClass>(testObj)

    // // Use the deprecated load method to read the value of the atomic reference
    let loadedValue = atomicRef.load(memoryOrder: SeqCst)

    println("Loaded value: ${loadedValue.value}")
}
```

Execution Result:

```text
Loaded value: 42
```

### func store(T)

```cangjie
public func store(val: T): Unit
```

Function: Write operation using default memory ordering to store the value specified by parameter `val` into the atomic type.

Parameters:

- val: T - The value to write to the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create a TestClass instance
    let testObj = TestClass(42)

    // Create another TestClass instance
    let newObj = TestClass(84)

    // Create an AtomicReference instance with initial value testObj
    let atomicRef = AtomicReference<TestClass>(testObj)

    // Use store to store the new value
    atomicRef.store(newObj)

    // Verify the stored value
    let loadedValue = atomicRef.load()
    println("Value after store: ${loadedValue.value}")
}
```

Execution Result:

```text
Value after store: 84
```

### func store(T, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: T, memoryOrder!: MemoryOrder): Unit
```

Function: Write operation using the memory ordering specified by parameter `memoryOrder` to store the value specified by parameter `val` into the atomic type.

> **Note:**
>
> This will be deprecated in future versions. Use [store(T)](#func-storet) instead.

Parameters:

- val: T - The value to write to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create a TestClass instance
    let testObj = TestClass(42)

    // Create another TestClass instance
    let newObj = TestClass(84)

    // Create an AtomicReference instance with initial value testObj
    let atomicRef = AtomicReference<TestClass>(testObj)

    // Use the deprecated store method to store the new value
    atomicRef.store(newObj, memoryOrder: SeqCst)

    // Verify the stored value
    let loadedValue = atomicRef.load()
    println("Value after store: ${loadedValue.value}")
}
```

Execution Result:

```text
Value after store: 84
```

### func swap(T)

```cangjie
public func swap(val: T): T
```

Function: Swap operation using default memory ordering to store the value specified by parameter `val` into the atomic type and return the previous value.

Parameters:

- val: T - The value to write to the atomic type.

Returns:

- T - The previous value before writing.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create a TestClass instance
    let testObj = TestClass(42)

    // Create another TestClass instance
    let newObj = TestClass(84)

    // Create an AtomicReference instance with initial value testObj
    let atomicRef = AtomicReference<TestClass>(testObj)

    // Use swap to swap the value
    let oldValue = atomicRef.swap(newObj)

    // Verify the previous and new values of the swap
    println("Previous value before swap: ${oldValue.value}")
    let newValue = atomicRef.load()
    println("New value after swap: ${newValue.value}")
}
```

Execution Result:

```text
Previous value before swap: 42
New value after swap: 84
```

### func swap(T, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: T, memoryOrder!: MemoryOrder): T
```

Function: Swap operation using the memory ordering specified by parameter `memoryOrder` to store the value specified by parameter `val` into the atomic type and return the previous value.

> **Note:**
>
> This will be deprecated in future versions. Use [swap(T)](#func-swapt) instead.

Parameters:

- val: T - The value to write to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- T - The previous value before writing.

Example:

<!-- verify -->
```cangjie
import std.sync.*

class TestClass {
    var value: Int32 = 0

    public init(val: Int32) {
        value = val
    }
}

main(): Unit {
    // Create a TestClass instance
    let testObj = TestClass(42)

    // Create another TestClass instance
    let newObj = TestClass(84)

    // Create an AtomicReference instance with initial value testObj
    let atomicRef = AtomicReference<TestClass>(testObj)

    // Use the deprecated swap method to swap the value
    let oldValue = atomicRef.swap(newObj, memoryOrder: SeqCst)

    // Verify the previous and new values of the swap
    println("Previous value before swap: ${oldValue.value}")
    let newValue = atomicRef.load()
    println("New value after swap: ${newValue.value}")
}
```

Execution Result:

```text
Previous value before swap: 42
New value after swap: 84
```

## class AtomicUInt16

```cangjie
public class AtomicUInt16 {
    public init(val: UInt16)
}
```

Function: Provides atomic operation-related functions for the [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) type.

### init(UInt16)

```cangjie
public init(val: UInt16)
```

Function: Constructs an instance of the atomic type [AtomicUInt16](sync_package_classes.md#class-atomicuint16) encapsulating the [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) data type, with its internal data initialized to the value of parameter `val`.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The initial value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("Created an AtomicUInt16 instance with initial value: ${atomicUInt16.load()}")

    // Set the value to 20
    atomicUInt16.store(20)
    println("Value after modification: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Created an AtomicUInt16 instance with initial value: 10
Value after modification: 20
```

### func compareAndSwap(UInt16, UInt16)

```cangjie
public func compareAndSwap(old: UInt16, new: UInt16): Bool
```

Function: Performs a CAS (Compare-And-Swap) operation using the default memory ordering.

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

Parameters:

- old: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to compare with the current atomic type.
- new: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to write to the atomic type if the comparison succeeds.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the compare-and-swap operation succeeds, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("Initial value: ${atomicUInt16.load()}")

    // Attempt CAS: expect current value 10, set new value 20
    let result1 = atomicUInt16.compareAndSwap(10, 20)
    println("Result of first CAS operation: ${result1}")
    println("Value after operation: ${atomicUInt16.load()}")

    // Attempt CAS again: expect current value 10, but the actual value is already 20, so it will fail
    let result2 = atomicUInt16.compareAndSwap(10, 30)
    println("Result of second CAS operation: ${result2}")
    println("Value after operation: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of first CAS operation: true
Value after operation: 20
Result of second CAS operation: false
Value after operation: 20
```

### func compareAndSwap(UInt16, UInt16, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: UInt16, new: UInt16, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: Performs a CAS operation, using the memory ordering specified by `successOrder` on success and `failureOrder` on failure.

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

> **Note:**
>
> This method will be deprecated in future versions. Use [compareAndSwap(UInt16, UInt16)](#func-compareandswapuint16-uint16) instead.

Parameters:

- old: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to compare with the current atomic type.
- new: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to write to the atomic type if the comparison succeeds.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read-modify-write" operation upon successful CAS.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read" operation upon failed CAS.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the compare-and-swap operation succeeds, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("Initial value: ${atomicUInt16.load()}")

    // Use the deprecated compareAndSwap method with the MemoryOrder parameter
    let result = atomicUInt16.compareAndSwap(10, 20, successOrder: SeqCst, failureOrder: SeqCst)
    println("Result of deprecated compareAndSwap method: ${result}")
    println("Value after operation: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of deprecated compareAndSwap method: true
Value after operation: 20
```

### func fetchAdd(UInt16)

```cangjie
public func fetchAdd(val: UInt16): UInt16
```

Function: Performs an addition operation between the atomic type's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the addition.

If the arithmetic result is outside the representable range of UInt16, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to add to the atomic type.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("Initial value: ${atomicUInt16.load()}")

    // Use fetchAdd to add 5 to the value and return the value before addition
    let oldValue = atomicUInt16.fetchAdd(5)
    println("Previous value before addition: ${oldValue}")
    println("Current value after addition: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before addition: 10
Current value after addition: 15
```

### func fetchAdd(UInt16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAdd(val: UInt16, memoryOrder!: MemoryOrder): UInt16
```

Function: Performs an addition operation between the atomic type's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the addition.

If the arithmetic result is outside the representable range of UInt16, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAdd(UInt16)](#func-fetchadduint16) instead.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to add to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("Initial value: ${atomicUInt16.load()}")

    // Use the deprecated fetchAdd method with the MemoryOrder parameter
    let oldValue = atomicUInt16.fetchAdd(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAdd: ${oldValue}")
    println("Current value after addition: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated fetchAdd: 10
Current value after addition: 15
```

### func fetchAnd(UInt16)

```cangjie
public func fetchAnd(val: UInt16): UInt16
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the operation.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to perform the AND operation with.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 15
    let atomicUInt16 = AtomicUInt16(15)
    println("Initial value: ${atomicUInt16.load()}")

    // Use fetchAnd to bitwise AND the value with 7 and return the value before the operation
    let oldValue = atomicUInt16.fetchAnd(7)
    println("Previous value before bitwise AND: ${oldValue}")
    println("Current value after bitwise AND: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise AND: 15
Current value after bitwise AND: 7
```

### func fetchAnd(UInt16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAnd(val: UInt16, memoryOrder!: MemoryOrder): UInt16
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAnd(UInt16)](#func-fetchanduint16) instead.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to perform the AND operation with.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 15
    let atomicUInt16 = AtomicUInt16(15)
    println("Initial value: ${atomicUInt16.load()}")

    // Use the deprecated fetchAnd method with the MemoryOrder parameter
    let oldValue = atomicUInt16.fetchAnd(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAnd: ${oldValue}")
    println("Current value after bitwise AND: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchAnd: 15
Current value after bitwise AND: 7
```

### func fetchOr(UInt16)

```cangjie
public func fetchOr(val: UInt16): UInt16
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the operation.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to perform the OR operation with.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 15
    let atomicUInt16 = AtomicUInt16(15)
    println("Initial value: ${atomicUInt16.load()}")

    // Use fetchOr to bitwise OR the value with 7 and return the value before the operation
    let oldValue = atomicUInt16.fetchOr(7)
    println("Previous value before bitwise OR: ${oldValue}")
    println("Current value after bitwise OR: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise OR: 15
Current value after bitwise OR: 15
```

### func fetchOr(UInt16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchOr(val: UInt16, memoryOrder!: MemoryOrder): UInt16
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and the parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result back to the current atomic type instance and returns the value before the OR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchOr(UInt16)](#func-fetchoruint16) instead.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to perform bitwise OR with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before performing the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 15
    let atomicUInt16 = AtomicUInt16(15)
    println("Initial value: ${atomicUInt16.load()}")

    // Use the deprecated fetchOr method with the MemoryOrder parameter
    let oldValue = atomicUInt16.fetchOr(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchOr: ${oldValue}")
    println("Current value after bitwise OR: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchOr: 15
Current value after bitwise OR: 15
```

### func fetchSub(UInt16)

```cangjie
public func fetchSub(val: UInt16): UInt16
```

Function: Performs a subtraction operation using default memory ordering, where the atomic type's value is the minuend and parameter `val` is the subtrahend. Writes the result back to the current atomic type instance and returns the value before the subtraction.

If the arithmetic result is outside the representable range of UInt16, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to subtract from the atomic type.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before performing the subtraction.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 20
    let atomicUInt16 = AtomicUInt16(20)
    println("Initial value: ${atomicUInt16.load()}")

    // Use fetchSub to subtract 5 from the value and return the value before subtraction
    let oldValue = atomicUInt16.fetchSub(5)
    println("Previous value before subtraction: ${oldValue}")
    println("Current value after subtraction: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before subtraction: 20
Current value after subtraction: 15
```

### func fetchSub(UInt16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchSub(val: UInt16, memoryOrder!: MemoryOrder): UInt16
```

Function: Performs a subtraction operation using the memory ordering specified by `memoryOrder`, where the atomic type's value is the minuend and parameter `val` is the subtrahend. Writes the result back to the current atomic type instance and returns the value before the subtraction.

If the arithmetic result is outside the representable range of UInt16, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchSub(UInt16)](#func-fetchsubuint16) instead.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to subtract from the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before performing the subtraction.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 20
    let atomicUInt16 = AtomicUInt16(20)
    println("Initial value: ${atomicUInt16.load()}")

    // Use the deprecated fetchSub method with the MemoryOrder parameter
    let oldValue = atomicUInt16.fetchSub(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchSub: ${oldValue}")
    println("Current value after subtraction: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before deprecated fetchSub: 20
Current value after subtraction: 15
```

### func fetchXor(UInt16)

```cangjie
public func fetchXor(val: UInt16): UInt16
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and parameter `val` using default memory ordering. Writes the result back to the current atomic type instance and returns the value before the XOR operation.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to perform bitwise XOR with the atomic type.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before performing the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 15
    let atomicUInt16 = AtomicUInt16(15)
    println("Initial value: ${atomicUInt16.load()}")

    // Use fetchXor to bitwise XOR the value with 7 and return the value before the operation
    let oldValue = atomicUInt16.fetchXor(7)
    println("Previous value before bitwise XOR: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise XOR: 15
Current value after bitwise XOR: 8
```

### func fetchXor(UInt16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchXor(val: UInt16, memoryOrder!: MemoryOrder): UInt16
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result back to the current atomic type instance and returns the value before the XOR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchXor(UInt16)](#func-fetchxoruint16) instead.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to perform bitwise XOR with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before performing the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 15
    let atomicUInt16 = AtomicUInt16(15)
    println("Initial value: ${atomicUInt16.load()}")

    // Use the deprecated fetchXor method with the MemoryOrder parameter
    let oldValue = atomicUInt16.fetchXor(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchXor: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchXor: 15
Current value after bitwise XOR: 8
```

### func load()

```cangjie
public func load(): UInt16
```

Function: Performs a read operation using default memory ordering to retrieve the atomic type's value.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("AtomicUInt16 instance value: ${atomicUInt16.load()}")

    // Modify the value
    atomicUInt16.store(20)
    println("Value after modification: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
AtomicUInt16 instance value: 10
Value after modification: 20
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): UInt16
```

Function: Performs a read operation using the memory ordering specified by `memoryOrder` to retrieve the atomic type's value.

> **Note:**
>
> This method will be deprecated in future versions. Use [load()](#func-load-7) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("AtomicUInt16 instance value: ${atomicUInt16.load()}")

    // Use the deprecated load method with the MemoryOrder parameter
    let value = atomicUInt16.load(memoryOrder: SeqCst)
    println("Value read by deprecated load: ${value}")
}
```

Execution Result:

```text
AtomicUInt16 instance value: 10
Value read by deprecated load: 10
```

### func store(UInt16)

```cangjie
public func store(val: UInt16): Unit
```

Function: Performs a write operation using default memory ordering to store the value specified by `val` into the atomic type.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to store in the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("Initial value: ${atomicUInt16.load()}")

    // Use store to set the value to 20
    atomicUInt16.store(20)
    println("Value after store: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after store: 20
```

### func store(UInt16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: UInt16, memoryOrder!: MemoryOrder): Unit
```

Function: Performs a write operation using the memory ordering specified by `memoryOrder` to store the value specified by `val` into the atomic type.

> **Note:**
>
> This method will be deprecated in future versions. Use [store(UInt16)](#func-storeuint16) instead.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to store in the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("Initial value: ${atomicUInt16.load()}")

    // Use the deprecated store method with the MemoryOrder parameter
    atomicUInt16.store(20, memoryOrder: SeqCst)
    println("Value after deprecated store: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after deprecated store: 20
```

### func swap(UInt16)

```cangjie
public func swap(val: UInt16): UInt16
```

Function: Swap operation using default memory ordering. Writes the value specified by parameter `val` to the atomic type and returns the previous value.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to be written to the atomic type.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before writing.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("Initial value: ${atomicUInt16.load()}")

    // Use swap to replace the value with 20 and return the previous value
    let oldValue = atomicUInt16.swap(20)
    println("Previous value before swap: ${oldValue}")
    println("Current value after swap: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before swap: 10
Current value after swap: 20
```

### func swap(UInt16, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: UInt16, memoryOrder!: MemoryOrder): UInt16
```

Function: Swap operation using the memory ordering specified by parameter `memoryOrder`. Writes the value specified by parameter `val` to the atomic type and returns the previous value.

> **Note:**
>
> This version will be deprecated in the future. Use [swap(UInt16)](#func-swapuint16) instead.

Parameters:

- val: [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value to be written to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [UInt16](../../core/core_package_api/core_package_intrinsics.md#uint16) - The value before writing.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt16 instance with initial value 10
    let atomicUInt16 = AtomicUInt16(10)
    println("Initial value: ${atomicUInt16.load()}")

    // Use the deprecated swap method with the MemoryOrder parameter
    let oldValue = atomicUInt16.swap(20, memoryOrder: SeqCst)
    println("Previous value before deprecated swap: ${oldValue}")
    println("Current value after swap: ${atomicUInt16.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated swap: 10
Current value after swap: 20
```

## class AtomicUInt32

```cangjie
public class AtomicUInt32 {
    public init(val: UInt32)
}
```

Function: Provides atomic operations for the [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) type.

### init(UInt32)

```cangjie
public init(val: UInt32)
```

Function: Constructs an instance of the atomic type [AtomicUInt32](sync_package_classes.md#class-atomicuint32) encapsulating a [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) data type, with its internal data initialized to the value specified by parameter `val`.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The initial value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("Created an AtomicUInt32 instance with initial value: ${atomicUInt32.load()}")

    // Set the value to 20
    atomicUInt32.store(20)
    println("Value after modification: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Created an AtomicUInt32 instance with initial value: 10
Value after modification: 20
```

### func compareAndSwap(UInt32, UInt32)

```cangjie
public func compareAndSwap(old: UInt32, new: UInt32): Bool
```

Function: CAS operation using default memory ordering.

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

Parameters:

- old: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to compare with the current atomic type.
- new: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to be written to the atomic type if the comparison is successful.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the compare-and-swap operation succeeds, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("Initial value: ${atomicUInt32.load()}")

    // Attempt CAS: expect current value 10, set new value 20
    let result1 = atomicUInt32.compareAndSwap(10, 20)
    println("Result of first CAS operation: ${result1}")
    println("Value after operation: ${atomicUInt32.load()}")

    // Attempt CAS again: expect current value 10, but the actual value is already 20, so it will fail
    let result2 = atomicUInt32.compareAndSwap(10, 30)
    println("Result of second CAS operation: ${result2}")
    println("Value after operation: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of first CAS operation: true
Value after operation: 20
Result of second CAS operation: false
Value after operation: 20
```

### func compareAndSwap(UInt32, UInt32, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: UInt32, new: UInt32, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: CAS operation using the memory ordering specified by `successOrder` on success and `failureOrder` on failure.

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

> **Note:**
>
> This version will be deprecated in the future. Use [compareAndSwap(UInt32, UInt32)](#func-compareandswapuint32-uint32) instead.

Parameters:

- old: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to compare with the current atomic type.
- new: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to be written to the atomic type if the comparison is successful.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read-modify-write" operation if the CAS operation succeeds.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read" operation if the CAS operation fails.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the compare-and-swap operation succeeds, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("Initial value: ${atomicUInt32.load()}")

    // Use the deprecated compareAndSwap method with the MemoryOrder parameter
    let result = atomicUInt32.compareAndSwap(10, 20, successOrder: SeqCst, failureOrder: SeqCst)
    println("Result of deprecated compareAndSwap method: ${result}")
    println("Value after operation: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of deprecated compareAndSwap method: true
Value after operation: 20
```

### func fetchAdd(UInt32)

```cangjie
public func fetchAdd(val: UInt32): UInt32
```

Function: Performs an addition operation using default memory ordering. Adds the value specified by parameter `val` to the atomic type, writes the result to the current atomic type instance, and returns the value before the addition.

If the arithmetic result is outside the representable range of UInt32, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to be added to the atomic type.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("Initial value: ${atomicUInt32.load()}")

    // Use fetchAdd to add 5 to the value and return the value before addition
    let oldValue = atomicUInt32.fetchAdd(5)
    println("Previous value before addition: ${oldValue}")
    println("Current value after addition: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before addition: 10
Current value after addition: 15
```

### func fetchAdd(UInt32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAdd(val: UInt32, memoryOrder!: MemoryOrder): UInt32
```

Function: Performs an addition operation using the memory ordering specified by parameter `memoryOrder`. Adds the value specified by parameter `val` to the atomic type, writes the result to the current atomic type instance, and returns the value before the addition.

If the arithmetic result is outside the representable range of UInt32, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This version will be deprecated in the future. Use [fetchAdd(UInt32)](#func-fetchadduint32) instead.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to be added to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("Initial value: ${atomicUInt32.load()}")

    // Use the deprecated fetchAdd method with the MemoryOrder parameter
    let oldValue = atomicUInt32.fetchAdd(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAdd: ${oldValue}")
    println("Current value after addition: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated fetchAdd: 10
Current value after addition: 15
```

### func fetchAnd(UInt32)

```cangjie
public func fetchAnd(val: UInt32): UInt32
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and the parameter `val` using the default memory ordering. Writes the result back to the current atomic type instance and returns the value before the AND operation.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to perform the AND operation with the atomic type.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value before performing the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 15
    let atomicUInt32 = AtomicUInt32(15)
    println("Initial value: ${atomicUInt32.load()}")

    // Use fetchAnd to bitwise AND the value with 7 and return the value before the operation
    let oldValue = atomicUInt32.fetchAnd(7)
    println("Previous value before bitwise AND: ${oldValue}")
    println("Current value after bitwise AND: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise AND: 15
Current value after bitwise AND: 7
```

### func fetchAnd(UInt32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAnd(val: UInt32, memoryOrder!: MemoryOrder): UInt32
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and the parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result back to the current atomic type instance and returns the value before the AND operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAnd(UInt32)](#func-fetchanduint32) instead.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to perform the AND operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value before performing the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 15
    let atomicUInt32 = AtomicUInt32(15)
    println("Initial value: ${atomicUInt32.load()}")

    // Use the deprecated fetchAnd method with the MemoryOrder parameter
    let oldValue = atomicUInt32.fetchAnd(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAnd: ${oldValue}")
    println("Current value after bitwise AND: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchAnd: 15
Current value after bitwise AND: 7
```

### func fetchOr(UInt32)

```cangjie
public func fetchOr(val: UInt32): UInt32
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and the parameter `val` using the default memory ordering. Writes the result back to the current atomic type instance and returns the value before the OR operation.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to perform the OR operation with the atomic type.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value before performing the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 15
    let atomicUInt32 = AtomicUInt32(15)
    println("Initial value: ${atomicUInt32.load()}")

    // Use fetchOr to bitwise OR the value with 7 and return the value before the operation
    let oldValue = atomicUInt32.fetchOr(7)
    println("Previous value before bitwise OR: ${oldValue}")
    println("Current value after bitwise OR: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise OR: 15
Current value after bitwise OR: 15
```

### func fetchOr(UInt32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchOr(val: UInt32, memoryOrder!: MemoryOrder): UInt32
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and the parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result back to the current atomic type instance and returns the value before the OR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchOr(UInt32)](#func-fetchoruint32) instead.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to perform the OR operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value before performing the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 15
    let atomicUInt32 = AtomicUInt32(15)
    println("Initial value: ${atomicUInt32.load()}")

    // Use the deprecated fetchOr method with the MemoryOrder parameter
    let oldValue = atomicUInt32.fetchOr(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchOr: ${oldValue}")
    println("Current value after bitwise OR: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchOr: 15
Current value after bitwise OR: 15
```

### func fetchSub(UInt32)

```cangjie
public func fetchSub(val: UInt32): UInt32
```

Function: Performs a subtraction operation between the current atomic type instance's value (as the minuend) and the parameter `val` (as the subtrahend) using the default memory ordering. Writes the result back to the current atomic type instance and returns the value before the subtraction.

If the arithmetic result is outside the representable range of UInt32, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to perform the subtraction with the atomic type.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value before performing the subtraction.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 20
    let atomicUInt32 = AtomicUInt32(20)
    println("Initial value: ${atomicUInt32.load()}")

    // Use fetchSub to subtract 5 from the value and return the value before subtraction
    let oldValue = atomicUInt32.fetchSub(5)
    println("Previous value before subtraction: ${oldValue}")
    println("Current value after subtraction: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before subtraction: 20
Current value after subtraction: 15
```

### func fetchSub(UInt32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchSub(val: UInt32, memoryOrder!: MemoryOrder): UInt32
```

Function: Performs a subtraction operation between the current atomic type instance's value (as the minuend) and the parameter `val` (as the subtrahend) using the memory ordering specified by `memoryOrder`. Writes the result back to the current atomic type instance and returns the value before the subtraction.

If the arithmetic result is outside the representable range of UInt32, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchSub(UInt32)](#func-fetchsubuint32) instead.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to perform the subtraction with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value before performing the subtraction.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 20
    let atomicUInt32 = AtomicUInt32(20)
    println("Initial value: ${atomicUInt32.load()}")

    // Use the deprecated fetchSub method with the MemoryOrder parameter
    let oldValue = atomicUInt32.fetchSub(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchSub: ${oldValue}")
    println("Current value after subtraction: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before deprecated fetchSub: 20
Current value after subtraction: 15
```

### func fetchXor(UInt32)

```cangjie
public func fetchXor(val: UInt32): UInt32
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and the parameter `val` using the default memory ordering. Writes the result back to the current atomic type instance and returns the value before the XOR operation.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to perform the XOR operation with the atomic type.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value before performing the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 15
    let atomicUInt32 = AtomicUInt32(15)
    println("Initial value: ${atomicUInt32.load()}")

    // Use fetchXor to bitwise XOR the value with 7 and return the value before the operation
    let oldValue = atomicUInt32.fetchXor(7)
    println("Previous value before bitwise XOR: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise XOR: 15
Current value after bitwise XOR: 8
```

### func fetchXor(UInt32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchXor(val: UInt32, memoryOrder!: MemoryOrder): UInt32
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and the parameter `val` using the memory ordering specified by `memoryOrder`. Writes the result back to the current atomic type instance and returns the value before the XOR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchXor(UInt32)](#func-fetchxoruint32) instead.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to perform the XOR operation with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for this operation.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value before performing the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 15
    let atomicUInt32 = AtomicUInt32(15)
    println("Initial value: ${atomicUInt32.load()}")

    // Use the deprecated fetchXor method with the MemoryOrder parameter
    let oldValue = atomicUInt32.fetchXor(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchXor: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchXor: 15
Current value after bitwise XOR: 8
```

### func load()

```cangjie
public func load(): UInt32
```

Function: Read operation, using the default memory ordering, to read the value of an atomic type.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("AtomicUInt32 instance value: ${atomicUInt32.load()}")

    // Modify the value
    atomicUInt32.store(20)
    println("Value after modification: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
AtomicUInt32 instance value: 10
Value after modification: 20
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): UInt32
```

Function: Read operation, using the memory ordering specified by the parameter `memoryOrder`, to read the value of an atomic type.

> **Note:**
>
> This method will be deprecated in future versions. Use [load()](#func-load-8) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("AtomicUInt32 instance value: ${atomicUInt32.load()}")

    // Use the deprecated load method with the MemoryOrder parameter
    let value = atomicUInt32.load(memoryOrder: SeqCst)
    println("Value read by deprecated load: ${value}")
}
```

Execution Result:

```text
AtomicUInt32 instance value: 10
Value read by deprecated load: 10
```

### func store(UInt32)

```cangjie
public func store(val: UInt32): Unit
```

Function: Write operation, using the default memory ordering, to write the value specified by the parameter `val` into the atomic type.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to be written into the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("Initial value: ${atomicUInt32.load()}")

    // Use store to set the value to 20
    atomicUInt32.store(20)
    println("Value after store: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after store: 20
```

### func store(UInt32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: UInt32, memoryOrder!: MemoryOrder): Unit
```

Function: Write operation, using the memory ordering specified by the parameter `memoryOrder`, to write the value specified by the parameter `val` into the atomic type.

> **Note:**
>
> This method will be deprecated in future versions. Use [store(UInt32)](#func-storeuint32) instead.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to be written into the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("Initial value: ${atomicUInt32.load()}")

    // Use the deprecated store method with the MemoryOrder parameter
    atomicUInt32.store(20, memoryOrder: SeqCst)
    println("Value after deprecated store: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after deprecated store: 20
```

### func swap(UInt32)

```cangjie
public func swap(val: UInt32): UInt32
```

Function: Swap operation, using the default memory ordering, to write the value specified by the parameter `val` into the atomic type and return the previous value.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to be written into the atomic type.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The previous value before the write.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("Initial value: ${atomicUInt32.load()}")

    // Use swap to replace the value with 20 and return the previous value
    let oldValue = atomicUInt32.swap(20)
    println("Previous value before swap: ${oldValue}")
    println("Current value after swap: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before swap: 10
Current value after swap: 20
```

### func swap(UInt32, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: UInt32, memoryOrder!: MemoryOrder): UInt32
```

Function: Swap operation, using the memory ordering specified by the parameter `memoryOrder`, to write the value specified by the parameter `val` into the atomic type and return the previous value.

> **Note:**
>
> This method will be deprecated in future versions. Use [swap(UInt32)](#func-swapuint32) instead.

Parameters:

- val: [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The value to be written into the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [UInt32](../../core/core_package_api/core_package_intrinsics.md#uint32) - The previous value before the write.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt32 instance with initial value 10
    let atomicUInt32 = AtomicUInt32(10)
    println("Initial value: ${atomicUInt32.load()}")

    // Use the deprecated swap method with the MemoryOrder parameter
    let oldValue = atomicUInt32.swap(20, memoryOrder: SeqCst)
    println("Previous value before deprecated swap: ${oldValue}")
    println("Current value after swap: ${atomicUInt32.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated swap: 10
Current value after swap: 20
```

## class AtomicUInt64

```cangjie
public class AtomicUInt64 {
    public init(val: UInt64)
}
```

Function: Provides atomic operations for the [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) data type.

### init(UInt64)

```cangjie
public init(val: UInt64)
```

Function: Constructs an instance of the atomic type [AtomicUInt64](sync_package_classes.md#class-atomicuint64) encapsulating a [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) data type, with its internal data initialized to the value specified by the parameter `val`.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The initial value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("Created an AtomicUInt64 instance with initial value: ${atomicUInt64.load()}")

    // Set the value to 20
    atomicUInt64.store(20)
    println("Value after modification: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Created an AtomicUInt64 instance with initial value: 10
Value after modification: 20
```

### func compareAndSwap(UInt64, UInt64)

```cangjie
public func compareAndSwap(old: UInt64, new: UInt64): Bool
```

Function: CAS (Compare-And-Swap) operation, using the default memory ordering.

Compares the current value of the atomic type with the value specified by the parameter `old`. If they are equal, writes the value specified by the parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

Parameters:

- old: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to compare with the current atomic type.
- new: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to write into the atomic type if the comparison is successful.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap is successful, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("Initial value: ${atomicUInt64.load()}")

    // Attempt CAS: expect current value 10, set new value 20
    let result1 = atomicUInt64.compareAndSwap(10, 20)
    println("Result of first CAS operation: ${result1}")
    println("Value after operation: ${atomicUInt64.load()}")

    // Attempt CAS again: expect current value 10, but the actual value is already 20, so it will fail
    let result2 = atomicUInt64.compareAndSwap(10, 30)
    println("Result of second CAS operation: ${result2}")
    println("Value after operation: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of first CAS operation: true
Value after operation: 20
Result of second CAS operation: false
Value after operation: 20
```

### func compareAndSwap(UInt64, UInt64, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: UInt64, new: UInt64, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: CAS (Compare-And-Swap) operation, using the memory ordering specified by `successOrder` on success and `failureOrder` on failure.

Compares the current value of the atomic type with the value specified by the parameter `old`. If they are equal, writes the value specified by the parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

> **Note:**
>
> This method will be deprecated in future versions. Use [compareAndSwap(UInt64, UInt64)](#func-compareandswapuint64-uint64) instead.

Parameters:

- old: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to compare with the current atomic type.
- new: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to write to the atomic type if the comparison succeeds.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read-modify-write" operation if the CAS operation succeeds.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read" operation if the CAS operation fails.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the compare-and-swap succeeds, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("Initial value: ${atomicUInt64.load()}")

    // Use the deprecated compareAndSwap method with the MemoryOrder parameter
    let result = atomicUInt64.compareAndSwap(10, 20, successOrder: SeqCst, failureOrder: SeqCst)
    println("Result of deprecated compareAndSwap method: ${result}")
    println("Value after operation: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of deprecated compareAndSwap method: true
Value after operation: 20
```

### func fetchAdd(UInt64)

```cangjie
public func fetchAdd(val: UInt64): UInt64
```

Function: Performs an addition operation between the atomic type's value and the parameter `val` using the default memory ordering, writes the result to the current atomic type instance, and returns the value before the addition.

If the arithmetic result is outside the representable range of UInt64, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to add to the atomic type.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("Initial value: ${atomicUInt64.load()}")

    // Use fetchAdd to add 5 to the value and return the value before addition
    let oldValue = atomicUInt64.fetchAdd(5)
    println("Previous value before addition: ${oldValue}")
    println("Current value after addition: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before addition: 10
Current value after addition: 15
```

### func fetchAdd(UInt64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAdd(val: UInt64, memoryOrder!: MemoryOrder): UInt64
```

Function: Performs an addition operation between the atomic type's value and the parameter `val` using the memory ordering specified by `memoryOrder`, writes the result to the current atomic type instance, and returns the value before the addition.

If the arithmetic result is outside the representable range of UInt64, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAdd(UInt64)](#func-fetchadduint64) instead.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to add to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("Initial value: ${atomicUInt64.load()}")

    // Use the deprecated fetchAdd method with the MemoryOrder parameter
    let oldValue = atomicUInt64.fetchAdd(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAdd: ${oldValue}")
    println("Current value after addition: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated fetchAdd: 10
Current value after addition: 15
```

### func fetchAnd(UInt64)

```cangjie
public func fetchAnd(val: UInt64): UInt64
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and the parameter `val` using the default memory ordering, writes the result to the current atomic type instance, and returns the value before the operation.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to perform the bitwise AND with the atomic type.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 15
    let atomicUInt64 = AtomicUInt64(15)
    println("Initial value: ${atomicUInt64.load()}")

    // Use fetchAnd to bitwise AND the value with 7 and return the value before the operation
    let oldValue = atomicUInt64.fetchAnd(7)
    println("Previous value before bitwise AND: ${oldValue}")
    println("Current value after bitwise AND: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise AND: 15
Current value after bitwise AND: 7
```

### func fetchAnd(UInt64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAnd(val: UInt64, memoryOrder!: MemoryOrder): UInt64
```

Function: Performs a bitwise AND operation between the current atomic type instance's value and the parameter `val` using the memory ordering specified by `memoryOrder`, writes the result to the current atomic type instance, and returns the value before the operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAnd(UInt64)](#func-fetchanduint64) instead.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to perform the bitwise AND with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 15
    let atomicUInt64 = AtomicUInt64(15)
    println("Initial value: ${atomicUInt64.load()}")

    // Use the deprecated fetchAnd method with the MemoryOrder parameter
    let oldValue = atomicUInt64.fetchAnd(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAnd: ${oldValue}")
    println("Current value after bitwise AND: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchAnd: 15
Current value after bitwise AND: 7
```

### func fetchOr(UInt64)

```cangjie
public func fetchOr(val: UInt64): UInt64
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and the parameter `val` using the default memory ordering, writes the result to the current atomic type instance, and returns the value before the operation.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to perform the bitwise OR with the atomic type.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 15
    let atomicUInt64 = AtomicUInt64(15)
    println("Initial value: ${atomicUInt64.load()}")

    // Use fetchOr to bitwise OR the value with 7 and return the value before the operation
    let oldValue = atomicUInt64.fetchOr(7)
    println("Previous value before bitwise OR: ${oldValue}")
    println("Current value after bitwise OR: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise OR: 15
Current value after bitwise OR: 15
```

### func fetchOr(UInt64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchOr(val: UInt64, memoryOrder!: MemoryOrder): UInt64
```

Function: Performs a bitwise OR operation between the current atomic type instance's value and the parameter `val` using the memory ordering specified by `memoryOrder`, writes the result to the current atomic type instance, and returns the value before the operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchOr(UInt64)](#func-fetchoruint64) instead.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to perform the bitwise OR with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 15
    let atomicUInt64 = AtomicUInt64(15)
    println("Initial value: ${atomicUInt64.load()}")

    // Use the deprecated fetchOr method with the MemoryOrder parameter
    let oldValue = atomicUInt64.fetchOr(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchOr: ${oldValue}")
    println("Current value after bitwise OR: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchOr: 15
Current value after bitwise OR: 15
```

### func fetchSub(UInt64)

```cangjie
public func fetchSub(val: UInt64): UInt64
```

Function: Performs a subtraction operation where the atomic type's value is the minuend and the parameter `val` is the subtrahend, using the default memory ordering, writes the result to the current atomic type instance, and returns the value before the subtraction.

If the arithmetic result is outside the representable range of UInt64, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to subtract from the atomic type.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the subtraction operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 20
    let atomicUInt64 = AtomicUInt64(20)
    println("Initial value: ${atomicUInt64.load()}")

    // Use fetchSub to subtract 5 from the value and return the value before subtraction
    let oldValue = atomicUInt64.fetchSub(5)
    println("Previous value before subtraction: ${oldValue}")
    println("Current value after subtraction: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before subtraction: 20
Current value after subtraction: 15
```

### func fetchSub(UInt64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchSub(val: UInt64, memoryOrder!: MemoryOrder): UInt64
```

Function: Performs a subtraction operation where the atomic type's value is the minuend and the parameter `val` is the subtrahend, using the memory ordering specified by `memoryOrder`, writes the result to the current atomic type instance, and returns the value before the subtraction.

If the arithmetic result is outside the representable range of UInt64, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchSub(UInt64)](#func-fetchsubuint64) instead.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to subtract from the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the subtraction operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 20
    let atomicUInt64 = AtomicUInt64(20)
    println("Initial value: ${atomicUInt64.load()}")

    // Use the deprecated fetchSub method with the MemoryOrder parameter
    let oldValue = atomicUInt64.fetchSub(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchSub: ${oldValue}")
    println("Current value after subtraction: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before deprecated fetchSub: 20
Current value after subtraction: 15
```

### func fetchXor(UInt64)

```cangjie
public func fetchXor(val: UInt64): UInt64
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and the parameter `val` using the default memory ordering. Writes the result to the current atomic type instance and returns the value before the XOR operation.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to perform XOR with the atomic type.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 15
    let atomicUInt64 = AtomicUInt64(15)
    println("Initial value: ${atomicUInt64.load()}")

    // Use fetchXor to bitwise XOR the value with 7 and return the value before the operation
    let oldValue = atomicUInt64.fetchXor(7)
    println("Previous value before bitwise XOR: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise XOR: 15
Current value after bitwise XOR: 8
```

### func fetchXor(UInt64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchXor(val: UInt64, memoryOrder!: MemoryOrder): UInt64
```

Function: Performs a bitwise XOR operation between the current atomic type instance's value and the parameter `val` using the specified `memoryOrder`. Writes the result to the current atomic type instance and returns the value before the XOR operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchXor(UInt64)](#func-fetchxoruint64) instead.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to perform XOR with the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 15
    let atomicUInt64 = AtomicUInt64(15)
    println("Initial value: ${atomicUInt64.load()}")

    // Use the deprecated fetchXor method with the MemoryOrder parameter
    let oldValue = atomicUInt64.fetchXor(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchXor: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchXor: 15
Current value after bitwise XOR: 8
```

### func load()

```cangjie
public func load(): UInt64
```

Function: Performs a read operation using the default memory ordering to retrieve the atomic type's value.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("AtomicUInt64 instance value: ${atomicUInt64.load()}")

    // Modify the value
    atomicUInt64.store(20)
    println("Value after modification: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
AtomicUInt64 instance value: 10
Value after modification: 20
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): UInt64
```

Function: Performs a read operation using the specified `memoryOrder` to retrieve the atomic type's value.

> **Note:**
>
> This method will be deprecated in future versions. Use [load()](#func-load-9) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("AtomicUInt64 instance value: ${atomicUInt64.load()}")

    // Use the deprecated load method with the MemoryOrder parameter
    let value = atomicUInt64.load(memoryOrder: SeqCst)
    println("Value read by deprecated load: ${value}")
}
```

Execution Result:

```text
AtomicUInt64 instance value: 10
Value read by deprecated load: 10
```

### func store(UInt64)

```cangjie
public func store(val: UInt64): Unit
```

Function: Performs a write operation using the default memory ordering to store the value specified by `val` into the atomic type.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to be stored in the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("Initial value: ${atomicUInt64.load()}")

    // Use store to set the value to 20
    atomicUInt64.store(20)
    println("Value after store: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after store: 20
```

### func store(UInt64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: UInt64, memoryOrder!: MemoryOrder): Unit
```

Function: Performs a write operation using the specified `memoryOrder` to store the value specified by `val` into the atomic type.

> **Note:**
>
> This method will be deprecated in future versions. Use [store(UInt64)](#func-storeuint64) instead.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to be stored in the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("Initial value: ${atomicUInt64.load()}")

    // Use the deprecated store method with the MemoryOrder parameter
    atomicUInt64.store(20, memoryOrder: SeqCst)
    println("Value after deprecated store: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after deprecated store: 20
```

### func swap(UInt64)

```cangjie
public func swap(val: UInt64): UInt64
```

Function: Performs an exchange operation using the default memory ordering to store the value specified by `val` into the atomic type and returns the value before the write.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to be stored in the atomic type.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the write operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("Initial value: ${atomicUInt64.load()}")

    // Use swap to replace the value with 20 and return the previous value
    let oldValue = atomicUInt64.swap(20)
    println("Previous value before swap: ${oldValue}")
    println("Current value after swap: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before swap: 10
Current value after swap: 20
```

### func swap(UInt64, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: UInt64, memoryOrder!: MemoryOrder): UInt64
```

Function: Performs an exchange operation using the specified `memoryOrder` to store the value specified by `val` into the atomic type and returns the value before the write.

> **Note:**
>
> This method will be deprecated in future versions. Use [swap(UInt64)](#func-swapuint64) instead.

Parameters:

- val: [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value to be stored in the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the current operation.

Returns:

- [UInt64](../../core/core_package_api/core_package_intrinsics.md#uint64) - The value before the write operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt64 instance with initial value 10
    let atomicUInt64 = AtomicUInt64(10)
    println("Initial value: ${atomicUInt64.load()}")

    // Use the deprecated swap method with the MemoryOrder parameter
    let oldValue = atomicUInt64.swap(20, memoryOrder: SeqCst)
    println("Previous value before deprecated swap: ${oldValue}")
    println("Current value after swap: ${atomicUInt64.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated swap: 10
Current value after swap: 20
```

## class AtomicUInt8

```cangjie
public class AtomicUInt8 {
    public init(val: UInt8)
}
```

Function: Provides atomic operation functions for the [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) data type.

### init(UInt8)

```cangjie
public init(val: UInt8)
```

Function: Constructs an instance of the atomic type [AtomicUInt8](sync_package_classes.md#class-atomicuint8) encapsulating a [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) data type, with its internal data initialized to the value of parameter `val`.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The initial value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("Created an AtomicUInt8 instance with initial value: ${atomicUInt8.load()}")

    // Set the value to 20
    atomicUInt8.store(20)
    println("Value after modification: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Created an AtomicUInt8 instance with initial value: 10
Value after modification: 20
```

### func compareAndSwap(UInt8, UInt8)

```cangjie
public func compareAndSwap(old: UInt8, new: UInt8): Bool
```

Function: Performs a CAS (Compare-And-Swap) operation using the default memory ordering.

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

Parameters:

- old: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to compare with the current atomic type.
- new: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to write to the atomic type if the comparison is successful.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap is successful, otherwise `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("Initial value: ${atomicUInt8.load()}")

    // Attempt CAS: expect current value 10, set new value 20
    let result1 = atomicUInt8.compareAndSwap(10, 20)
    println("Result of first CAS operation: ${result1}")
    println("Value after operation: ${atomicUInt8.load()}")

    // Attempt CAS again: expect current value 10, but the actual value is already 20, so it will fail
    let result2 = atomicUInt8.compareAndSwap(10, 30)
    println("Result of second CAS operation: ${result2}")
    println("Value after operation: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of first CAS operation: true
Value after operation: 20
Result of second CAS operation: false
Value after operation: 20
```

### func compareAndSwap(UInt8, UInt8, MemoryOrder, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func compareAndSwap(old: UInt8, new: UInt8, successOrder!: MemoryOrder, failureOrder!: MemoryOrder): Bool
```

Function: Performs a CAS operation using the memory ordering specified by `successOrder` on success and `failureOrder` on failure.

Compares the current value of the atomic type with the value specified by parameter `old`. If they are equal, writes the value specified by parameter `new` and returns `true`; otherwise, does not write the value and returns `false`.

> **Note:**
>
> This method will be deprecated in future versions. Use [compareAndSwap(UInt8, UInt8)](#func-compareandswapuint8-uint8) instead.

Parameters:

- old: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to compare with the current atomic type.
- new: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to write to the atomic type if the comparison is successful.
- successOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read-modify-write" operation on success.
- failureOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the "read" operation on failure.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the swap is successful, otherwise `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("Initial value: ${atomicUInt8.load()}")

    // Use the deprecated compareAndSwap method with the MemoryOrder parameter
    let result = atomicUInt8.compareAndSwap(10, 20, successOrder: SeqCst, failureOrder: SeqCst)
    println("Result of deprecated compareAndSwap method: ${result}")
    println("Value after operation: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Result of deprecated compareAndSwap method: true
Value after operation: 20
```

### func fetchAdd(UInt8)

```cangjie
public func fetchAdd(val: UInt8): UInt8
```

Function: Performs an addition operation on the atomic type's value with parameter `val` using the default memory ordering, writes the result to the current atomic type instance, and returns the value before the addition.

If the arithmetic result is outside the representable range of UInt8, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to add to the atomic type.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("Initial value: ${atomicUInt8.load()}")

    // Use fetchAdd to add 5 to the value and return the value before addition
    let oldValue = atomicUInt8.fetchAdd(5)
    println("Previous value before addition: ${oldValue}")
    println("Current value after addition: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before addition: 10
Current value after addition: 15
```

### func fetchAdd(UInt8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAdd(val: UInt8, memoryOrder!: MemoryOrder): UInt8
```

Function: Performs an addition operation on the atomic type's value with parameter `val` using the memory ordering specified by `memoryOrder`, writes the result to the current atomic type instance, and returns the value before the addition.

If the arithmetic result is outside the representable range of UInt8, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAdd(UInt8)](#func-fetchadduint8) instead.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to add to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the addition operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("Initial value: ${atomicUInt8.load()}")

    // Use the deprecated fetchAdd method with the MemoryOrder parameter
    let oldValue = atomicUInt8.fetchAdd(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAdd: ${oldValue}")
    println("Current value after addition: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated fetchAdd: 10
Current value after addition: 15
```

### func fetchAnd(UInt8)

```cangjie
public func fetchAnd(val: UInt8): UInt8
```

Function: Performs a bitwise AND operation on the current atomic type's value with parameter `val` using the default memory ordering, writes the result to the current atomic type instance, and returns the value before the operation.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to perform the AND operation with.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 15
    let atomicUInt8 = AtomicUInt8(15)
    println("Initial value: ${atomicUInt8.load()}")

    // Use fetchAnd to bitwise AND the value with 7 and return the value before the operation
    let oldValue = atomicUInt8.fetchAnd(7)
    println("Previous value before bitwise AND: ${oldValue}")
    println("Current value after bitwise AND: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise AND: 15
Current value after bitwise AND: 7
```

### func fetchAnd(UInt8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchAnd(val: UInt8, memoryOrder!: MemoryOrder): UInt8
```

Function: Performs a bitwise AND operation on the current atomic type's value with parameter `val` using the memory ordering specified by `memoryOrder`, writes the result to the current atomic type instance, and returns the value before the operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchAnd(UInt8)](#func-fetchanduint8) instead.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to perform the AND operation with.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the AND operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 15
    let atomicUInt8 = AtomicUInt8(15)
    println("Initial value: ${atomicUInt8.load()}")

    // Use the deprecated fetchAnd method with the MemoryOrder parameter
    let oldValue = atomicUInt8.fetchAnd(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchAnd: ${oldValue}")
    println("Current value after bitwise AND: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchAnd: 15
Current value after bitwise AND: 7
```

### func fetchOr(UInt8)

```cangjie
public func fetchOr(val: UInt8): UInt8
```

Function: Performs a bitwise OR operation on the current atomic type's value with parameter `val` using the default memory ordering, writes the result to the current atomic type instance, and returns the value before the operation.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to perform the OR operation with.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 15
    let atomicUInt8 = AtomicUInt8(15)
    println("Initial value: ${atomicUInt8.load()}")

    // Use fetchOr to bitwise OR the value with 7 and return the value before the operation
    let oldValue = atomicUInt8.fetchOr(7)
    println("Previous value before bitwise OR: ${oldValue}")
    println("Current value after bitwise OR: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise OR: 15
Current value after bitwise OR: 15
```

### func fetchOr(UInt8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchOr(val: UInt8, memoryOrder!: MemoryOrder): UInt8
```

Function: Performs a bitwise OR operation on the current atomic type's value with parameter `val` using the memory ordering specified by `memoryOrder`, writes the result to the current atomic type instance, and returns the value before the operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchOr(UInt8)](#func-fetchoruint8) instead.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to perform the OR operation with.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the OR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 15
    let atomicUInt8 = AtomicUInt8(15)
    println("Initial value: ${atomicUInt8.load()}")

    // Use the deprecated fetchOr method with the MemoryOrder parameter
    let oldValue = atomicUInt8.fetchOr(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchOr: ${oldValue}")
    println("Current value after bitwise OR: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchOr: 15
Current value after bitwise OR: 15
```

### func fetchSub(UInt8)

```cangjie
public func fetchSub(val: UInt8): UInt8
```

Function: Performs a subtraction operation using the atomic type's value as the minuend and parameter `val` as the subtrahend, using the default memory ordering, writes the result to the current atomic type instance, and returns the value before the operation.

If the arithmetic result is outside the representable range of UInt8, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to subtract from the atomic type.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the subtraction operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 20
    let atomicUInt8 = AtomicUInt8(20)
    println("Initial value: ${atomicUInt8.load()}")

    // Use fetchSub to subtract 5 from the value and return the value before subtraction
    let oldValue = atomicUInt8.fetchSub(5)
    println("Previous value before subtraction: ${oldValue}")
    println("Current value after subtraction: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before subtraction: 20
Current value after subtraction: 15
```

### func fetchSub(UInt8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchSub(val: UInt8, memoryOrder!: MemoryOrder): UInt8
```

Function: Performs a subtraction operation using the atomic type's value as the minuend and parameter `val` as the subtrahend, using the memory ordering specified by `memoryOrder`, writes the result to the current atomic type instance, and returns the value before the operation.

If the arithmetic result is outside the representable range of UInt8, the result wraps around according to the bit width of that type, and no OverflowException is thrown due to integer overflow.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchSub(UInt8)](#func-fetchsubuint8) instead.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to subtract from the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the subtraction operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 20
    let atomicUInt8 = AtomicUInt8(20)
    println("Initial value: ${atomicUInt8.load()}")

    // Use the deprecated fetchSub method with the MemoryOrder parameter
    let oldValue = atomicUInt8.fetchSub(5, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchSub: ${oldValue}")
    println("Current value after subtraction: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 20
Previous value before deprecated fetchSub: 20
Current value after subtraction: 15
```

### func fetchXor(UInt8)

```cangjie
public func fetchXor(val: UInt8): UInt8
```

Function: Performs a bitwise XOR operation on the current atomic type's value with parameter `val` using the default memory ordering, writes the result to the current atomic type instance, and returns the value before the operation.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to perform the XOR operation with.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 15
    let atomicUInt8 = AtomicUInt8(15)
    println("Initial value: ${atomicUInt8.load()}")

    // Use fetchXor to bitwise XOR the value with 7 and return the value before the operation
    let oldValue = atomicUInt8.fetchXor(7)
    println("Previous value before bitwise XOR: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before bitwise XOR: 15
Current value after bitwise XOR: 8
```

### func fetchXor(UInt8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func fetchXor(val: UInt8, memoryOrder!: MemoryOrder): UInt8
```

Function: Performs a bitwise XOR operation on the current atomic type's value with parameter `val` using the memory ordering specified by `memoryOrder`, writes the result to the current atomic type instance, and returns the value before the operation.

> **Note:**
>
> This method will be deprecated in future versions. Use [fetchXor(UInt8)](#func-fetchxoruint8) instead.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to perform the XOR operation with.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the XOR operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 15
    let atomicUInt8 = AtomicUInt8(15)
    println("Initial value: ${atomicUInt8.load()}")

    // Use the deprecated fetchXor method with the MemoryOrder parameter
    let oldValue = atomicUInt8.fetchXor(7, memoryOrder: SeqCst)
    println("Previous value before deprecated fetchXor: ${oldValue}")
    println("Current value after bitwise XOR: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 15
Previous value before deprecated fetchXor: 15
Current value after bitwise XOR: 8
```

### func load()

```cangjie
public func load(): UInt8
```

Function: Performs a read operation using the default memory ordering to read the value of the atomic type.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("AtomicUInt8 instance value: ${atomicUInt8.load()}")

    // Modify the value
    atomicUInt8.store(20)
    println("Value after modification: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
AtomicUInt8 instance value: 10
Value after modification: 20
```

### func load(MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func load(memoryOrder!: MemoryOrder): UInt8
```

Function: Performs a read operation using the memory ordering specified by `memoryOrder` to read the value of the atomic type.

> **Note:**
>
> This method will be deprecated in future versions. Use [load()](#func-load-10) instead.

Parameters:

- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The current value of the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("AtomicUInt8 instance value: ${atomicUInt8.load()}")

    // Use the deprecated load method with the MemoryOrder parameter
    let value = atomicUInt8.load(memoryOrder: SeqCst)
    println("Value read by deprecated load: ${value}")
}
```

Execution Result:

```text
AtomicUInt8 instance value: 10
Value read by deprecated load: 10
```

### func store(UInt8)

```cangjie
public func store(val: UInt8): Unit
```

Function: Performs a write operation using the default memory ordering to write the value specified by parameter `val` to the atomic type.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to write to the atomic type.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("Initial value: ${atomicUInt8.load()}")

    // Use store to set the value to 20
    atomicUInt8.store(20)
    println("Value after store: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after store: 20
```

### func store(UInt8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func store(val: UInt8, memoryOrder!: MemoryOrder): Unit
```

Function: Performs a write operation using the memory ordering specified by `memoryOrder` to write the value specified by parameter `val` to the atomic type.

> **Note:**
>
> This method will be deprecated in future versions. Use [store(UInt8)](#func-storeuint8) instead.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to write to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("Initial value: ${atomicUInt8.load()}")

    // Use the deprecated store method with the MemoryOrder parameter
    atomicUInt8.store(20, memoryOrder: SeqCst)
    println("Value after deprecated store: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Value after deprecated store: 20
```

### func swap(UInt8)

```cangjie
public func swap(val: UInt8): UInt8
```

Function: Performs a swap operation using the default memory ordering to write the value specified by parameter `val` to the atomic type and returns the value before the write.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to write to the atomic type.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the write.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("Initial value: ${atomicUInt8.load()}")

    // Use swap to replace the value with 20 and return the previous value
    let oldValue = atomicUInt8.swap(20)
    println("Previous value before swap: ${oldValue}")
    println("Current value after swap: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before swap: 10
Current value after swap: 20
```

### func swap(UInt8, MemoryOrder) <sup>(deprecated)</sup>

```cangjie
public func swap(val: UInt8, memoryOrder!: MemoryOrder): UInt8
```

Function: Performs a swap operation using the memory ordering specified by `memoryOrder` to write the value specified by parameter `val` to the atomic type and returns the value before the write.

> **Note:**
>
> This method will be deprecated in future versions. Use [swap(UInt8)](#func-swapuint8) instead.

Parameters:

- val: [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value to write to the atomic type.
- memoryOrder!: [MemoryOrder <sup>(deprecated)</sup>](sync_package_enums.md#enum-memoryorder-deprecated) - The memory ordering for the operation.

Returns:

- [UInt8](../../core/core_package_api/core_package_intrinsics.md#uint8) - The value before the write.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create an AtomicUInt8 instance with initial value 10
    let atomicUInt8 = AtomicUInt8(10)
    println("Initial value: ${atomicUInt8.load()}")

    // Use the deprecated swap method with the MemoryOrder parameter
    let oldValue = atomicUInt8.swap(20, memoryOrder: SeqCst)
    println("Previous value before deprecated swap: ${oldValue}")
    println("Current value after swap: ${atomicUInt8.load()}")
}
```

Execution Result:

```text
Initial value: 10
Previous value before deprecated swap: 10
Current value after swap: 20
```

## class Barrier

```cangjie
public class Barrier {
    public init(count: Int64)
}
```

Function: Provides functionality to coordinate multiple threads to reach a specific program point.

Threads that reach the program point first will block until all threads have reached the point, after which they will continue execution together.

### init(Int64)

```cangjie
public init(count: Int64)
```

Function: Creates a [Barrier](sync_package_classes.md#class-barrier) object.

Parameters:

- count: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The number of threads to coordinate.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if parameter [count](../../collection/collection_package_api/collection_package_function.md#func-counttiterablet) is negative.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a Barrier object to coordinate 3 threads
    let barrier = Barrier(3)
    println("Barrier instance created successfully, it needs to coordinate 3 threads")
}
```

Execution Result:

```text
Barrier instance created successfully, it needs to coordinate 3 threads
```

### func wait(Duration)

```cangjie
public func wait(timeout!: Duration = Duration.Max): Unit
```

Function: A thread enters the [Barrier](sync_package_classes.md#class-barrier) wait point.

If the total number of `wait` calls (i.e., the number of threads that have entered the wait point) equals the initial value, all waiting threads are awakened. If the number of `wait` calls is still less than the initial value, the current thread blocks until awakened or the wait time exceeds `timeout`. If the number of `wait` calls exceeds the initial value, the thread continues execution.

Parameters:

- timeout!: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The maximum duration to block, with a default value of [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max).

Example:

<!-- run -->
```cangjie
import std.sync.*
import std.collection.*

main(): Unit {
    // Create a Barrier object to coordinate 3 threads
    let barrier = Barrier(3)
    let list = ArrayList<Future<Unit>>()

    // Create 3 threads
    for (i in 0..3) {
        let fut = spawn {
            println("Thread started: thread ${i}")
            sleep(100 * Duration.millisecond) // Simulate some work
            println("Thread reached the barrier: thread ${i}")
            barrier.wait() // Wait for all threads to reach the barrier point
            println("Thread continuing: thread ${i}")
        }
        list.add(fut)
    }

    // Wait for all threads to complete
    for (f in list) {
        f.get()
    }

    println("All threads completed")
}
```

Possible output:

```text
Thread started: thread 2
Thread started: thread 0
Thread started: thread 1
Thread reached the barrier: thread 1
Thread reached the barrier: thread 0
Thread reached the barrier: thread 2
Thread continuing: thread 2
Thread continuing: thread 1
Thread continuing: thread 0
All threads completed
```

## class Monitor <sup>(deprecated)</sup>

```cangjie
public class Monitor <: ReentrantMutex {
    public init()
}
```

Function: Provides functionality for threads to block and wait for signals from other threads to resume execution.

This is a synchronization mechanism using shared variables. When some threads are suspended waiting for a condition on a shared variable to be met, other threads modify the shared variable to satisfy the condition and then perform a wake-up operation. This allows the suspended threads to resume execution when awakened.

> **Note:**
>
> This class will be deprecated in future versions. Use [Condition](./sync_package_interfaces.md#interface-condition) instead.

Parent Type:

- [ReentrantMutex <sup>(deprecated)</sup>](#class-reentrantmutex-deprecated)

### init()

```cangjie
public init()
```

Function: Creates a [Monitor <sup>(deprecated)</sup>](sync_package_classes.md#class-monitor-deprecated) object using the default constructor.

Example:

<!-- run -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a Monitor object
    let monitor = Monitor()
}
```

### func notify()

```cangjie
public func notify(): Unit
```

Function: Wakes up one thread waiting on this `Monitor`.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the mutex.

Example:

<!-- verify -->
```cangjie
import std.sync.*
import std.time.*
import std.collection.*

var mon = Monitor()
var flag: Bool = true

main(): Int64 {
    let fut = spawn {
        mon.lock()
        while (flag) {
            println("New thread: before wait")
            mon.wait()
            println("New thread: after wait")
        }
        mon.unlock()
    }

    /* Sleep for 10 milliseconds to ensure the new thread can execute */
    sleep(10 * Duration.millisecond)

    mon.lock()
    println("Main thread: set flag")
    flag = false
    mon.unlock()

    println("Main thread: notify")
    mon.lock()
    mon.notify() // Wake up one waiting thread
    mon.unlock()

    /* Wait for the new thread to complete */
    fut.get()
    return 0
}
```

Execution Result:

```text
New thread: before wait
Main thread: set flag
Main thread: notify
New thread: after wait
```

### func notifyAll()

```cangjie
public func notifyAll(): Unit
```

Function: Wakes up all threads waiting on this `Monitor`.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the mutex.

Example:

<!-- run -->
```cangjie
import std.sync.*

var mon = Monitor()
var flag: Bool = true

main(): Int64 {
    // Create two waiting threads
    let fut1 = spawn {
        mon.lock()
        while (flag) {
            println("before wait: Thread 1")
            mon.wait()
            println("after wait: Thread 1")
        }
        mon.unlock()
    }

    let fut2 = spawn {
        mon.lock()
        while (flag) {
            println("before wait: Thread 2")
            mon.wait()
            println("after wait: Thread 2")
        }
        mon.unlock()
    }

    /* Sleep for 10 milliseconds to ensure the new thread can execute */
    sleep(10 * Duration.millisecond)

    mon.lock()
    println("Main thread: set flag")
    flag = false
    mon.unlock()

    println("Main thread: notifyAll")
    mon.lock()
    mon.notifyAll() // Wake up all waiting threads
    mon.unlock()

    /* Wait for the new thread to complete */
    fut1.get()
    fut2.get()
    return 0
}
```

Possible output:

```text
before wait: Thread 1
before wait: Thread 2
Main thread: set flag
Main thread: notifyAll
after wait: Thread 2
after wait: Thread 1
```

### func wait(Duration)

```cangjie
public func wait(timeout!: Duration = Duration.Max): Bool
```

Function: Suspends the current thread until the corresponding `notify` function is called or the suspension time exceeds `timeout`.

> **Note:**
>
> The thread releases the corresponding mutex lock when entering the wait state and reacquires the mutex lock upon being awakened.

Parameters:

- timeout!: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - Suspension duration, with a default value of [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max).

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the [Monitor <sup>(deprecated)</sup>](sync_package_classes.md#class-monitor-deprecated) is awakened by another thread; returns `false` if it times out.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if `timeout` is less than or equal to [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero).
- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the mutex.

Example:

<!-- verify -->
```cangjie
import std.sync.*

var mon = Monitor()
var flag: Bool = true

main(): Int64 {
    let fut = spawn {
        mon.lock()
        while (flag) {
            println("New thread: before wait")
            // Wait for at most 1 second
            let result = mon.wait(timeout: 1 * Duration.second)
            if (result) {
                println("New thread: awakened by notify")
            } else {
                println("New thread: timeout")
            }
        }
        mon.unlock()
    }

    /* Sleep for 10 milliseconds to ensure the new thread can execute */
    sleep(10 * Duration.millisecond)

    mon.lock()
    println("Main thread: set flag")
    flag = false
    mon.unlock()

    println("Main thread: notify")
    mon.lock()
    mon.notify() // Wake up the waiting thread
    mon.unlock()

    /* Wait for the new thread to complete */
    fut.get()
    return 0
}
```

Execution Result:

```text
New thread: before wait
Main thread: set flag
Main thread: notify
New thread: awakened by notify
```

## class MultiConditionMonitor <sup>(deprecated)</sup>

```cangjie
public class MultiConditionMonitor <: ReentrantMutex {
    public init()
}
```

Function: Provides the ability to bind multiple condition variables to the same mutex lock.

> **Note:**
>
> - Will be deprecated in future versions, use [Mutex](#class-mutex) instead.
> - This class should only be used when the [Monitor <sup>(deprecated)</sup>](sync_package_classes.md#class-monitor-deprecated) class is insufficient for implementing advanced concurrency algorithms.
> - Upon initialization, [MultiConditionMonitor <sup>(deprecated)</sup>](sync_package_classes.md#class-multiconditionmonitor-deprecated) has no associated condition variables.
> - Each call to `newCondition` creates a new wait queue associated with the current object and returns a [ConditionID <sup>(deprecated)</sup>](sync_package_structs.md#struct-conditionid-deprecated) type instance as a unique identifier.

Parent Types:

- [ReentrantMutex <sup>(deprecated)</sup>](#class-reentrantmutex-deprecated)

### init()

```cangjie
public init()
```

Function: Creates a [MultiConditionMonitor <sup>(deprecated)</sup>](sync_package_classes.md#class-multiconditionmonitor-deprecated) via the default constructor.

Example:

<!-- run -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a MultiConditionMonitor object
    let monitor = MultiConditionMonitor()
}
```

### func newCondition()

```cangjie
public func newCondition(): ConditionID
```

Function: Creates a [ConditionID <sup>(deprecated)</sup>](sync_package_structs.md#struct-conditionid-deprecated) associated with this [Monitor <sup>(deprecated)</sup>](sync_package_classes.md#class-monitor-deprecated), which can be used to implement "single mutex with multiple wait queues" concurrency primitives.

Returns:

- [ConditionID](sync_package_structs.md#struct-conditionid-deprecated) - A new [ConditionID <sup>(deprecated)</sup>](sync_package_structs.md#struct-conditionid-deprecated).

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the mutex.

Example:

<!-- run -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a MultiConditionMonitor object
    let monitor = MultiConditionMonitor()

    // Create a condition variable
    monitor.lock()
    let conditionID = monitor.newCondition()
    monitor.unlock()
}
```

### func notify(ConditionID)

```cangjie
public func notify(condID: ConditionID): Unit
```

Function: Wakes up threads waiting on the specified condition variable (if any).

Parameters:

- condID: [ConditionID](sync_package_structs.md#struct-conditionid-deprecated) - The condition variable.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the mutex, or if `condID` was not created by this [MultiConditionMonitor <sup>(deprecated)</sup>](sync_package_classes.md#class-multiconditionmonitor-deprecated) instance via the `newCondition` function.

Example:

<!-- verify -->
```cangjie
import std.sync.*

var monitor = MultiConditionMonitor()
var flag: Bool = true

main(): Int64 {
    // Create a condition variable
    monitor.lock()
    let conditionID = monitor.newCondition()
    monitor.unlock()

    let fut = spawn {
        monitor.lock()
        while (flag) {
            println("New thread: before wait")
            monitor.wait(conditionID)
            println("New thread: after wait")
        }
        monitor.unlock()
    }

    /* Sleep for 10 milliseconds to ensure the new thread can execute */
    sleep(10 * Duration.millisecond)

    monitor.lock()
    println("Main thread: set flag")
    flag = false
    monitor.unlock()

    println("Main thread: notify")
    monitor.lock()
    monitor.notify(conditionID) // Wake up one thread waiting on the specified condition variable
    monitor.unlock()

    /* Wait for the new thread to complete */
    fut.get()
    return 0
}
```

Execution Result:

```text
New thread: before wait
Main thread: set flag
Main thread: notify
New thread: after wait
```

### func notifyAll(ConditionID)

```cangjie
public func notifyAll(condID: ConditionID): Unit
```

Function: Wakes up all threads waiting on the specified condition variable (if any).

Parameters:

- condID: [ConditionID](sync_package_structs.md#struct-conditionid-deprecated) - The condition variable.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the mutex, or if `condID` was not created by this [MultiConditionMonitor <sup>(deprecated)</sup>](sync_package_classes.md#class-multiconditionmonitor-deprecated) instance via the `newCondition` function.

Example:

<!-- run -->
```cangjie
import std.sync.*

var monitor = MultiConditionMonitor()
var flag: Bool = true

main(): Int64 {
    // Create a condition variable
    monitor.lock()
    let conditionID = monitor.newCondition()
    monitor.unlock()

    // Create two waiting threads
    let fut1 = spawn {
        monitor.lock()
        while (flag) {
            println("before wait: Thread 1")
            monitor.wait(conditionID)
            println("after wait: Thread 1")
        }
        monitor.unlock()
    }

    let fut2 = spawn {
        monitor.lock()
        while (flag) {
            println("before wait: Thread 2")
            monitor.wait(conditionID)
            println("after wait: Thread 2")
        }
        monitor.unlock()
    }

    /* Sleep for 10 milliseconds to ensure the new thread can execute */
    sleep(10 * Duration.millisecond)

    monitor.lock()
    println("Main thread: set flag")
    flag = false
    monitor.unlock()

    println("Main thread: notifyAll")
    monitor.lock()
    monitor.notifyAll(conditionID) // Wake up all threads waiting on the specified condition variable
    monitor.unlock()

    /* Wait for the new thread to complete */
    fut1.get()
    fut2.get()
    return 0
}
```

Possible output:

```text
before wait: Thread 2
before wait: Thread 1
Main thread: set flag
Main thread: notifyAll
after wait: Thread 1
after wait: Thread 2
```

### func wait(ConditionID, Duration)

```cangjie
public func wait(condID: ConditionID, timeout!: Duration = Duration.Max): Bool
```

Function: Suspends the current thread until the corresponding `notify` function is called.

> **Note:**
>
> The thread releases the associated mutex lock when entering the wait state and reacquires it upon being awakened.

Parameters:

- condID: [ConditionID](sync_package_structs.md#struct-conditionid-deprecated) - The condition variable.
- timeout!: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The suspension duration, with a default value of [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max).

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the [Monitor <sup>(deprecated)</sup>](sync_package_classes.md#class-monitor-deprecated) specified condition variable is awakened by another thread; returns `false` if the operation times out.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the mutex, or `condID` was not created by this [MultiConditionMonitor <sup>(deprecated)</sup>](sync_package_classes.md#class-multiconditionmonitor-deprecated) instance via the `newCondition` function.
- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if `timeout` is less than or equal to [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero).

Example:

<!-- verify -->
```cangjie
import std.sync.*

var monitor = MultiConditionMonitor()
var flag: Bool = true

main(): Int64 {
    // Create a condition variable
    monitor.lock()
    let conditionID = monitor.newCondition()
    monitor.unlock()

    let fut = spawn {
        monitor.lock()
        while (flag) {
            println("New thread: before wait")
            // Wait for at most 1 second
            let result = monitor.wait(conditionID, timeout: 1 * Duration.second)
            if (result) {
                println("New thread: awakened by notify")
            } else {
                println("New thread: timeout")
            }
        }
        monitor.unlock()
    }

    /* Sleep for 10 milliseconds to ensure the new thread can execute */
    sleep(10 * Duration.millisecond)

    monitor.lock()
    println("Main thread: set flag")
    flag = false
    monitor.unlock()

    println("Main thread: notify")
    monitor.lock()
    monitor.notify(conditionID) // Wake up one thread waiting on the specified condition variable
    monitor.unlock()

    /* Wait for the new thread to complete */
    fut.get()
    return 0
}
```

Execution Result:

```text
New thread: before wait
Main thread: set flag
Main thread: notify
New thread: awakened by notify
```

## class Mutex

```cangjie
public class Mutex <: UniqueLock {
    public init()
}
```

Function: Provides reentrant mutex lock functionality.

A reentrant mutex lock protects critical sections by ensuring that only one thread can execute the critical section code at any given time. When a thread attempts to acquire a lock held by another thread, it blocks until the lock is released. Reentrancy means a thread can acquire the same lock multiple times.

> **Note:**
>
> - The lock must be acquired before accessing shared data.
> - The lock must be released after processing shared data to allow other threads to acquire it.

Parent Types:

- [UniqueLock](./sync_package_interfaces.md#interface-uniquelock)

### init()

```cangjie
public init()
```

Function: Creates a reentrant mutex lock.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown when a system error occurs.

Example:

<!-- run -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a Mutex object
    let mutex = Mutex()
}
```

### func condition()

```cangjie
public func condition(): Condition
```

Function: Creates a [Condition](./sync_package_interfaces.md#interface-condition) associated with this [Mutex](#class-mutex).

Can be used to implement "single Lock with multiple wait queues" concurrency primitives.

Returns:

- [Condition](./sync_package_interfaces.md#interface-condition) - The created [Condition](./sync_package_interfaces.md#interface-condition) instance associated with this [Mutex](#class-mutex).

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the mutex.

Example:

<!-- run -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a Mutex object
    let mutex = Mutex()

    // Create a condition variable
    mutex.lock()
    let condition = mutex.condition()
    mutex.unlock()
}
```

### func lock()

```cangjie
public func lock(): Unit
```

Function: Locks the mutex. If the mutex is already locked, the thread blocks.

Example:

<!-- run -->
```cangjie
import std.sync.*
import std.collection.*

var mutex = Mutex()
var sharedData: Int32 = 0

main(): Int64 {
    let list = ArrayList<Future<Unit>>()

    // Create 3 threads to access shared data concurrently
    for (i in 0..3) {
        let fut = spawn {
            mutex.lock()
            // Critical section: access shared data
            sharedData = sharedData + 1
            println("sharedData = ${sharedData}, thread: ${i}")
            mutex.unlock()
        }
        list.add(fut)
    }

    // Wait for all threads to complete
    for (f in list) {
        f.get()
    }

    println("All threads completed, final sharedData = ${sharedData}")
    return 0
}
```

Possible output:

```text
sharedData = 1, thread: 2
sharedData = 2, thread: 1
sharedData = 3, thread: 0
All threads completed, final sharedData = 3
```

### func tryLock()

```cangjie
public func tryLock(): Bool
```

Function: Attempts to lock the mutex.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `false` if the mutex is already locked; otherwise, locks the mutex and returns `true`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

var mutex = Mutex()
var sharedData: Int32 = 0

main(): Int64 {
    // Lock the mutex first
    mutex.lock()
    println("Main thread locked the mutex")

    // Start a new thread to try locking the mutex
    let fut = spawn {
        // Try to lock the mutex (should fail because the main thread has locked it)
        let result = mutex.tryLock()
        if (result) {
            println("Child thread tryLock succeeded")
            sharedData = sharedData + 1
            mutex.unlock()
        } else {
            println("Child thread tryLock failed, the mutex is locked by another thread")
        }
    }

    // Wait for the child thread to complete
    fut.get()

    // The main thread unlocks the mutex
    mutex.unlock()
    println("Main thread unlocked the mutex")

    // Start another thread to try locking the mutex
    let fut2 = spawn {
        // Try to lock the mutex (should succeed because the main thread has unlocked it)
        let result = mutex.tryLock()
        if (result) {
            println("Second child thread tryLock succeeded")
            sharedData = sharedData + 1
            mutex.unlock()
        } else {
            println("Second child thread tryLock failed, the mutex is locked by another thread")
        }
    }

    // Wait for the second child thread to complete
    fut2.get()

    println("Final sharedData = ${sharedData}")
    return 0
}
```

Execution Result:

```text
Main thread locked the mutex
Child thread tryLock failed, the mutex is locked by another thread
Main thread unlocked the mutex
Second child thread tryLock succeeded
Final sharedData = 1
```

### func unlock()

```cangjie
public func unlock(): Unit
```

Function: Unlocks the mutex.

If the mutex has been locked N times recursively, this function must be called N times to fully unlock it. Once fully unlocked, if other threads are blocked on this lock, one of them will be awakened.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the mutex.

Example:

<!-- verify -->
```cangjie
import std.sync.*

var mutex = Mutex()
var sharedData: Int32 = 0

main(): Int64 {
    // Create two threads to demonstrate lock acquisition and release
    let fut1 = spawn {
        mutex.lock()
        println("Thread 1: lock acquired")

        // Simulate some work
        sharedData = sharedData + 1
        println("Thread 1: modified sharedData = ${sharedData}")

        // Release the lock
        mutex.unlock()
        println("Thread 1: lock released")
    }

    let fut2 = spawn {
        // Wait for a while to ensure thread 1 acquires the lock first
        sleep(10 * Duration.millisecond)

        mutex.lock()
        println("Thread 2: lock acquired")

        // Simulate some work
        sharedData = sharedData + 1
        println("Thread 2: modified sharedData = ${sharedData}")

        // Release the lock
        mutex.unlock()
        println("Thread 2: lock released")
    }

    // Wait for all threads to complete
    fut1.get()
    fut2.get()

    println("All threads completed, final sharedData = ${sharedData}")
    return 0
}
```

Execution Result:

```text
Thread 1: lock acquired
Thread 1: modified sharedData = 1
Thread 1: lock released
Thread 2: lock acquired
Thread 2: modified sharedData = 2
Thread 2: lock released
All threads completed, final sharedData = 2
```

## class ReadWriteLock

```cangjie
public class ReadWriteLock {
    public init(fair!: Bool = false)
}
```

Function: Provides reentrant read-write lock functionality.

The difference from a regular mutex lock is that a read-write lock carries two mutex locks: a "read lock" and a "write lock," allowing multiple threads to hold the read lock simultaneously.

Special properties of read-write locks:

- Write exclusivity: Only one thread can hold the write lock. When a thread holds the write lock, other threads attempting to acquire any lock (read or write) will block.
- Read concurrency: Multiple threads can hold the read lock simultaneously. When a thread holds the read lock, other threads can still acquire the read lock but will block when attempting to acquire the write lock.
- Reentrancy: A thread can acquire the same lock multiple times.
    - When a thread holds the write lock, it can continue to acquire the write lock or the read lock. The lock is fully released only when unlock operations match the lock operations.
    - When a thread holds the read lock, it can continue to acquire the read lock. The lock is fully released only when unlock operations match the lock operations. Note: Attempting to acquire the write lock while holding the read lock will throw an exception.
- Lock downgrade: A thread can transition from "holding the write lock" to "holding the read lock" by first acquiring the read lock and then releasing the write lock.
- Read-write fairness: Read-write locks support two modes: "fair" and "non-fair."
    - In non-fair mode, the order in which threads acquire locks is not guaranteed.A nonfair lock that is continuously contended may indefinitely postpone one or more reader or writer threads.
    - In fair mode, when a thread attempts to acquire the read lock (and does not already hold it), if the write lock is held or there are threads waiting for the write lock, the thread will block.
    - In fair mode, releasing the write lock prioritizes waking all waiting read threads, while releasing the read lock prioritizes waking one waiting write thread. The order in which multiple waiting write threads are awakened is not guaranteed.

### prop readLock

```cangjie
public prop readLock: Lock
```

Function: Gets the read lock.

Type: [Lock](./sync_package_interfaces.md#interface-lock)

Example:

<!-- run -->
```cangjie
import std.sync.*
import std.collection.*

var rwLock = ReadWriteLock()
var sharedData: Int32 = 0

main(): Int64 {
    let list = ArrayList<Future<Unit>>()

    // Create multiple reader threads to read shared data concurrently
    for (i in 0..3) {
        let fut = spawn {
            // Acquire the read lock
            let readLock = rwLock.readLock
            readLock.lock()

            // Read shared data (read operation)
            println("Read sharedData = ${sharedData}, thread: ${i}")

            // Simulate a read operation taking some time; multiple threads perform read operations concurrently without conflict
            sleep(2 * Duration.second)

            readLock.unlock()
        }
        list.add(fut)
    }

    // Wait for all reader threads to complete
    for (f in list) {
        f.get()
    }

    println("All reader threads completed")
    return 0
}
```

Possible output:

```text
Read sharedData = 0, thread: 2
Read sharedData = 0, thread: 0
Read sharedData = 0, thread: 1
All reader threads completed
```

### prop writeLock

```cangjie
public prop writeLock: UniqueLock
```

Function: Gets the write lock.

Type: [UniqueLock](./sync_package_interfaces.md#interface-uniquelock)

Example:

<!-- run -->
```cangjie
import std.sync.*
import std.collection.*

var rwLock = ReadWriteLock()
var sharedData: Int32 = 0

main(): Int64 {
    let list = ArrayList<Future<Unit>>()

    // Create multiple writer threads to write shared data concurrently
    for (i in 0..3) {
        let fut = spawn {
            // Acquire the write lock
            let writeLock = rwLock.writeLock
            writeLock.lock()

            // Write shared data (write operation)
            sharedData++
            println("After write, sharedData = ${sharedData}, thread: ${i}")

            // Simulate a write operation taking some time; note that a later write can start only after the previous write completes
            sleep(1 * Duration.second)

            writeLock.unlock()
        }
        list.add(fut)
    }

    // Wait for all reader threads to complete
    for (f in list) {
        f.get()
    }

    println("All writer threads completed")
    return 0
}
```

Possible output:

```text
After write, sharedData = 1, thread: 2
After write, sharedData = 2, thread: 1
After write, sharedData = 3, thread: 0
All writer threads completed
```

### init(Bool)

```cangjie
public init(fair!: Bool = false)
```

Function: Constructs a read-write lock.

Parameters:

- fair!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Whether the read-write lock is in fair mode. Defaults to `false` (non-fair mode).

Example:

<!-- run -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a non-fair-mode ReadWriteLock object
    let rwLock1 = ReadWriteLock()

    // Create a fair-mode ReadWriteLock object
    let rwLock2 = ReadWriteLock(fair: true)
}
```

### func isFair()

```cangjie
public func isFair(): Bool
```

Function: Checks whether the read-write lock is in "fair" mode.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - `true` indicates fair mode; otherwise, indicates non-fair mode.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a non-fair-mode ReadWriteLock object
    let rwLock1 = ReadWriteLock()
    println("Is rwLock1 fair mode: ${rwLock1.isFair()}")

    // Create a fair-mode ReadWriteLock object
    let rwLock2 = ReadWriteLock(fair: true)
    println("Is rwLock2 fair mode: ${rwLock2.isFair()}")
}
```

Execution Result:

```text
Is rwLock1 fair mode: false
Is rwLock2 fair mode: true
```

## class ReentrantMutex <sup>(deprecated)</sup>

```cangjie
public open class ReentrantMutex <: Lock {
    public init()
}
```

Function: Provides reentrant lock functionality.

A reentrant mutex lock protects critical sections by ensuring that only one thread can execute the critical section code at any given time. When a thread attempts to acquire a lock held by another thread, it blocks until the lock is released. Reentrancy means a thread can acquire the same lock multiple times.

> **Note:**
>
> - Will be deprecated in future versions, use [Mutex](#class-mutex) instead.
> - [ReentrantMutex <sup>(deprecated)</sup>](sync_package_classes.md#class-reentrantmutex-deprecated) is a built-in mutex lock, and developers must ensure they do not inherit from it.
> - The lock must be acquired before accessing shared data.
> - The lock must be released after processing shared data to allow other threads to acquire it.

Parent Types:

- [Lock](sync_package_interfaces.md#interface-lock)

### init()

```cangjie
public init()
```

Function: Creates a reentrant mutex lock.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown when a system error occurs.

Example:

<!-- run -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a reentrant mutex
    let reentrantMutex = ReentrantMutex()
}
```

### func lock()

```cangjie
public open func lock(): Unit
```

Function: Locks the mutex. If the mutex is already locked, the thread blocks.

Example:

<!-- verify -->
```cangjie
import std.sync.*

var reentrantMutex = ReentrantMutex()
var sharedData: Int32 = 0

main(): Int64 {
    // Create two threads to demonstrate lock acquisition and release
    let fut1 = spawn {
        reentrantMutex.lock()
        println("Thread 1: lock acquired")

        // Simulate some work
        sharedData = sharedData + 1
        println("Thread 1: modified sharedData = ${sharedData}")

        // Release the lock
        reentrantMutex.unlock()
        println("Thread 1: lock released")
    }

    let fut2 = spawn {
        // Wait for a while to ensure thread 1 acquires the lock first
        sleep(10 * Duration.millisecond)

        reentrantMutex.lock()
        println("Thread 2: lock acquired")

        // Simulate some work
        sharedData = sharedData + 1
        println("Thread 2: modified sharedData = ${sharedData}")

        // Release the lock
        reentrantMutex.unlock()
        println("Thread 2: lock released")
    }

    // Wait for all threads to complete
    fut1.get()
    fut2.get()

    println("All threads completed, final sharedData = ${sharedData}")
    return 0
}
```

Execution Result:

```text
Thread 1: lock acquired
Thread 1: modified sharedData = 1
Thread 1: lock released
Thread 2: lock acquired
Thread 2: modified sharedData = 2
Thread 2: lock released
All threads completed, final sharedData = 2
```

### func tryLock()

```cangjie
public open func tryLock(): Bool
```

Function: Attempts to lock the mutex.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `false` if the mutex is already locked; otherwise, locks the mutex and returns `true`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

var reentrantMutex = ReentrantMutex()
var sharedData: Int32 = 0

main(): Int64 {
    // Acquire the lock first
    reentrantMutex.lock()
    println("Main thread: lock acquired")

    // Create a thread that tries to acquire a lock already held
    let fut = spawn {
        // Try to acquire the lock (should fail)
        let result = reentrantMutex.tryLock()
        if (result) {
            println("Child thread: lock acquired successfully")
            sharedData = sharedData + 1
            reentrantMutex.unlock()
        } else {
            println("Child thread: failed to acquire lock, the lock is already held")
        }
    }

    // Wait for a while to let the child thread execute
    sleep(10 * Duration.millisecond)

    // Release the lock
    reentrantMutex.unlock()
    println("Main thread: lock released")

    // Try to acquire the lock again (should succeed)
    let result = reentrantMutex.tryLock()
    if (result) {
        println("Main thread: acquired the lock again")
        sharedData = sharedData + 1
        reentrantMutex.unlock()
    } else {
        println("Main thread: failed to acquire the lock again")
    }

    // Wait for the child thread to complete
    fut.get()

    println("All threads completed, final sharedData = ${sharedData}")
    return 0
}
```

Execution Result:

```text
Main thread: lock acquired
Child thread: failed to acquire lock, the lock is already held
Main thread: lock released
Main thread: acquired the lock again
All threads completed, final sharedData = 1
```

### func unlock()

```cangjie
public open func unlock(): Unit
```

Function: Unlocks the mutex.

If the mutex has been locked N times recursively, this function must be called N times to fully unlock it. Once fully unlocked, if other threads are blocked on this lock, one of them will be awakened.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the mutex.

Example:

<!-- verify -->
```cangjie
import std.sync.*

var reentrantMutex = ReentrantMutex()
var sharedData: Int32 = 0

main(): Int64 {
    // Create two threads to demonstrate lock acquisition and release
    let fut1 = spawn {
        reentrantMutex.lock()
        println("Thread 1: lock acquired")

        // Simulate some work
        sharedData = sharedData + 1
        println("Thread 1: modified sharedData = ${sharedData}")

        // Release the lock
        reentrantMutex.unlock()
        println("Thread 1: lock released")
    }

    let fut2 = spawn {
        // Wait for a while to ensure thread 1 acquires the lock first
        sleep(10 * Duration.millisecond)

        reentrantMutex.lock()
        println("Thread 2: lock acquired")

        // Simulate some work
        sharedData = sharedData + 1
        println("Thread 2: modified sharedData = ${sharedData}")

        // Release the lock
        reentrantMutex.unlock()
        println("Thread 2: lock released")
    }

    // Wait for all threads to complete
    fut1.get()
    fut2.get()

    println("All threads completed, final sharedData = ${sharedData}")
    return 0
}
```

Execution Result:

```text
Thread 1: lock acquired
Thread 1: modified sharedData = 1
Thread 1: lock released
Thread 2: lock acquired
Thread 2: modified sharedData = 2
Thread 2: lock released
All threads completed, final sharedData = 2
```

## class ReentrantReadMutex <sup>(deprecated)</sup>

```cangjie
public class ReentrantReadMutex <: ReentrantMutex
```

Function: Provides the read lock type for reentrant read-write locks.

> **Note:**
>
> Will be deprecated in future versions, use [Lock](./sync_package_interfaces.md#interface-lock) instead.

Parent Types:

- [ReentrantMutex <sup>(deprecated)</sup>](#class-reentrantmutex-deprecated)

### func lock()

```cangjie
public func lock(): Unit
```

Function: Acquires the read lock.

> **Note:**
>
> - In fair mode, if no other thread holds or is waiting for the write lock, or if the current thread already holds the read lock, the read lock is acquired immediately; otherwise, the thread blocks.
> - In non-fair mode, if no other thread holds or is waiting for the write lock, the read lock is acquired immediately; if another thread holds the write lock, the thread blocks; otherwise, whether the thread can acquire the read lock immediately is not guaranteed.
> - Multiple threads can hold the read lock simultaneously, and a thread can acquire the read lock multiple times; a thread holding the write lock can still acquire the read lock.

Example:

<!-- run -->
```cangjie
import std.sync.*
import std.collection.*

// Note: ReentrantReadWriteMutex is deprecated
var readLock = ReentrantReadWriteMutex().readMutex
var sharedData: Int32 = 0

main(): Int64 {
    // Create multiple reader threads to demonstrate read lock concurrency
    let list = ArrayList<Future<Unit>>()

    for (i in 0..3) {
        let fut = spawn {
            readLock.lock()
            println("Read sharedData = ${sharedData}, thread: ${i} acquired read lock")

            // Simulate a read operation taking some time
            sleep(10 * Duration.millisecond)

            // Release the read lock
            readLock.unlock()
            println("Release read lock, thread: ${i}")
        }
        list.add(fut)
    }

    // Wait for all reader threads to complete
    for (f in list) {
        f.get()
    }

    println("All reader threads completed, final sharedData = ${sharedData}")
    return 0
}
```

Possible output:

```text
Read sharedData = 0, thread: 2 acquired read lock
Read sharedData = 0, thread: 0 acquired read lock
Read sharedData = 0, thread: 1 acquired read lock
Release read lock, thread: 2
Release read lock, thread: 1
Release read lock, thread: 0
All reader threads completed, final sharedData = 0
```

### func tryLock()

```cangjie
public func tryLock(): Bool
```

Function: Attempts to acquire the read lock. This method does not follow fair mode when acquiring the read lock.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the read lock is acquired successfully; otherwise, returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

// Note: ReentrantReadWriteMutex is deprecated
var readLock = ReentrantReadWriteMutex().readMutex
var sharedData: Int32 = 0

main(): Int64 {
    // Lock the mutex first
    readLock.lock()
    println("Main thread locked the mutex")

    // Start a new thread to try locking the mutex
    let fut = spawn {
        // Try to lock the mutex (should fail because the main thread holds it, but it succeeds here due to read lock semantics)
        let result = readLock.tryLock()
        if (result) {
            println("Child thread tryLock succeeded")
            sharedData = sharedData + 1
            readLock.unlock()
        } else {
            println("Child thread tryLock failed, the mutex is locked by another thread")
        }
    }

    // Wait for the child thread to complete
    fut.get()

    // The main thread unlocks the mutex
    readLock.unlock()
    println("Main thread unlocked the mutex")

    // Start another thread to try locking the mutex
    let fut2 = spawn {
        // Try to lock the mutex (should succeed because the main thread has unlocked it)
        let result = readLock.tryLock()
        if (result) {
            println("Second child thread tryLock succeeded")
            sharedData = sharedData + 1
            readLock.unlock()
        } else {
            println("Second child thread tryLock failed, the mutex is locked by another thread")
        }
    }

    // Wait for the second child thread to complete
    fut2.get()

    println("Final sharedData = ${sharedData}")
    return 0
}
```

Execution Result:

```text
Main thread locked the mutex
Child thread tryLock succeeded
Main thread unlocked the mutex
Second child thread tryLock succeeded
Final sharedData = 2
```

### func unlock()

```cangjie
public func unlock(): Unit
```

Function: Releases the read lock. If a thread has acquired the read lock multiple times, the lock is only released when the number of unlock operations matches the number of lock operations. If the read lock is released and there are threads waiting for the write lock, one of them is awakened.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the read lock.

Example:

<!-- verify -->
```cangjie
import std.sync.*

// Note: ReentrantReadWriteMutex is deprecated
var readLock = ReentrantReadWriteMutex().readMutex
var sharedData: Int32 = 0

main(): Int64 {
    // Lock the mutex first
    readLock.lock()
    println("Main thread locked the mutex")

    // Start a new thread to try locking the mutex
    let fut = spawn {
        // Try to lock the mutex (should fail because the main thread has locked it)
        let result = readLock.tryLock()
        if (result) {
            println("Child thread tryLock succeeded")
            sharedData = sharedData + 1
            readLock.unlock()
        } else {
            println("Child thread tryLock failed, the mutex is locked by another thread")
        }
    }

    // Wait for the child thread to complete
    fut.get()

    // The main thread unlocks the mutex
    readLock.unlock()
    println("Main thread unlocked the mutex")

    // Start another thread to try locking the mutex
    let fut2 = spawn {
        // Try to lock the mutex (should succeed because the main thread has unlocked it)
        let result = readLock.tryLock()
        if (result) {
            println("Second child thread tryLock succeeded")
            sharedData = sharedData + 1
            readLock.unlock()
        } else {
            println("Second child thread tryLock failed, the mutex is locked by another thread")
        }
    }

    // Wait for the second child thread to complete
    fut2.get()

    println("Final sharedData = ${sharedData}")
    return 0
}
```

Execution Result:

```text
Main thread locked the mutex
Child thread tryLock succeeded
Main thread unlocked the mutex
Second child thread tryLock succeeded
Final sharedData = 2
```

## class ReentrantReadWriteMutex <sup>(deprecated)</sup>

```cangjie
public class ReentrantReadWriteMutex {
    public init(mode!: ReadWriteMutexMode = ReadWriteMutexMode.Unfair)
}
```

Function: Provides reentrant read-write lock functionality.

The difference from a regular mutex lock is that a read-write lock carries two mutex locks: a "read lock" and a "write lock," allowing multiple threads to hold the read lock simultaneously.

> **Note:**
>
> Will be deprecated in future versions, use [ReadWriteLock](#class-readwritelock) instead.

Special properties of read-write locks:

- Write exclusivity: Only one thread can hold the write lock. When a thread holds the write lock, other threads attempting to acquire any lock (read or write) will block.
- Read concurrency: Multiple threads can hold the read lock simultaneously. When a thread holds the read lock, other threads can still acquire the read lock but will block when attempting to acquire the write lock.
- Reentrancy: A thread can acquire the same lock multiple times.
    - When a thread holds the write lock, it can continue to acquire the write lock or the read lock. The lock is fully released only when unlock operations match the lock operations.
    - When a thread holds the read lock, it can continue to acquire the read lock. The lock is fully released only when unlock operations match the lock operations. Note: Attempting to acquire the write lock while holding the read lock will throw an exception.
- Lock downgrade: A thread can transition from "holding the write lock" to "holding the read lock" by first acquiring the read lock and then releasing the write lock.
- Read-write fairness: Read-write locks support two modes: "fair" and "non-fair."
    - In non-fair mode, the order in which threads acquire locks is not guaranteed.A nonfair lock that is continuously contended may indefinitely postpone one or more reader or writer threads.
    - In fair mode, when a thread attempts to acquire the read lock (and does not already hold it), if the write lock is held or there are threads waiting for the write lock, the thread will block.
    - In fair mode, releasing the write lock prioritizes waking all waiting read threads, while releasing the read lock prioritizes waking one waiting write thread. The order in which multiple waiting write threads are awakened is not guaranteed.

### prop readMutex

```cangjie
public prop readMutex: ReentrantReadMutex
```

Function: Gets the read lock.

Type: [ReentrantReadMutex <sup>(deprecated)</sup>](sync_package_classes.md#class-reentrantreadmutex-deprecated)

Example:

<!-- run -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a ReentrantReadWriteMutex object
    var rwMutex = ReentrantReadWriteMutex()

    // Acquire the read lock
    let readMutex = rwMutex.readMutex
}
```

### prop writeMutex

```cangjie
public prop writeMutex: ReentrantWriteMutex
```

Function: Gets the write lock.

Type: [ReentrantWriteMutex <sup>(deprecated)</sup>](sync_package_classes.md#class-reentrantwritemutex-deprecated)

Example:

<!-- run -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a ReentrantReadWriteMutex object
    var rwMutex = ReentrantReadWriteMutex()

    // Acquire the write lock
    let writeMutex = rwMutex.writeMutex
}
```

### init(ReadWriteMutexMode)

```cangjie
public init(mode!: ReadWriteMutexMode = ReadWriteMutexMode.Unfair)
```

Function: Constructs a read-write lock.

Parameters:

- mode!: [ReadWriteMutexMode <sup>(deprecated)</sup>](sync_package_enums.md#enum-readwritemutexmode-deprecated) - Read-write lock mode, default value is `Unfair`, which constructs an "unfair" read-write lock.

Example:

<!-- run -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a non-fair-mode ReentrantReadWriteMutex object
    var rwMutex1 = ReentrantReadWriteMutex()

    // Create a fair-mode ReentrantReadWriteMutex object
    var rwMutex2 = ReentrantReadWriteMutex(mode: ReadWriteMutexMode.Fair)
}
```

## class ReentrantWriteMutex <sup>(deprecated)</sup>

```cangjie
public class ReentrantWriteMutex <: ReentrantMutex
```

Function: Provides the write lock type in a reentrant read-write lock.

> **Note:**
>
> This will be deprecated in future versions. Use [UniqueLock](./sync_package_interfaces.md#interface-uniquelock) instead.

Parent Types:

- [ReentrantMutex <sup>(deprecated)</sup>](#class-reentrantmutex-deprecated)

### func lock()

```cangjie
public func lock(): Unit
```

Function: Acquires the write lock. Only one thread can hold the write lock at a time, and the same thread can hold it multiple times. If another thread holds either a write lock or a read lock, the current thread will enter a waiting state.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread already holds a read lock.

Example:

<!-- run -->
```cangjie
import std.sync.*
import std.collection.*

// Note: ReentrantReadWriteMutex is deprecated
var writeLock = ReentrantReadWriteMutex().writeMutex
var sharedData: Int32 = 0

main(): Int64 {
    // Create multiple threads to demonstrate the concurrency of the write lock
    let list = ArrayList<Future<Unit>>()

    for (i in 0..3) {
        let fut = spawn {
            writeLock.lock()
            sharedData++
            println("sharedData = ${sharedData}, thread: ${i} acquired the write lock")

            // Simulate a read operation taking some time
            sleep(10 * Duration.millisecond)

            // Release the write lock
            writeLock.unlock()
            println("Release write lock, thread: ${i}")
        }
        list.add(fut)
    }

    // Wait for all writer threads to complete
    for (f in list) {
        f.get()
    }

    println("All write-lock threads completed, final sharedData = ${sharedData}")
    return 0
}
```

Possible output:

```text
sharedData = 1, thread: 2 acquired the write lock
Release write lock, thread: 2
sharedData = 2, thread: 1 acquired the write lock
Release write lock, thread: 1
sharedData = 3, thread: 0 acquired the write lock
Release write lock, thread: 0
All write-lock threads completed, final sharedData = 3
```

### func tryLock()

```cangjie
public func tryLock(): Bool
```

Function: Attempts to acquire the write lock. This method does not follow fair mode when acquiring the write lock.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the write lock is successfully acquired; otherwise, returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

// Note: ReentrantReadWriteMutex is deprecated
var writeLock = ReentrantReadWriteMutex().writeMutex
var sharedData: Int32 = 0

main(): Int64 {
    // Lock the mutex first
    writeLock.lock()
    println("Main thread locked the mutex")

    // Start a new thread to try locking the mutex
    let fut = spawn {
        // Try to lock the mutex (should fail because the main thread has locked it)
        let result = writeLock.tryLock()
        if (result) {
            println("Child thread tryLock succeeded")
            sharedData = sharedData + 1
            writeLock.unlock()
        } else {
            println("Child thread tryLock failed, the mutex is locked by another thread")
        }
    }

    // Wait for the child thread to complete
    fut.get()

    // The main thread unlocks the mutex
    writeLock.unlock()
    println("Main thread unlocked the mutex")

    // Start another thread to try locking the mutex
    let fut2 = spawn {
        // Try to lock the mutex (should succeed because the main thread has unlocked it)
        let result = writeLock.tryLock()
        if (result) {
            println("Second child thread tryLock succeeded")
            sharedData = sharedData + 1
            writeLock.unlock()
        } else {
            println("Second child thread tryLock failed, the mutex is locked by another thread")
        }
    }

    // Wait for the second child thread to complete
    fut2.get()

    println("Final sharedData = ${sharedData}")
    return 0
}
```

Execution Result:

```text
Main thread locked the mutex
Child thread tryLock failed, the mutex is locked by another thread
Main thread unlocked the mutex
Second child thread tryLock succeeded
Final sharedData = 1
```

### func unlock()

```cangjie
public func unlock(): Unit
```

Function: Releases the write lock.

> **Note:**
>
> - If a thread holds the read lock multiple times, the read lock is only released when the number of release operations matches the number of acquire operations. If the read lock is released and there are threads waiting for the write lock, one of them will be awakened.
> - In fair mode, if the write lock is released and there are threads waiting for the read lock, those waiting threads will be awakened first. If no threads are waiting for the read lock but there are threads waiting for the write lock, one of them will be awakened.
> - In non-fair mode, if the write lock is released, there is no guarantee whether waiting write-lock threads or read-lock threads will be awakened first; this is implementation-dependent.

Exceptions:

- [IllegalSynchronizationStateException](sync_package_exceptions.md#class-illegalsynchronizationstateexception) - Thrown if the current thread does not hold the write lock.

Example:

<!-- run -->
```cangjie
import std.sync.*
import std.collection.*

// Note: ReentrantReadWriteMutex is deprecated
var writeLock = ReentrantReadWriteMutex().writeMutex
var sharedData: Int32 = 0

main(): Int64 {
    // Create multiple threads to demonstrate the concurrency of the write lock
    let list = ArrayList<Future<Unit>>()

    for (i in 0..3) {
        let fut = spawn {
            writeLock.lock()
            sharedData++
            println("sharedData = ${sharedData}, thread: ${i} acquired the write lock")

            // Simulate a read operation taking some time
            sleep(10 * Duration.millisecond)

            // Release the write lock
            writeLock.unlock()
            println("Release write lock, thread: ${i}")
        }
        list.add(fut)
    }

    // Wait for all writer threads to complete
    for (f in list) {
        f.get()
    }

    println("All write-lock threads completed, final sharedData = ${sharedData}")
    return 0
}
```

Possible output:

```text
sharedData = 1, thread: 2 acquired the write lock
Release write lock, thread: 2
sharedData = 2, thread: 1 acquired the write lock
Release write lock, thread: 1
sharedData = 3, thread: 0 acquired the write lock
Release write lock, thread: 0
All write-lock threads completed, final sharedData = 3
```

## class Semaphore

```cangjie
public class Semaphore {
    public init(count: Int64)
}
```

Function: Provides semaphore-related functionality.

[Semaphore](sync_package_classes.md#class-semaphore) can be viewed as a [Monitor <sup>(deprecated)</sup>](sync_package_classes.md#class-monitor-deprecated) with a counter, commonly used to control the number of threads accessing shared resources concurrently.

### prop count

```cangjie
public prop count: Int64
```

Function: Returns the current value of the internal counter.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a semaphore with initial count 5
    var semaphore = Semaphore(5)

    // Get the current counter value
    let count = semaphore.count

    println("Semaphore created successfully, current count: ${count}")
}
```

Execution Result:

```text
Semaphore created successfully, current count: 5
```

### init(Int64)

```cangjie
public init(count: Int64)
```

Function: Creates a [Semaphore](sync_package_classes.md#class-semaphore) object and initializes the value of the internal counter.

Parameters:

- [count](../../collection/collection_package_api/collection_package_function.md#func-counttiterablet): [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The initial value of the counter, ranging from [0, [Int64](../../core/core_package_api/core_package_intrinsics.md#int64).Max].

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the parameter [count](../../collection/collection_package_api/collection_package_function.md#func-counttiterablet) is negative.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Unit {
    // Create a semaphore with initial count 5
    var semaphore = Semaphore(5)

    println("Semaphore created successfully, initial count: ${semaphore.count}")

    // Try to create a semaphore with initial count 0
    var semaphore2 = Semaphore(0)

    println("Semaphore created successfully, initial count: ${semaphore2.count}")
}
```

Execution Result:

```text
Semaphore created successfully, initial count: 5
Semaphore created successfully, initial count: 0
```

### func acquire(Int64)

```cangjie
public func acquire(amount!: Int64 = 1): Unit
```

Function: Acquires the specified value from the [Semaphore](sync_package_classes.md#class-semaphore) object.

If the current counter value is less than the requested amount, the current thread will be blocked until the required amount is available.

Parameters:

- amount!: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to acquire from the internal counter. Defaults to 1.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the parameter `amount` is negative or exceeds the initial value.

Example:

<!-- run -->
```cangjie
import std.sync.*
import std.collection.*

var semaphore = Semaphore(2) // Create a semaphore with initial count 2

main(): Int64 {
    let list = ArrayList<Future<Unit>>()

    // Create multiple threads to demonstrate semaphore acquisition and release
    for (i in 0..5) {
        let fut = spawn {
            println("Thread: ${i}, trying to acquire semaphore")
            semaphore.acquire() // Acquire the semaphore
            println("Thread: ${i}, acquired semaphore successfully, starting task")

            // Simulate executing a task
            sleep(10 * Duration.millisecond)

            println("Thread: ${i}, task completed, releasing semaphore")
            semaphore.release() // Release the semaphore
        }
        list.add(fut)
    }

    // Wait for all threads to complete
    for (f in list) {
        f.get()
    }

    println("All threads completed")
    return 0
}
```

Possible output:

```text
Thread: 4, trying to acquire semaphore
Thread: 4, acquired semaphore successfully, starting task
Thread: 0, trying to acquire semaphore
Thread: 0, acquired semaphore successfully, starting task
Thread: 1, trying to acquire semaphore
Thread: 3, trying to acquire semaphore
Thread: 2, trying to acquire semaphore
Thread: 4, task completed, releasing semaphore
Thread: 2, acquired semaphore successfully, starting task
Thread: 0, task completed, releasing semaphore
Thread: 1, acquired semaphore successfully, starting task
Thread: 2, task completed, releasing semaphore
Thread: 3, acquired semaphore successfully, starting task
Thread: 1, task completed, releasing semaphore
Thread: 3, task completed, releasing semaphore
All threads completed
```

### func release(Int64)

```cangjie
public func release(amount!: Int64 = 1): Unit
```

Function: Releases the specified value to the [Semaphore](sync_package_classes.md#class-semaphore) object.

If the internal counter, after incrementing by the released value, satisfies any threads blocked on the [Semaphore](sync_package_classes.md#class-semaphore) object, those threads will be awakened. The internal counter value will not exceed the initial value; if the incremented value would exceed the initial value, it will be set to the initial value. All operations before calling `release` happen before any operations after calling `acquire/tryAcquire`.

Parameters:

- amount!: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to release to the internal counter. Defaults to 1.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the parameter `amount` is negative or exceeds the initial value.
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - Thrown when the sum of the internal counter and `amount` exceeds the representable range of [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) (for example, calling this function when the counter has already reached [Int64](../../core/core_package_api/core_package_intrinsics.md#int64).Max). In this case the counter is not clamped to the initial value.

Example:

<!-- verify -->
```cangjie
import std.sync.*

var semaphore = Semaphore(1) // Create a semaphore with initial count 1

main(): Unit {
    println("Initial semaphore count: ${semaphore.count}")

    // Acquire the semaphore
    semaphore.acquire()
    println("Count after acquiring semaphore: ${semaphore.count}")

    // Release the semaphore
    semaphore.release()
    println("Count after releasing the semaphore: ${semaphore.count}")

    // Release the semaphore again (the count will not exceed the initial value)
    semaphore.release()
    println("Count after releasing the semaphore again: ${semaphore.count}")
}
```

Execution Result:

```text
Initial semaphore count: 1
Count after acquiring semaphore: 0
Count after releasing the semaphore: 1
Count after releasing the semaphore again: 1
```

### func tryAcquire(Int64)

```cangjie
public func tryAcquire(amount!: Int64 = 1): Bool
```

Function: Attempts to acquire the specified value from the [Semaphore](sync_package_classes.md#class-semaphore) object.

This method does not block the thread. If multiple threads concurrently attempt to acquire the value, the order of acquisition is not guaranteed.

Parameters:

- amount!: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The value to acquire from the internal counter. Defaults to 1.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `false` if the current counter value is less than the requested amount; otherwise, returns `true`.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the parameter `amount` is negative or exceeds the initial value.

Example:

<!-- verify -->
```cangjie
import std.sync.*

var semaphore = Semaphore(1) // Create a semaphore with initial count 1

main(): Unit {
    println("Initial semaphore count: ${semaphore.count}")

    // Try to acquire the semaphore (should succeed)
    let result1 = semaphore.tryAcquire()
    println("First tryAcquire result: ${result1}, count: ${semaphore.count}")

    // Try to acquire the semaphore again (should fail)
    let result2 = semaphore.tryAcquire()
    println("Second tryAcquire result: ${result2}, count: ${semaphore.count}")

    // Release the semaphore
    semaphore.release()
    println("Count after releasing the semaphore: ${semaphore.count}")

    // Try to acquire the semaphore again (should succeed)
    let result3 = semaphore.tryAcquire()
    println("Third tryAcquire result: ${result3}, count: ${semaphore.count}")
}
```

Execution Result:

```text
Initial semaphore count: 1
First tryAcquire result: true, count: 0
Second tryAcquire result: false, count: 0
Count after releasing the semaphore: 1
Third tryAcquire result: true, count: 0
```

## class SyncCounter

```cangjie
public class SyncCounter {
    public init(count: Int64)
}
```

Function: Provides countdown counter functionality.

Threads can wait for the counter to reach zero.

### prop count

```cangjie
public prop count: Int64
```

Function: Gets the current value of the counter.

Type: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64)

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Int64 {
    // Create a SyncCounter with initial value 10
    let counter = SyncCounter(10)
    println("Initial count: ${counter.count}")

    // Decrement the counter
    counter.dec()
    println("Count after decrement: ${counter.count}")

    return 0
}
```

Execution Result:

```text
Initial count: 10
Count after decrement: 9
```

### init(Int64)

```cangjie
public init(count: Int64)
```

Function: Creates a countdown counter.

Parameters:

- [count](../../collection/collection_package_api/collection_package_function.md#func-counttiterablet): [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The initial value of the countdown counter.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if the parameter [count](../../collection/collection_package_api/collection_package_function.md#func-counttiterablet) is negative.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Int64 {
    // Create a SyncCounter with initial value 5
    let counter = SyncCounter(5)
    println("Created SyncCounter, initial count: ${counter.count}")
    return 0
}
```

Execution Result:

```text
Created SyncCounter, initial count: 5
```

### func dec()

```cangjie
public func dec(): Unit
```

Function: Decrements the counter by one.

If the counter reaches zero, all waiting threads are awakened. If the counter is already zero, the value remains unchanged.

Example:

<!-- verify -->
```cangjie
import std.sync.*
import std.time.*

main(): Int64 {
    // Create a SyncCounter with initial value 2
    let counter = SyncCounter(2)
    println("Initial count: ${counter.count}")

    // Create a thread to decrement the counter
    let future = spawn {
        sleep(100 * Duration.millisecond) // Wait 100 milliseconds
        counter.dec()
        println("First decrement, current count: ${counter.count}")

        sleep(100 * Duration.millisecond) // Wait another 100 milliseconds
        counter.dec()
        println("Second decrement, current count: ${counter.count}")
        return 0
    }

    // The main thread waits for the counter to reach zero
    println("Waiting for the counter to reach zero...")
    counter.waitUntilZero()
    println("The counter has reached zero!")

    // Wait for the child thread to complete
    future.get()
    return 0
}
```

Execution Result:

```text
Initial count: 2
Waiting for the counter to reach zero...
First decrement, current count: 1
Second decrement, current count: 0
The counter has reached zero!
```

### func waitUntilZero(Duration)

```cangjie
public func waitUntilZero(timeout!: Duration = Duration.Max): Unit
```

Function: The current thread waits until the counter reaches zero or the waiting time exceeds `timeout`.

Parameters:

- timeout!: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The maximum duration to wait while blocked. Defaults to [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max).

Example:

<!-- verify -->
```cangjie
import std.sync.*
import std.time.*

main(): Int64 {
    // Create a SyncCounter with initial value 2
    let counter = SyncCounter(2)
    println("Initial count: ${counter.count}")

    // Create a thread to decrement the counter
    let future = spawn {
        sleep(100 * Duration.millisecond) // Wait 100 milliseconds
        counter.dec()
        println("First decrement, current count: ${counter.count}")

        sleep(100 * Duration.millisecond) // Wait another 100 milliseconds
        counter.dec()
        println("Second decrement, current count: ${counter.count}")
        return 0
    }

    // The main thread waits for the counter to reach zero
    println("Waiting for the counter to reach zero...")
    counter.waitUntilZero()
    println("The counter has reached zero!")

    // Wait for the child thread to complete
    future.get()
    return 0
}
```

Execution Result:

```text
Initial count: 2
Waiting for the counter to reach zero...
First decrement, current count: 1
Second decrement, current count: 0
The counter has reached zero!
```

## class Timer

```cangjie
public class Timer <: Equatable<Timer> & Hashable
```

Function: Provides timer functionality.

Used to execute a specified task once or multiple times at a specified time or after a specified interval.

> **Note:**
>
> - [Timer](sync_package_classes.md#class-timer) implicitly includes a `spawn` operation, meaning each [Timer](sync_package_classes.md#class-timer) creates a thread to execute the associated Task.
> - Each [Timer](sync_package_classes.md#class-timer) can only bind to one Task during initialization. After initialization, the associated Task cannot be reset.
> - The lifecycle of a [Timer](sync_package_classes.md#class-timer) ends only when the associated Task completes or the [Timer](sync_package_classes.md#class-timer) is actively canceled using the `cancel` interface. After that, it can be garbage collected by [GC](../../runtime/runtime_package_api/runtime_package_funcs.md#func-gcbool). In other words, a [Timer](sync_package_classes.md#class-timer) instance will not be garbage collected until its associated Task completes or it is actively canceled, ensuring the Task is executed normally.
> - When the system is busy, the Task's trigger time may be affected. [Timer](sync_package_classes.md#class-timer) does not guarantee that the Task will be triggered exactly on time. It ensures the Task is triggered no later than the current time.
> - [Timer](sync_package_classes.md#class-timer) does not actively catch exceptions thrown by the associated Task. If the Task throws an uncaught exception, the [Timer](sync_package_classes.md#class-timer) becomes invalid.
> - [Timer](sync_package_classes.md#class-timer) is typically categorized into one-shot timers and recurring timers. A one-shot timer executes its Task only once, while a recurring timer executes its Task at specified intervals until canceled or meeting the termination conditions specified during creation.

Parent Types:

- [Equatable](../../core/core_package_api/core_package_interfaces.md#interface-equatablet)\<[Timer](#class-timer)>
- [Hashable](../../core/core_package_api/core_package_interfaces.md#interface-hashable)

### static func after(Duration, () -> Option\<Duration>)

```cangjie
public static func after(delay: Duration, task: () -> Option<Duration>): Timer
```

Function: Initializes a [Timer](sync_package_classes.md#class-timer). The number of times the associated Task is scheduled depends on its return value. If the first trigger time is earlier than the current time, the Task will be executed immediately. If the Task returns [Option](../../core/core_package_api/core_package_enums.md#enum-optiont).None, the [Timer](sync_package_classes.md#class-timer) will become invalid and stop scheduling the Task. If the Task returns [Option](../../core/core_package_api/core_package_enums.md#enum-optiont).Some(v) and `v` is greater than [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero), the minimum interval before the next execution will be set to `v`. Otherwise, the Task will be scheduled again immediately.

Parameters:

- delay: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The time interval from now until the first execution of the Task.
- task: () ->[Option](../../core/core_package_api/core_package_enums.md#enum-optiont)\<[Duration](../../core/core_package_api/core_package_structs.md#struct-duration)> - The Task to be scheduled by this [Timer](sync_package_classes.md#class-timer).

Returns:

- [Timer](sync_package_classes.md#class-timer) - A [Timer](sync_package_classes.md#class-timer) instance.

Example:

<!-- run -->
```cangjie
import std.sync.*
import std.time.*

main(): Int64 {
    let startTime = MonoTime.now()
    println("Start creating timer...")

    // Use Timer.after to create a timer that first executes after 100 milliseconds
    // The task returns Some(200ms), meaning it repeats every 200 milliseconds
    let timer = Timer.after(
        100 * Duration.millisecond,
        {
            =>
                let elapsed = MonoTime.now() - startTime
                println("Timer triggered, elapsed: ${elapsed}")
                // Returning Some(200ms) means executing again after 200 milliseconds
                return Option.Some(200 * Duration.millisecond)
        }
    )

    // Wait for 1 second so the timer executes several times
    sleep(Duration.second)

    // Cancel the timer
    timer.cancel()
    println("Timer canceled")

    return 0
}
```

Execution Result:

```text
Start creating timer...
Timer triggered, elapsed: 100ms447us651ns
Timer triggered, elapsed: 302ms92us694ns
Timer triggered, elapsed: 503ms681us331ns
Timer triggered, elapsed: 707ms981us827ns
Timer triggered, elapsed: 911ms38us917ns
Timer canceled
```

### static func once(Duration, () -> Unit)

```cangjie
public static func once(delay: Duration, task: () -> Unit): Timer
```

Function: Sets and starts a one-shot timer task, returning the [Timer](sync_package_classes.md#class-timer) instance controlling this task.

Parameters:

- delay: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The time interval from now until the Task is executed. Valid range: [[Duration.Min](../../core/core_package_api/core_package_structs.md#static-const-min), [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max)]. If less than or equal to [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero), the Task will be executed immediately.
- task: () -> Unit - The task to be executed.

Returns:

- [Timer](sync_package_classes.md#class-timer) - The created instance.

Example:

<!-- run -->

```cangjie
import std.time.MonoTime
import std.sync.Timer

main() {
    let start = MonoTime.now()
    Timer.once(Duration.second, {
        => println("Tick at: ${MonoTime.now() - start}")
    })

    sleep(Duration.second * 2)
    0
}
```

Possible output:

```text
Tick at: 1s2ms74us551ns
```

### static func repeat(Duration, Duration, () -> Unit, CatchupStyle)

```cangjie
public static func repeat(delay: Duration, interval: Duration, task: () -> Unit, style!: CatchupStyle = Burst): Timer
```

Function: Sets and starts a recurring timer task, returning the [Timer](sync_package_classes.md#class-timer) instance controlling this task.

Parameters:

- delay: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The time interval from now until the first execution of the Task. Valid range: [[Duration.Min](../../core/core_package_api/core_package_structs.md#static-const-min), [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max)]. If less than or equal to [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero), the Task will be executed immediately. Passing an extremely small value (such as [Duration.Min](../../core/core_package_api/core_package_structs.md#static-const-min)) may cause internal time arithmetic to overflow; under the `Burst`/`Skip` strategies, the task runs only once and then the timer stops. Passing negative values is not recommended; the behavior is undefined.
- interval: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The interval between two Task executions. Valid range: ([Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero), [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max)]. Passing an interval close to [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max) may cause internal time arithmetic to overflow and throw an [ArithmeticException](../../core/core_package_api/core_package_exceptions.md#class-arithmeticexception), which terminates the timer scheduling thread and stops subsequent task execution; it is recommended to pass a reasonable finite interval.
- task: () -> Unit - The task to be executed.
- style!: [CatchupStyle](./sync_package_enums.md#enum-catchupstyle) - The catch-up strategy, defaulting to Burst. If the Task execution time is too long, subsequent executions may be delayed. Different strategies suit different scenarios. See [CatchupStyle](sync_package_enums.md#enum-catchupstyle) for details.

Returns:

- [Timer](sync_package_classes.md#class-timer) - The created instance.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown if `interval` is less than or equal to [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero).

Example:

<!-- run -->

```cangjie
import std.sync.Timer
import std.time.MonoTime

main() {
    let start = MonoTime.now()
    let timer = Timer.repeat(Duration.second, Duration.second, {
        => println("Tick at: ${MonoTime.now() - start}")
    })

    sleep(Duration.second * 5)
    timer.cancel()
    0
}
```

Possible output:

```text
Tick at: 1s2ms72us188ns
Tick at: 2s4ms185us160ns
Tick at: 3s6ms275us464ns
Tick at: 4s8ms18us399ns
```

### static func repeatDuring(Duration, Duration, Duration, () -> Unit, CatchupStyle)

```cangjie
public static func repeatDuring(period: Duration, delay: Duration, interval: Duration, task: () -> Unit, style!: CatchupStyle = Burst): Timer
```

Function: Sets and starts a recurring timer task with a maximum duration for the repetition period, returning the [Timer](sync_package_classes.md#class-timer) instance controlling this task.

Parameters:

- period: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The maximum duration for the repetition period, starting after the delay. Valid range: ([Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero), [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max)].
- delay: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The time interval from now until the first execution of the Task. Valid range: [Duration.Min, [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max)]. If less than or equal to [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero), the Task will be executed immediately. It is recommended to pass a non-negative value; passing a negative value shifts the repetition period window forward, which may cause the task to run only once immediately and then stop. The behavior is undefined.
- interval: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The interval between two Task executions. Valid range: ([Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero), [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max)]. Passing an interval close to [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max) may cause internal time arithmetic to overflow and throw an [ArithmeticException](../../core/core_package_api/core_package_exceptions.md#class-arithmeticexception), which terminates the timer scheduling thread and stops subsequent task execution; it is recommended to pass a reasonable finite interval.
- task: () -> Unit - The task to be executed.
- style!: [CatchupStyle](./sync_package_enums.md#enum-catchupstyle) - The catch-up strategy, defaulting to Burst. If the Task execution time is too long, subsequent executions may be delayed. Different strategies suit different scenarios. See [CatchupStyle](sync_package_enums.md#enum-catchupstyle) for details.

Returns:

- [Timer](sync_package_classes.md#class-timer) - The created instance.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when `period` is less than or equal to [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero) or `interval` is less than or equal to [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero).

Example:

<!-- run -->

```cangjie
import std.sync.Timer
import std.time.MonoTime

main() {
    let start = MonoTime.now()
    Timer.repeatDuring(Duration.second * 5, Duration.second, Duration.second, {
        => println("Tick at: ${MonoTime.now() - start}")
    })

    sleep(Duration.second * 7)
    0
}
```

Possible output:

```text
Tick at: 1s2ms372us626ns
Tick at: 2s4ms714us879ns
Tick at: 3s6ms769us623ns
Tick at: 4s8ms780us235ns
Tick at: 5s660us104ns
Tick at: 6s3ms257us508ns
```

### static func repeatTimes(Int64, Duration, Duration, () -> Unit, CatchupStyle)

```cangjie
public static func repeatTimes(count: Int64, delay: Duration, interval: Duration, task: () -> Unit, style!: CatchupStyle = Burst): Timer
```

Function: Sets up and starts a recurring timed task with a specified maximum execution count for the Task, returning a [Timer](sync_package_classes.md#class-timer) object instance that controls this task.

Parameters:

- count: [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The maximum number of times the Task will be executed. Valid range: (0, [Int64](../../core/core_package_api/core_package_intrinsics.md#int64).Max].
- delay: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The time interval from now until the Task is first executed. Valid range: [Duration.Min, [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max)]. If less than or equal to [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero), the Task will be executed immediately. Passing an extremely small value (such as Duration.Min) may cause internal time arithmetic to overflow; under the `Burst`/`Skip` strategies, the task runs only once and then the timer stops. Passing negative values is not recommended; the behavior is undefined.
- interval: [Duration](../../core/core_package_api/core_package_structs.md#struct-duration) - The time interval between two consecutive Task executions. Valid range: ([Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero), [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max)]. Passing an interval close to [Duration.Max](../../core/core_package_api/core_package_structs.md#static-const-max) may cause internal time arithmetic to overflow and throw an [ArithmeticException](../../core/core_package_api/core_package_exceptions.md#class-arithmeticexception), which terminates the timer scheduling thread and stops subsequent task execution; it is recommended to pass a reasonable finite interval.
- task: () -> Unit - The task to be executed on schedule.
- style!: [CatchupStyle](./sync_package_enums.md#enum-catchupstyle) - The catch-up strategy, defaulting to Burst. When Task execution takes too long, subsequent execution time points may be delayed. Different catch-up strategies suit different scenarios. For details, see [CatchupStyle](sync_package_enums.md#enum-catchupstyle) description.

Returns:

- [Timer](sync_package_classes.md#class-timer) - The generated object instance.

Exceptions:

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - Thrown when [count](../../collection/collection_package_api/collection_package_function.md#func-counttiterablet) <= 0 or interval is less than or equal to [Duration.Zero](../../core/core_package_api/core_package_structs.md#static-const-zero).

Example:

<!-- run -->

```cangjie
import std.sync.Timer
import std.time.MonoTime

main() {
    let start = MonoTime.now()
    Timer.repeatTimes(3, Duration.second, Duration.second, {
        => println("Tick at: ${MonoTime.now() - start}")
    })

    sleep(Duration.second * 4)
    0
}
```

Possible output:

```text
Tick at: 1s2ms855us251ns
Tick at: 2s5ms390us18ns
Tick at: 3s7ms935us552ns
```

### func cancel()

```cangjie
public func cancel(): Unit
```

Function: Cancels this [Timer](sync_package_classes.md#class-timer), and the associated Task will no longer be scheduled for execution.

If the associated Task is currently executing when this function is called, the current execution will not be interrupted. This function does not block the current thread. Calling this function multiple times is equivalent to calling it once.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Int64 {
    println("Creating a timer that executes after 3 seconds...")

    // Create a timer that executes after 3 seconds
    let timer = Timer.once(3 * Duration.second, {
        => println("The timer task executed! This should not happen because we will cancel it.")
    })

    println("Timer created, it will execute after 3 seconds")
    println("Wait 1 second then cancel the timer...")

    // Wait for 1 second
    sleep(1 * Duration.second)

    // Cancel the timer
    timer.cancel()
    println("Timer canceled")

    println("Wait another 3 seconds to verify the timer was indeed canceled...")
    sleep(3 * Duration.second)
    println("Program finished, the timer task did not execute.")

    return 0
}
```

Execution Result:

```text
Creating a timer that executes after 3 seconds...
Timer created, it will execute after 3 seconds
Wait 1 second then cancel the timer...
Timer canceled
Wait another 3 seconds to verify the timer was indeed canceled...
Program finished, the timer task did not execute.
```

### func hashCode()

```cangjie
public func hashCode(): Int64
```

Function: Gets the hash value of the [Timer](sync_package_classes.md#class-timer) object.

Returns:

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - The hash value of the object.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Int64 {
    // Create a timer
    let timer = Timer.once(Duration.second, {=>})

    // Get the hash value
    let hash = timer.hashCode()

    println("timer hash value: ${hash}")

    // Cancel the timer
    timer.cancel()

    return 0
}
```

Execution Result:

```text
timer hash value: 1
```

### operator func !=(Timer)

```cangjie
public operator func !=(other: Timer): Bool
```

Function: Determines whether the current [Timer](sync_package_classes.md#class-timer) and the [Timer](sync_package_classes.md#class-timer) specified by the parameter `other` are not the same instance.

Parameters:

- other: [Timer](#class-timer) - Another [Timer](#class-timer) object to compare.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the two [Timer](sync_package_classes.md#class-timer) instances are not the same, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Int64 {
    // Create two different timers
    let timer1 = Timer.once(Duration.second, {=>})
    let timer2 = Timer.once(Duration.second, {=>})

    // Check whether they are not the same instance
    if (timer1 != timer2) {
        println("timer1 and timer2 are not the same instance")
    } else {
        println("timer1 and timer2 are the same instance")
    }

    // Create a reference to timer1
    let timer3 = timer1

    // Check whether timer1 and timer3 are not the same instance
    if (timer1 != timer3) {
        println("timer1 and timer3 are not the same instance")
    } else {
        println("timer1 and timer3 are the same instance")
    }

    // Cancel the timer
    timer1.cancel()
    timer2.cancel()

    return 0
}
```

Execution Result:

```text
timer1 and timer2 are not the same instance
timer1 and timer3 are the same instance
```

### operator func ==(Timer)

```cangjie
public operator func ==(other: Timer): Bool
```

Function: Determines whether the current [Timer](sync_package_classes.md#class-timer) and the [Timer](sync_package_classes.md#class-timer) specified by the parameter `other` are the same instance.

Parameters:

- other: [Timer](#class-timer) - Another [Timer](#class-timer) object to compare.

Returns:

- [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - Returns `true` if the two [Timer](sync_package_classes.md#class-timer) instances are the same, otherwise returns `false`.

Example:

<!-- verify -->
```cangjie
import std.sync.*

main(): Int64 {
    // Create two different timers
    let timer1 = Timer.once(Duration.second, {=>})
    let timer2 = Timer.once(Duration.second, {=>})

    // Check whether they are the same instance
    if (timer1 == timer2) {
        println("timer1 and timer2 are the same instance")
    } else {
        println("timer1 and timer2 are not the same instance")
    }

    // Create a reference to timer1
    let timer3 = timer1

    // Check whether timer1 and timer3 are the same instance
    if (timer1 == timer3) {
        println("timer1 and timer3 are the same instance")
    } else {
        println("timer1 and timer3 are not the same instance")
    }

    // Cancel the timer
    timer1.cancel()
    timer2.cancel()

    return 0
}
```

Execution Result:

```text
timer1 and timer2 are not the same instance
timer1 and timer3 are the same instance
```
