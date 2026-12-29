# 函数

## func abs(BigInt)

```cangjie
public func abs(i: BigInt): BigInt
```

功能：求一个 [BigInt](math_numeric_package_structs.md#struct-bigint) 的绝对值。

参数：

- i: [BigInt](math_numeric_package_structs.md#struct-bigint) - 需要计算绝对值的 [BigInt](math_numeric_package_structs.md#struct-bigint)。

返回值：

- [BigInt](math_numeric_package_structs.md#struct-bigint) - 返回入参 [BigInt](math_numeric_package_structs.md#struct-bigint) 的绝对值。

示例：

<!-- verify -->
```cangjie
import std.math.numeric.*

main() {
    let n: BigInt = BigInt(-23)
    let abs = abs(n)
    println(abs)
}
```

运行结果：

```text
23
```

## func abs(Decimal)

```cangjie
public func abs(d: Decimal): Decimal
```

功能：求一个 [Decimal](math_numeric_package_structs.md#struct-decimal) 的绝对值。

参数：

- d: [Decimal](math_numeric_package_structs.md#struct-decimal) - 需要计算绝对值的 [Decimal](math_numeric_package_structs.md#struct-decimal)。

返回值：

- [Decimal](math_numeric_package_structs.md#struct-decimal) - 返回入参 [Decimal](math_numeric_package_structs.md#struct-decimal) 的绝对值。

示例：

<!-- verify -->
```cangjie
import std.math.numeric.*

main() {
    let d: Decimal = Decimal.parse("-1.23")
    let abs = abs(d)
    println(abs)
}
```

运行结果：

```text
1.23
```

## func countOne(BigInt) <sup>(deprecated)</sup>

```cangjie
public func countOne(i: BigInt): Int64
```

功能：计算并返回入参 [BigInt](math_numeric_package_structs.md#struct-bigint) 的二进制补码中 1 的个数。

> **注意：**
>
> 未来版本即将废弃，使用 [countOnes(BigInt)](#func-countonesbigint) 替代。

参数：

- i: [BigInt](math_numeric_package_structs.md#struct-bigint) - 需要计算二进制补码中 1 的个数的 [BigInt](math_numeric_package_structs.md#struct-bigint)。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 返回入参 [BigInt](math_numeric_package_structs.md#struct-bigint) 的二进制补码中 1 的个数。

示例：

<!-- verify -->
```cangjie
import std.math.numeric.*

main() {
    let i: BigInt = BigInt(255)
    let countOne = countOne(i)
    println(countOne)
}
```

运行结果：

```text
8
```

## func countOnes(BigInt)

```cangjie
public func countOnes(i: BigInt): Int64
```

功能：计算并返回入参 [BigInt](math_numeric_package_structs.md#struct-bigint) 的二进制补码中 1 的个数。

参数：

- i: [BigInt](math_numeric_package_structs.md#struct-bigint) - 需要计算二进制补码中 1 的个数的 [BigInt](math_numeric_package_structs.md#struct-bigint) 结构体。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 返回入参 [BigInt](math_numeric_package_structs.md#struct-bigint) 的二进制补码中 1 的个数。

示例：

<!-- verify -->
```cangjie
import std.math.numeric.*

main() {
    let i: BigInt = BigInt(255)
    let countOnes = countOnes(i)
    println(countOnes)
}
```

运行结果：

```text
8
```

## func gcd(BigInt, BigInt)

```cangjie
public func gcd(i1: BigInt, i2: BigInt): BigInt
```

功能：求两个 [BigInt](math_numeric_package_structs.md#struct-bigint) 的最大公约数。总是返回非负数（相当于绝对值的最大公约数）。

参数：

- i1: [BigInt](math_numeric_package_structs.md#struct-bigint) - 需要计算最大公约数的第一个入参。
- i2: [BigInt](math_numeric_package_structs.md#struct-bigint) - 需要计算最大公约数的第二个入参。

返回值：

- [BigInt](math_numeric_package_structs.md#struct-bigint) - 返回 `i1` 和 `i2` 的最大公约数，总是返回非负数。

示例：

<!-- verify -->
```cangjie
import std.math.numeric.*

main() {
    let i1: BigInt = BigInt(-36)
    let i2: BigInt = BigInt(48)
    let gcd = gcd(i1, i2)
    println(gcd)
}
```

运行结果：

```text
12
```

## func lcm(BigInt, BigInt)

```cangjie
public func lcm(i1: BigInt, i2: BigInt): BigInt
```

功能：求两个 [BigInt](math_numeric_package_structs.md#struct-bigint) 的最小公倍数。入参为 0 时返回 0，其余情形总是返回正数（相当于绝对值的最小公倍数）。

参数：

- i1: [BigInt](math_numeric_package_structs.md#struct-bigint) - 需要计算最小公倍数的第一个入参。
- i2: [BigInt](math_numeric_package_structs.md#struct-bigint) - 需要计算最小公倍数的第二个入参。

返回值：

- [BigInt](math_numeric_package_structs.md#struct-bigint) - 返回 `i1` 和 `i2` 的最小公倍数，入参为 0 时返回 0，其余情形总是返回正数（相当于绝对值的最小公倍数）。

示例：

<!-- verify -->
```cangjie
import std.math.numeric.*

main() {
    let i1: BigInt = BigInt(-36)
    let i2: BigInt = BigInt(48)
    let lcm = lcm(i1, i2)
    println(lcm)
}
```

运行结果：

```text
144
```

## func round(Decimal, RoundingMode)

```cangjie
public func round(d: Decimal, roundingMode!: RoundingMode = RoundingMode.HalfEven): Decimal
```

功能：计算 [Decimal](math_numeric_package_structs.md#struct-decimal) 的舍入值，根据舍入方式向邻近的整数舍入。

参数：

- d: [Decimal](math_numeric_package_structs.md#struct-decimal) - 需要计算舍入值的 [Decimal](math_numeric_package_structs.md#struct-decimal)。
- roundingMode!: [RoundingMode](../../math/math_package_api/math_package_enums.md#enum-roundingmode) - 舍入规则。

返回值：

- [Decimal](math_numeric_package_structs.md#struct-decimal) - 舍入操作生成的新的 [Decimal](math_numeric_package_structs.md#struct-decimal) 对象。结果数值为按舍入模式向邻近整数舍入后的整数；当舍入发生进位（如 9.9 舍入到 10）时，结果可能以负 scale 的规范形式表示（如 value=1、scale=-1 表示 10）。如需恒为 scale 0 的规范整数表示，可对结果调用 reScale(0)。

异常：

- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - 当舍入操作结果标度值溢出时，抛出此异常。

示例：

<!-- verify -->
```cangjie
import std.math.numeric.*
import std.math.RoundingMode

main() {
    let d: Decimal = Decimal.parse("3.14159")
    let rounded = round(d, roundingMode: RoundingMode.HalfEven)
    println(rounded)

    // 舍入发生进位时，结果以负 scale 的规范形式表示（数值仍为 10）。
    let d2: Decimal = Decimal.parse("9.9")
    let rounded2 = round(d2)
    println("val=${rounded2.value}, scale=${rounded2.scale}, sci=${rounded2.toSciString()}")
    println("scale 0 表示: ${rounded2.reScale(0)}")
}
```

运行结果：

```text
3
val=1, scale=-1, sci=1E1
scale 0 表示: 10
```

## func sqrt(BigInt)

```cangjie
public func sqrt(i: BigInt): BigInt
```

功能：求 [BigInt](math_numeric_package_structs.md#struct-bigint) 的算术平方根，向下取整。

参数：

- i: [BigInt](math_numeric_package_structs.md#struct-bigint) - 需要计算算术平方根的 [BigInt](math_numeric_package_structs.md#struct-bigint)，入参需要非负。

返回值：

- [BigInt](math_numeric_package_structs.md#struct-bigint) - 返回入参 [BigInt](math_numeric_package_structs.md#struct-bigint) 的算术平方根，向下取整。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 如果入参为负数，则抛此异常。

示例：

<!-- verify -->
```cangjie
import std.math.numeric.*

main() {
    let n: BigInt = BigInt(23)
    let sqrt = sqrt(n)
    println(sqrt)
}
```

运行结果：

```text
4
```

## func sqrt(Decimal)

```cangjie
public func sqrt(d: Decimal): Decimal
```

功能：求 [Decimal](math_numeric_package_structs.md#struct-decimal) 的算术平方根。结果为无限小数场景时，默认采用 IEEE 754-2019 decimal128 对结果进行舍入。

入参为 0 时，结果的标度为输入标度的一半（向下取整），如 `sqrt(Decimal(BigInt(0), -1))` 的结果标度仍为 -1，`sqrt(Decimal(BigInt(0), 3))` 的结果标度为 1。

参数：

- d: [Decimal](math_numeric_package_structs.md#struct-decimal) - 需要计算算术平方根的 [Decimal](math_numeric_package_structs.md#struct-decimal)，入参需要非负。

返回值：

- [Decimal](math_numeric_package_structs.md#struct-decimal) - 返回入参 [Decimal](math_numeric_package_structs.md#struct-decimal) 的算术平方根。

异常：

- [IllegalArgumentException](../../core/core_package_api/core_package_exceptions.md#class-illegalargumentexception) - 如果入参为负数，则抛此异常。
- [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception) - 当计算平方根操作结果标度值溢出，或输入标度为极端值导致内部标度运算溢出时，抛出此异常。

> **注意：**
>
> 输入标度为极端值（接近 [Int32](../../core/core_package_api/core_package_intrinsics.md#int32).MIN，或接近 [Int32](../../core/core_package_api/core_package_intrinsics.md#int32).MAX 的正值）时，内部标度运算可能溢出并抛出 [OverflowException](../../core/core_package_api/core_package_exceptions.md#class-overflowexception)，建议避免构造此类极端标度的对象。

示例：

<!-- verify -->
```cangjie
import std.math.numeric.*

main() {
    let n: Decimal = Decimal.parse("36")
    let sqrt = sqrt(n)
    println(sqrt)
}
```

运行结果：

```text
6
```

## func trailingZeros(BigInt)

```cangjie
public func trailingZeros(x: BigInt): Int64
```

功能：求 `BigInt` 的二进制表达中的从最低位算起，连续位为 0 的个数。如果最低位不是 0，则返回 0；如果 `x` 为 0，则返回 -1。

参数：

- x: [BigInt](math_numeric_package_structs.md#struct-bigint) - 需要求后置 0 的 [BigInt](math_numeric_package_structs.md#struct-bigint)。

返回值：

- [Int64](../../core/core_package_api/core_package_intrinsics.md#int64) - 后置 0 的位数。

示例：

<!-- verify -->
```cangjie
import std.math.numeric.{BigInt, trailingZeros}

main() {
    let x: BigInt = BigInt(0xC000_0000)
    let trailingZeros = trailingZeros(x)
    println(trailingZeros)
}
```

运行结果：

```text
30
```
