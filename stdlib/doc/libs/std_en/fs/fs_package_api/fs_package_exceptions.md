# Exception Classes

## class FSException

```cangjie
public class FSException <: IOException {
    public init()
    public init(message: String)
}
```

Function: File stream exception class, inherits from IO stream exception class.

> **Note:**
>
> Exception messages are for diagnostics and troubleshooting only and do not constitute a stable message-format contract: wording, error-code presentation, and path rendering (including `\`/`/` separators, absolute path versus original argument, and truncation) may vary by platform, system locale, or implementation version. Callers must not rely on exact message text for logic or log parsing; use the exception type, API return values, or dedicated status APIs instead.

Parent Types:

- [IOException](../../io/io_package_api/io_package_exceptions.md#class-ioexception)

### init()

```cangjie
public init()
```

Function: Constructs a file exception instance without an error message.

### init(String)

```cangjie
public init(message: String)
```

Function: Constructs a file exception instance with an error message.

Parameters:

- message: [String](../../core/core_package_api/core_package_structs.md#struct-string) - The error message.