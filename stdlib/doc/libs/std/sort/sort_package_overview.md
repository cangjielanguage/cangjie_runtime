# std.sort

## 功能介绍

sort 包提供数组类型的排序函数。

根据排序方式，本包提供了稳定排序和不稳定排序两套实现。稳定排序是指，相等元素的前后顺序在排序前后保持不变。反之，不稳定排序是指，不保证相等元素的前后顺序在排序前后保持一致。

本包提供了一组带泛型的排序函数，可用来对元素为 `T` 类型的数组进行排序。排序必然要求元素是可以比较的，因此，这组函数进一步分为两类：1、要求 `T` 实现 Comparable\<T> 接口，2、将 `T` 相关的比较函数作为参数传入函数。

此外，本包提供辅助接口 `SortByExtension（未来版本即将废弃）` 和 `SortExtension（未来版本即将废弃）`，可用来为其他类型实现与排序相关的函数。

## 浮点数排序说明

浮点类型（Float16、Float32、Float64）中的 NaN 与任何值（包括其自身）的比较结果均为 `false`（IEEE 754 语义），因此 NaN 不满足 `Comparable` 所要求的全序关系。

使用不传入比较函数的排序函数（如 [sort\<T>(Array\<T>, Bool, Bool)](./sort_package_api/sort_package_funcs.md#func-sorttarrayt-bool-bool-where-t--comparablet)）对包含 NaN 的浮点数组进行**升序**排序时：

- 所有非 NaN 元素按升序排列；
- 所有 NaN 排在数组末尾（视为最大值）；
- 稳定排序（`stable: true`）下，NaN 之间的相对顺序与排序前保持一致。

对包含 NaN 的浮点数组进行**降序**排序（指定 `descending: true`，或使用 `sortDescending`）时：

- 所有非 NaN 元素按降序排列；
- 所有 NaN 排在数组开头（视为最大值）；
- 稳定排序（`stable: true`）下，NaN 之间的相对顺序与排序前保持一致。

使用 `by`/`lessThan`/`key` 比较函数版本排序时，元素次序完全由比较函数决定。若比较函数对某些元素返回相等（例如 `Float64.compare` 对 NaN 恒返回 `Ordering.EQ`，破坏全序要求），此类场景下排序结果的元素次序是未定义的，但排序过程保证终止、不抛出异常且不丢失元素。

对于浮点元素，当比较函数对 NaN 返回相等且输入中不存在两个数值不同的非 NaN 元素（例如只有一个非 NaN 元素或非 NaN 元素全部相等）时，排序实现会使用合成的浮点值（`1.0` 和 `2.0`）调用比较函数以判断升序或降序方向。因此比较函数应保持纯函数语义（相同输入总是返回相同结果、无副作用），并能接受类型 `T` 的任意合法取值。

当比较函数对所有元素均返回 `Ordering.EQ` 时，稳定排序保持输入中的相对顺序不变，不会因为 NaN 与非 NaN 分离而重排元素。

## API 列表

### 函数

|                 函数名              |                功能                 |
| --------------------------------- | ---------------------------------- |
| [sort\<T>(Array\<T>, Bool, Bool) where T <: Comparable\<T>](./sort_package_api/sort_package_funcs.md#func-sorttarrayt-bool-bool-where-t--comparablet)  | 对数组进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T>(Array\<T>, (T, T) -> Ordering, Bool, Bool)](./sort_package_api/sort_package_funcs.md#func-sorttarrayt-t-t---ordering-bool-bool)  | 对数组按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T>(Array\<T>, (T, T) -> Bool, Bool, Bool)](./sort_package_api/sort_package_funcs.md#func-sorttarrayt-t-t---bool-bool-bool)  | 对数组按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T, K>(Array\<T>, (T) -> K, Bool, Bool) where K <: Comparable\<K>](./sort_package_api/sort_package_funcs.md#func-sortt-karrayt-t---k-bool-bool-where-k--comparablek)  | 对数组按照指定的键（键与键之间可比较）进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T>(ArrayList\<T>, Bool, Bool) where T <: Comparable\<T>](./sort_package_api/sort_package_funcs.md#func-sorttarraylistt-bool-bool-where-t--comparablet)  | 对 `ArrayList` 进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T>(ArrayList\<T>, (T, T) -> Ordering, Bool, Bool)](./sort_package_api/sort_package_funcs.md#func-sorttarraylistt-t-t---ordering-bool-bool)  | 对 `ArrayList` 按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T>(ArrayList\<T>, (T, T) -> Bool, Bool, Bool)](./sort_package_api/sort_package_funcs.md#func-sorttarraylistt-t-t---bool-bool-bool)  | 对 `ArrayList` 按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T, K>(ArrayList\<T>, (T) -> K, Bool, Bool) where K <: Comparable\<K>](./sort_package_api/sort_package_funcs.md#func-sortt-karraylistt-t---k-bool-bool-where-k--comparablek)  | 对 `ArrayList` 按照指定的键（键与键之间可比较）进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T>(List\<T>, Bool, Bool) where T <: Comparable\<T>](./sort_package_api/sort_package_funcs.md#func-sorttlistt-bool-bool-where-t--comparablet)  | 对 `List` 进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T>(List\<T>, (T, T) -> Ordering, Bool, Bool)](./sort_package_api/sort_package_funcs.md#func-sorttlistt-t-t---ordering-bool-bool)  | 对 `List` 按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T>(List\<T>, (T, T) -> Bool, Bool, Bool)](./sort_package_api/sort_package_funcs.md#func-sorttlistt-t-t---bool-bool-bool)  | 对 `List` 按照比较函数进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [sort\<T, K>(List\<T>, (T) -> K, Bool, Bool) where K <: Comparable\<K>](./sort_package_api/sort_package_funcs.md#func-sortt-klistt-t---k-bool-bool-where-k--comparablek)  | 对 `List` 按照指定的键（键与键之间可比较）进行排序。可根据入参指定是否要进行稳定排序，是升序还是降序。 |
| [stableSort\<T>(Array\<T>) where T <: Comparable\<T> <sup>(deprecated)</sup>](./sort_package_api/sort_package_funcs.md#func-stablesorttarrayt-where-t--comparablet-deprecated) | 对数组进行稳定升序排序。 |
| [stableSort\<T>(Array\<T>, (T, T) -> Ordering) <sup>(deprecated)</sup>](./sort_package_api/sort_package_funcs.md#func-stablesorttarrayt-t-t---ordering-deprecated) | 对数组进行稳定升序排序。 |
| [unstableSort\<T>(Array\<T>) where T <: Comparable\<T> <sup>(deprecated)</sup>](./sort_package_api/sort_package_funcs.md#func-unstablesorttarrayt-where-t--comparablet-deprecated) | 对数组进行不稳定升序排序。 |
| [unstableSort\<T>(Array\<T>, (T, T) -> Ordering) <sup>(deprecated)</sup>](./sort_package_api/sort_package_funcs.md#func-unstablesorttarrayt-t-t---ordering-deprecated) | 对数组进行不稳定升序排序。 |

### 接口

|                 接口名              |                功能                 |
| --------------------------------- | ---------------------------------- |
| [SortByExtension <sup>(deprecated)</sup>](./sort_package_api/sort_package_interfaces.md#interface-sortbyextensiont-deprecated) | 此接口作为排序相关的辅助接口，通过传入的比较函数，根据其返回值 Ordering 类型的结果，可对 T 进行自定义排序。 |
| [SortExtension <sup>(deprecated)</sup>](./sort_package_api/sort_package_interfaces.md#interface-sortextension-deprecated) | 此接口作为排序相关的辅助接口，提供 sort()、sort(stable!)、sortDescending()、sortDescending(stable!) 四个方法，用于对实现该接口的类型进行升序或降序排序，可指定是否使用稳定排序。 |
