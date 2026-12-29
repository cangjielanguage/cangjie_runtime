# 函数

## func sort\<T, K>(Array\<T>, (T) -> K, Bool, Bool) where K <: Comparable\<K>

```cangjie
public func sort<T, K>(data: Array<T>, key!: (T) -> K, stable!: Bool = false, descending!: Bool = false): Unit where K <: Comparable<K>
```

功能：对数组按照指定的键（键与键之间可比较）进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

用户需传入数组元素到键的映射函数。

> **注意：**
>
> 键映射函数的调用次数不作保证。键映射函数抛出的异常会传播给调用方；若异常在排序过程中抛出，排序结果未定义，元素可能丢失或重复。

键映射函数返回的键必须满足全序关系。**不支持**对包含 NaN 的浮点数组使用无法区分 NaN 的 `key`（如 `key` 对 NaN 返回 NaN）；此类用法下排序结果未定义，不保证排序后的元素次序。请先移除 NaN，或在 `key` 中显式将 NaN 映射为确定的极值，使键满足全序关系。

参数：

- data: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<T> - 需要排序的数组。
- key!: (T) -> K - 元素到键的映射函数。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照宽降序排序 */
    var arr = [Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)]
    sort<Rectangle, Int64>(
        arr,
        key: {
            r: Rectangle => return r.width
        },
        stable: true,
        descending: true
    )
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T, K>(ArrayList\<T>, (T) -> K, Bool, Bool) where K <: Comparable\<K>

```cangjie
public func sort<T, K>(data: ArrayList<T>, key!: (T) -> K, stable!: Bool = false, descending!: Bool = false): Unit where K <: Comparable<K>
```

功能：对 `ArrayList` 按照指定的键（键与键之间可比较）进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

用户需传入 `ArrayList` 元素到键的映射函数。

> **注意：**
>
> 键映射函数的调用次数不作保证。键映射函数抛出的异常会传播给调用方；若异常在排序过程中抛出，排序结果不会写回原列表，回调自身对列表的修改会保留。若键映射函数在排序过程中对同一 `ArrayList` 发生结构性修改（增删元素等使内部版本号递增的操作），排序完成后将抛出 [ConcurrentModificationException](../../collection/collection_package_api/collection_package_exception.md#class-concurrentmodificationexception) 异常，排序结果不会写回。

键映射函数返回的键必须满足全序关系。**不支持**对包含 NaN 的浮点数组使用无法区分 NaN 的 `key`（如 `key` 对 NaN 返回 NaN）；此类用法下排序结果未定义，不保证排序后的元素次序。请先移除 NaN，或在 `key` 中显式将 NaN 映射为确定的极值，使键满足全序关系。

参数：

- data: [ArrayList](../../collection/collection_package_api/collection_package_class.md#class-arraylistt)\<T> - 需要排序的 `ArrayList`。
- key!: (T) -> K - 元素到键的映射函数。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*
import std.collection.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照宽降序排序 */
    var arr = ArrayList<Rectangle>([Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)])
    sort<Rectangle, Int64>(
        arr,
        key: {
            r: Rectangle => return r.width
        },
        stable: true,
        descending: true
    )
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T, K>(List\<T>, (T) -> K, Bool, Bool) where K <: Comparable\<K>

```cangjie
public func sort<T, K>(data: List<T>, key!: (T) -> K, stable!: Bool = false, descending!: Bool = false): Unit where K <: Comparable<K>
```

功能：对 `List` 按照指定的键（键与键之间可比较）进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

用户需传入 `List` 元素到键的映射函数。

> **注意：**
>
> 键映射函数的调用次数不作保证。键映射函数抛出的异常会传播给调用方；异常抛出时本次排序不会修改原 `List`，其中元素保持不变。

键映射函数返回的键必须满足全序关系。**不支持**对包含 NaN 的浮点数组使用无法区分 NaN 的 `key`（如 `key` 对 NaN 返回 NaN）；此类用法下排序结果未定义，不保证排序后的元素次序。请先移除 NaN，或在 `key` 中显式将 NaN 映射为确定的极值，使键满足全序关系。

参数：

- data: [List](../../collection/collection_package_api/collection_package_interface.md#interface-listt)\<T> - 需要排序的 `List`。
- key!: (T) -> K - 元素到键的映射函数。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*
import std.collection.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照宽降序排序 */
    let arrayList = ArrayList<Rectangle>()
    arrayList.add(Rectangle(4, 8))
    arrayList.add(Rectangle(6, 7))
    arrayList.add(Rectangle(2, 6))
    sort<Rectangle, Int64>(
        arrayList,
        key: {
            r: Rectangle => return r.width
        },
        stable: true,
        descending: true
    )
    println(arrayList)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T>(Array\<T>, (T, T) -> Bool, Bool, Bool)

```cangjie
public func sort<T>(data: Array<T>, lessThan!: (T, T) -> Bool, stable!: Bool = false, descending!: Bool = false): Unit
```

功能：对数组按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

用户需传入自定义的比较函数 `lessThan`。如果 `lessThan` 的返回值为 `true`，排序后 `t1` 在 `t2` 前；如果 `lessThan` 的返回值为 `false`，又会分为两种情况，如果 `t1` 和 `t2` 不相等，排序后 `t1` 在 `t2` 后，如果相等，`t1` 与 `t2` 的前后位置关系与是否是稳定排序有关，稳定则较排序前保持不变，否则有可能发生改变。

比较函数必须满足全序关系：

- 反对称性：如果 `lessThan(a, b)` 为 `true`，则 `lessThan(b, a)` 必须为 `false`
- 传递性：如果 `lessThan(a, b)` 和 `lessThan(b, c)` 都为 `true`，则 `lessThan(a, c)` 必须为 `true`
- 一致性：多次调用 `lessThan(a, b)` 必须返回相同结果

违反上述要求可能导致未定义行为。

特别地，**不支持**对包含 NaN 的浮点数组使用对 NaN 返回 `Ordering.EQ` 或 `false` 的比较函数（例如直接使用 `Float64.compare` 作为比较函数，或比较函数/键映射对 NaN 返回相等）。此类用法下排序结果未定义，不保证排序后的元素次序；请改用不传入比较函数的浮点排序重载，或先移除 NaN / 在比较函数中显式定义 NaN 的值，使其满足全序关系。

> **注意：**
>
> 比较函数的调用顺序和次数不作保证。比较函数抛出的异常会传播给调用方；若异常在排序过程中抛出，排序结果未定义，元素可能丢失或重复。

参数：

- data: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<T> - 需要排序的数组。
- lessThan!: (T, T) ->[Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 传入的比较函数。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积降序排序 */
    var arr = [Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)]
    sort<Rectangle>(
        arr,
        lessThan: {
            r1: Rectangle, r2: Rectangle =>
                let r1Value: Int64 = r1.width * r1.height
                let r2Value: Int64 = r2.width * r2.height
                return r1Value < r2Value
        },
        stable: true,
        descending: true
    )
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T>(Array\<T>, (T, T) -> Ordering, Bool, Bool)

```cangjie
public func sort<T>(data: Array<T>, by!: (T, T) -> Ordering, stable!: Bool = false, descending!: Bool = false): Unit
```

功能：对数组按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

用户需传入自定义的比较函数 `by`。如果 `by` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).GT，排序后 `t1` 在 `t2` 后；如果 `by` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).LT，排序后 `t1` 在 `t2` 前；如果 `by` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).EQ，排序后 `t1` 与 `t2` 的位置与是否是稳定排序有关，稳定则较排序前保持不变，否则有可能发生改变。

比较函数必须满足全序关系：

- 反对称性：如果 `compare(a, b)` 为 `LT`，则 `compare(b, a)` 必须为 `GT`
- 传递性：如果 `compare(a, b)` 为 `LT` 且 `compare(b, c)` 为 `LT`，则 `compare(a, c)` 必须为 `LT`
- 一致性：多次调用 `compare(a, b)` 必须返回相同结果

违反上述要求可能导致未定义行为。

特别地，**不支持**对包含 NaN 的浮点数组使用对 NaN 返回 `Ordering.EQ` 或 `false` 的比较函数（例如直接使用 `Float64.compare` 作为比较函数，或比较函数/键映射对 NaN 返回相等）。此类用法下排序结果未定义，不保证排序后的元素次序；请改用不传入比较函数的浮点排序重载，或先移除 NaN / 在比较函数中显式定义 NaN 的值，使其满足全序关系。

> **注意：**
>
> 比较函数的调用顺序和次数不作保证。比较函数抛出的异常会传播给调用方；若异常在排序过程中抛出，排序结果未定义，元素可能丢失或重复。

参数：

- data: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<T> - 需要排序的数组。
- by!: (T, T) ->[Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering) - 传入的比较函数。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积降序排序 */
    var arr = [Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)]
    sort<Rectangle>(
        arr,
        by: {
            r1: Rectangle, r2: Rectangle =>
                let r1Value: Int64 = r1.width * r1.height
                let r2Value: Int64 = r2.width * r2.height
                if (r1Value > r2Value) {
                    return Ordering.GT
                } else if (r1Value == r2Value) {
                    return Ordering.EQ
                } else {
                    return Ordering.LT
                }
        },
        stable: true,
        descending: true
    )
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T>(Array\<T>, Bool, Bool) where T <: Comparable\<T>

```cangjie
public func sort<T>(data: Array<T>, stable!: Bool = false, descending!: Bool = false): Unit where T <: Comparable<T>
```

功能：对数组进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

如果元素类型为浮点类型（Float16、Float32、Float64），其中 NaN 与任何值的比较结果均为 `false`，不满足全序关系。对包含 NaN 的浮点数组进行升序排序时，非 NaN 元素按升序排列，所有 NaN 排在数组末尾；进行降序排序时，非 NaN 元素按降序排列，所有 NaN 排在数组开头；稳定排序下 NaN 之间的相对顺序保持不变。

参数：

- data: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<T> - 需要排序的数组。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*

class Rectangle <: Comparable<Rectangle> & ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func compare(r: Rectangle) {
        let tValue: Int64 = this.width * this.height
        let rValue: Int64 = r.width * r.height
        if (tValue > rValue) {
            return Ordering.GT
        } else if (tValue == rValue) {
            return Ordering.EQ
        } else {
            return Ordering.LT
        }
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积降序排序 */
    var arr = [Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)]
    sort<Rectangle>(arr, stable: true, descending: true)
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T>(ArrayList\<T>, (T, T) -> Bool, Bool, Bool)

```cangjie
public func sort<T>(data: ArrayList<T>, lessThan!: (T, T) -> Bool, stable!: Bool = false, descending!: Bool = false): Unit
```

功能：对 `ArrayList` 按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

用户需传入自定义的比较函数 `lessThan`。如果 `lessThan` 的返回值为 `true`，排序后 `t1` 在 `t2` 前；如果 `lessThan` 的返回值为 `false`，又会分为两种情况，如果 `t1` 和 `t2` 不相等，排序后 `t1` 在 `t2` 后，如果相等，`t1` 与 `t2` 的前后位置关系与是否是稳定排序有关，稳定则较排序前保持不变，否则有可能发生改变。

比较函数必须满足全序关系：

- 反对称性：如果 `lessThan(a, b)` 为 `true`，则 `lessThan(b, a)` 必须为 `false`
- 传递性：如果 `lessThan(a, b)` 和 `lessThan(b, c)` 都为 `true`，则 `lessThan(a, c)` 必须为 `true`
- 一致性：多次调用 `lessThan(a, b)` 必须返回相同结果

违反上述要求可能导致未定义行为。

特别地，**不支持**对包含 NaN 的浮点数组使用对 NaN 返回 `Ordering.EQ` 或 `false` 的比较函数（例如直接使用 `Float64.compare` 作为比较函数，或比较函数/键映射对 NaN 返回相等）。此类用法下排序结果未定义，不保证排序后的元素次序；请改用不传入比较函数的浮点排序重载，或先移除 NaN / 在比较函数中显式定义 NaN 的值，使其满足全序关系。

> **注意：**
>
> 比较函数的调用顺序和次数不作保证。比较函数抛出的异常会传播给调用方；若异常在排序过程中抛出，排序结果不会写回原列表，回调自身对列表的修改会保留。若比较函数在排序过程中对同一 `ArrayList` 发生结构性修改（增删元素等使内部版本号递增的操作），排序完成后将抛出 [ConcurrentModificationException](../../collection/collection_package_api/collection_package_exception.md#class-concurrentmodificationexception) 异常，排序结果不会写回。

参数：

- data: [ArrayList](../../collection/collection_package_api/collection_package_class.md#class-arraylistt)\<T> - 需要排序的 `ArrayList`。
- lessThan!: (T, T) ->[Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 传入的比较函数。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*
import std.collection.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积降序排序 */
    var arr = ArrayList<Rectangle>([Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)])
    sort<Rectangle>(
        arr,
        lessThan: {
            r1: Rectangle, r2: Rectangle =>
                let r1Value: Int64 = r1.width * r1.height
                let r2Value: Int64 = r2.width * r2.height
                return r1Value < r2Value
        },
        stable: true,
        descending: true
    )
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T>(ArrayList\<T>, (T, T) -> Ordering, Bool, Bool)

```cangjie
public func sort<T>(data: ArrayList<T>, by!: (T, T) -> Ordering, stable!: Bool = false, descending!: Bool = false): Unit
```

功能：对 `ArrayList` 按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

用户需传入自定义的比较函数 `by`。如果 `by` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).GT，排序后 `t1` 在 `t2` 后；如果 `by` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).LT，排序后 `t1` 在 `t2` 前；如果 `by` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).EQ，排序后 `t1` 与 `t2` 的位置与是否是稳定排序有关，稳定则较排序前保持不变，否则有可能发生改变。

比较函数必须满足全序关系：

- 反对称性：如果 `compare(a, b)` 为 `LT`，则 `compare(b, a)` 必须为 `GT`
- 传递性：如果 `compare(a, b)` 为 `LT` 且 `compare(b, c)` 为 `LT`，则 `compare(a, c)` 必须为 `LT`
- 一致性：多次调用 `compare(a, b)` 必须返回相同结果

违反上述要求可能导致未定义行为。

特别地，**不支持**对包含 NaN 的浮点数组使用对 NaN 返回 `Ordering.EQ` 或 `false` 的比较函数（例如直接使用 `Float64.compare` 作为比较函数，或比较函数/键映射对 NaN 返回相等）。此类用法下排序结果未定义，不保证排序后的元素次序；请改用不传入比较函数的浮点排序重载，或先移除 NaN / 在比较函数中显式定义 NaN 的值，使其满足全序关系。

> **注意：**
>
> 比较函数的调用顺序和次数不作保证。比较函数抛出的异常会传播给调用方；若异常在排序过程中抛出，排序结果不会写回原列表，回调自身对列表的修改会保留。若比较函数在排序过程中对同一 `ArrayList` 发生结构性修改（增删元素等使内部版本号递增的操作），排序完成后将抛出 [ConcurrentModificationException](../../collection/collection_package_api/collection_package_exception.md#class-concurrentmodificationexception) 异常，排序结果不会写回。

参数：

- data: [ArrayList](../../collection/collection_package_api/collection_package_class.md#class-arraylistt)\<T> - 需要排序的 `ArrayList`。
- by!: (T, T) ->[Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering) - 传入的比较函数。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*
import std.collection.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积降序排序 */
    var arr = ArrayList<Rectangle>([Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)])
    sort<Rectangle>(
        arr,
        by: {
            r1: Rectangle, r2: Rectangle =>
                let r1Value: Int64 = r1.width * r1.height
                let r2Value: Int64 = r2.width * r2.height
                if (r1Value > r2Value) {
                    return Ordering.GT
                } else if (r1Value == r2Value) {
                    return Ordering.EQ
                } else {
                    return Ordering.LT
                }
        },
        stable: true,
        descending: true
    )
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T>(ArrayList\<T>, Bool, Bool) where T <: Comparable\<T>

```cangjie
public func sort<T>(data: ArrayList<T>, stable!: Bool = false, descending!: Bool = false): Unit where T <: Comparable<T>
```

功能：对 `ArrayList` 进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

如果元素类型为浮点类型（Float16、Float32、Float64），其中 NaN 与任何值的比较结果均为 `false`，不满足全序关系。对包含 NaN 的浮点数组进行升序排序时，非 NaN 元素按升序排列，所有 NaN 排在末尾；进行降序排序时，非 NaN 元素按降序排列，所有 NaN 排在开头；稳定排序下 NaN 之间的相对顺序保持不变。

> **注意：**
>
> 排序过程中元素的比较操作对同一 `ArrayList` 发生结构性修改（增删元素等使内部版本号递增的操作），排序完成后将抛出 [ConcurrentModificationException](../../collection/collection_package_api/collection_package_exception.md#class-concurrentmodificationexception) 异常，排序结果不会写回。

参数：

- data: [ArrayList](../../collection/collection_package_api/collection_package_class.md#class-arraylistt)\<T> - 需要排序的 `ArrayList`。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*
import std.collection.*

class Rectangle <: Comparable<Rectangle> & ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func compare(r: Rectangle) {
        let tValue: Int64 = this.width * this.height
        let rValue: Int64 = r.width * r.height
        if (tValue > rValue) {
            return Ordering.GT
        } else if (tValue == rValue) {
            return Ordering.EQ
        } else {
            return Ordering.LT
        }
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积降序排序 */
    var arr = ArrayList<Rectangle>([Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)])
    sort<Rectangle>(arr, stable: true, descending: true)
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T>(List\<T>, (T, T) -> Bool, Bool, Bool)

```cangjie
public func sort<T>(data: List<T>, lessThan!: (T, T) -> Bool, stable!: Bool = false, descending!: Bool = false): Unit
```

功能：对 `List` 按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

用户需传入自定义的比较函数 `lessThan`。如果 `lessThan` 的返回值为 `true`，排序后 `t1` 在 `t2` 前；如果 `lessThan` 的返回值为 `false`，又会分为两种情况，如果 `t1` 和 `t2` 不相等，排序后 `t1` 在 `t2` 后，如果相等，`t1` 与 `t2` 的前后位置关系与是否是稳定排序有关，稳定则较排序前保持不变，否则有可能发生改变。

比较函数必须满足全序关系：

- 反对称性：如果 `lessThan(a, b)` 为 `true`，则 `lessThan(b, a)` 必须为 `false`
- 传递性：如果 `lessThan(a, b)` 和 `lessThan(b, c)` 都为 `true`，则 `lessThan(a, c)` 必须为 `true`
- 一致性：多次调用 `lessThan(a, b)` 必须返回相同结果

违反上述要求可能导致未定义行为。

特别地，**不支持**对包含 NaN 的浮点数组使用对 NaN 返回 `Ordering.EQ` 或 `false` 的比较函数（例如直接使用 `Float64.compare` 作为比较函数，或比较函数/键映射对 NaN 返回相等）。此类用法下排序结果未定义，不保证排序后的元素次序；请改用不传入比较函数的浮点排序重载，或先移除 NaN / 在比较函数中显式定义 NaN 的值，使其满足全序关系。

> **注意：**
>
> 比较函数的调用顺序和次数不作保证。比较函数抛出的异常会传播给调用方；异常抛出时本次排序不会修改原 `List`，其中元素保持不变。

参数：

- data: [List](../../collection/collection_package_api/collection_package_interface.md#interface-listt)\<T> - 需要排序的 `List`。
- lessThan!: (T, T) ->[Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 传入的比较函数。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*
import std.collection.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积降序排序 */
    let arrayList = ArrayList<Rectangle>()
    arrayList.add(Rectangle(4, 8))
    arrayList.add(Rectangle(6, 7))
    arrayList.add(Rectangle(2, 6))
    sort<Rectangle>(
        arrayList,
        lessThan: {
            r1: Rectangle, r2: Rectangle =>
                let r1Value: Int64 = r1.width * r1.height
                let r2Value: Int64 = r2.width * r2.height
                return r1Value < r2Value
        },
        stable: true,
        descending: true
    )
    println(arrayList)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T>(List\<T>, (T, T) -> Ordering, Bool, Bool)

```cangjie
public func sort<T>(data: List<T>, by!: (T, T) -> Ordering, stable!: Bool = false, descending!: Bool = false): Unit
```

功能：对 `List` 按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

用户需传入自定义的比较函数 `by`。如果 `by` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).GT，排序后 `t1` 在 `t2` 后；如果 `by` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).LT，排序后 `t1` 在 `t2` 前；如果 `by` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).EQ，排序后 `t1` 与 `t2` 的位置与是否是稳定排序有关，稳定则较排序前保持不变，否则有可能发生改变。

比较函数必须满足全序关系：

- 反对称性：如果 `compare(a, b)` 为 `LT`，则 `compare(b, a)` 必须为 `GT`
- 传递性：如果 `compare(a, b)` 为 `LT` 且 `compare(b, c)` 为 `LT`，则 `compare(a, c)` 必须为 `LT`
- 一致性：多次调用 `compare(a, b)` 必须返回相同结果

违反上述要求可能导致未定义行为。

特别地，**不支持**对包含 NaN 的浮点数组使用对 NaN 返回 `Ordering.EQ` 或 `false` 的比较函数（例如直接使用 `Float64.compare` 作为比较函数，或比较函数/键映射对 NaN 返回相等）。此类用法下排序结果未定义，不保证排序后的元素次序；请改用不传入比较函数的浮点排序重载，或先移除 NaN / 在比较函数中显式定义 NaN 的值，使其满足全序关系。

> **注意：**
>
> 比较函数的调用顺序和次数不作保证。比较函数抛出的异常会传播给调用方；异常抛出时本次排序不会修改原 `List`，其中元素保持不变。

参数：

- data: [List](../../collection/collection_package_api/collection_package_interface.md#interface-listt)\<T> - 需要排序的 `List`。
- by!: (T, T) ->[Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering) - 传入的比较函数。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*
import std.collection.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积降序排序 */
    let arrayList = ArrayList<Rectangle>()
    arrayList.add(Rectangle(4, 8))
    arrayList.add(Rectangle(6, 7))
    arrayList.add(Rectangle(2, 6))
    sort<Rectangle>(
        arrayList,
        by: {
            r1: Rectangle, r2: Rectangle =>
                let r1Value: Int64 = r1.width * r1.height
                let r2Value: Int64 = r2.width * r2.height
                if (r1Value > r2Value) {
                    return Ordering.GT
                } else if (r1Value == r2Value) {
                    return Ordering.EQ
                } else {
                    return Ordering.LT
                }
        },
        stable: true,
        descending: true
    )
    println(arrayList)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func sort\<T>(List\<T>, Bool, Bool) where T <: Comparable\<T>

```cangjie
public func sort<T>(data: List<T>, stable!: Bool = false, descending!: Bool = false): Unit where T <: Comparable<T>
```

功能：对 `List` 进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。

如果元素类型为浮点类型（Float16、Float32、Float64），其中 NaN 与任何值的比较结果均为 `false`，不满足全序关系。对包含 NaN 的浮点数组进行升序排序时，非 NaN 元素按升序排列，所有 NaN 排在末尾；进行降序排序时，非 NaN 元素按降序排列，所有 NaN 排在开头；稳定排序下 NaN 之间的相对顺序保持不变。

参数：

- data: [List](../../collection/collection_package_api/collection_package_interface.md#interface-listt)\<T> - 需要排序的 `List`。
- stable!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用稳定排序，默认为否。
- descending!: [Bool](../../core/core_package_api/core_package_intrinsics.md#bool) - 是否使用降序排序，默认为否。

示例：

<!-- verify -->
```cangjie
import std.sort.*
import std.collection.*

class Rectangle <: Comparable<Rectangle> & ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func compare(r: Rectangle) {
        let tValue: Int64 = this.width * this.height
        let rValue: Int64 = r.width * r.height
        if (tValue > rValue) {
            return Ordering.GT
        } else if (tValue == rValue) {
            return Ordering.EQ
        } else {
            return Ordering.LT
        }
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积降序排序 */
    let arrayList = ArrayList<Rectangle>()
    arrayList.add(Rectangle(4, 8))
    arrayList.add(Rectangle(6, 7))
    arrayList.add(Rectangle(2, 6))
    sort<Rectangle>(arrayList, stable: true, descending: true)
    println(arrayList)
    return 0
}
```

运行结果：

```text
[#width: 6, height: 7, #width: 4, height: 8, #width: 2, height: 6]
```

## func stableSort\<T>(Array\<T>) where T <: Comparable\<T> <sup>(deprecated)</sup>

```cangjie
public func stableSort<T>(data: Array<T>): Unit where T <: Comparable<T>
```

功能：对数组进行稳定升序排序。

> **注意：**
>
> 未来版本即将废弃，使用 [sort](sort_package_funcs.md#func-sorttarrayt-bool-bool-where-t--comparablet) 替代。

参数：

- data: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<T> - 需要排序的数组。

示例：

<!-- verify -->
```cangjie
import std.sort.*

class Rectangle <: Comparable<Rectangle> & ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func compare(r: Rectangle) {
        let tValue: Int64 = this.width * this.height
        let rValue: Int64 = r.width * r.height
        if (tValue > rValue) {
            return Ordering.GT
        } else if (tValue == rValue) {
            return Ordering.EQ
        } else {
            return Ordering.LT
        }
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积升序稳定排序 */
    var arr = [Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)]
    stableSort<Rectangle>(arr)
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 2, height: 6, #width: 4, height: 8, #width: 6, height: 7]
```

## func stableSort\<T>(Array\<T>, (T, T) -> Ordering) <sup>(deprecated)</sup>

```cangjie
public func stableSort<T>(data: Array<T>, comparator: (T, T) -> Ordering): Unit
```

功能：对数组进行稳定排序。

用户可传入自定义的比较函数 `comparator`，如果 `comparator` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).GT，排序后 `t1` 在 `t2` 后；如果 `comparator` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).LT，排序后 `t1` 在 `t2` 前；如果 `comparator` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).EQ，排序后 `t1` 与 `t2` 的位置较排序前保持不变。

比较函数必须满足全序关系：

- 反对称性：如果 `compare(a, b)` 为 `LT`，则 `compare(b, a)` 必须为 `GT`
- 传递性：如果 `compare(a, b)` 为 `LT` 且 `compare(b, c)` 为 `LT`，则 `compare(a, c)` 必须为 `LT`
- 一致性：多次调用 `compare(a, b)` 必须返回相同结果

违反上述要求可能导致未定义行为。

特别地，**不支持**对包含 NaN 的浮点数组使用对 NaN 返回 `Ordering.EQ` 或 `false` 的比较函数（例如直接使用 `Float64.compare` 作为比较函数，或比较函数/键映射对 NaN 返回相等）。此类用法下排序结果未定义，不保证排序后的元素次序；请改用不传入比较函数的浮点排序重载，或先移除 NaN / 在比较函数中显式定义 NaN 的值，使其满足全序关系。

> **注意：**
>
> 未来版本即将废弃，使用 [sort](sort_package_funcs.md#func-sorttarrayt-t-t---ordering-bool-bool) 替代。

参数：

- data: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<T> - 需要排序的数组。
- comparator: (T, T) ->[Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering) - 用户传入的比较函数。

示例：

<!-- verify -->
```cangjie
import std.sort.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积升序稳定排序 */
    var arr = [Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)]
    stableSort<Rectangle>(
        arr,
        {
            r1: Rectangle, r2: Rectangle =>
                let r1Value: Int64 = r1.width * r1.height
                let r2Value: Int64 = r2.width * r2.height
                if (r1Value > r2Value) {
                    return Ordering.GT
                } else if (r1Value == r2Value) {
                    return Ordering.EQ
                } else {
                    return Ordering.LT
                }
        }
    )
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 2, height: 6, #width: 4, height: 8, #width: 6, height: 7]
```

## func unstableSort\<T>(Array\<T>) where T <: Comparable\<T> <sup>(deprecated)</sup>

```cangjie
public func unstableSort<T>(data: Array<T>): Unit where T <: Comparable<T>
```

功能：对数组进行不稳定升序排序。

> **注意：**
>
> 未来版本即将废弃，使用 [sort](sort_package_funcs.md#func-sorttarrayt-bool-bool-where-t--comparablet)  替代。

参数：

- data: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<T> - 需要排序的数组。

示例：

<!-- verify -->
```cangjie
import std.sort.*

class Rectangle <: Comparable<Rectangle> & ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func compare(r: Rectangle) {
        let tValue: Int64 = this.width * this.height
        let rValue: Int64 = r.width * r.height
        if (tValue > rValue) {
            return Ordering.GT
        } else if (tValue == rValue) {
            return Ordering.EQ
        } else {
            return Ordering.LT
        }
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积升序不稳定排序 */
    var arr = [Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)]
    unstableSort<Rectangle>(arr)
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 2, height: 6, #width: 4, height: 8, #width: 6, height: 7]
```

## func unstableSort\<T>(Array\<T>, (T, T) -> Ordering) <sup>(deprecated)</sup>

```cangjie
public func unstableSort<T>(data: Array<T>, comparator: (T, T) -> Ordering): Unit
```

功能：对数组进行不稳定排序。

用户可传入自定义的比较函数 `comparator`，如果 `comparator` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).GT，排序后 `t1` 在 `t2` 后；如果 `comparator` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).LT，排序后 `t1` 在 `t2` 前；如果 `comparator` 的返回值为 [Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering).EQ，排序后 `t1` 与 `t2` 的位置较排序前保持不变。

比较函数必须满足全序关系：

- 反对称性：如果 `compare(a, b)` 为 `LT`，则 `compare(b, a)` 必须为 `GT`
- 传递性：如果 `compare(a, b)` 为 `LT` 且 `compare(b, c)` 为 `LT`，则 `compare(a, c)` 必须为 `LT`
- 一致性：多次调用 `compare(a, b)` 必须返回相同结果

违反上述要求可能导致未定义行为。

特别地，**不支持**对包含 NaN 的浮点数组使用对 NaN 返回 `Ordering.EQ` 或 `false` 的比较函数（例如直接使用 `Float64.compare` 作为比较函数，或比较函数/键映射对 NaN 返回相等）。此类用法下排序结果未定义，不保证排序后的元素次序；请改用不传入比较函数的浮点排序重载，或先移除 NaN / 在比较函数中显式定义 NaN 的值，使其满足全序关系。

> **注意：**
>
> 未来版本即将废弃，使用 [sort](sort_package_funcs.md#func-sorttarrayt-t-t---ordering-bool-bool) 替代。

参数：

- data: [Array](../../core/core_package_api/core_package_structs.md#struct-arrayt)\<T> - 需要排序的数组。
- comparator: (T, T) ->[Ordering](../../core/core_package_api/core_package_enums.md#enum-ordering) - 用户传入的比较函数。

示例：

<!-- verify -->
```cangjie
import std.sort.*

class Rectangle <: ToString {
    var width: Int64
    var height: Int64

    public init(width: Int64, height: Int64) {
        this.width = width
        this.height = height
    }

    public func toString(): String {
        return "#width: ${this.width}, height: ${this.height}"
    }
}

main() {
    /* 按照面积升序不稳定排序 */
    var arr = [Rectangle(4, 8), Rectangle(6, 7), Rectangle(2, 6)]
    unstableSort<Rectangle>(
        arr,
        {
            r1: Rectangle, r2: Rectangle =>
                let r1Value: Int64 = r1.width * r1.height
                let r2Value: Int64 = r2.width * r2.height
                if (r1Value > r2Value) {
                    return Ordering.GT
                } else if (r1Value == r2Value) {
                    return Ordering.EQ
                } else {
                    return Ordering.LT
                }
        }
    )
    println(arr)
    return 0
}
```

运行结果：

```text
[#width: 2, height: 6, #width: 4, height: 8, #width: 6, height: 7]
```
