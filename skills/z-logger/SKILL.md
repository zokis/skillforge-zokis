---
name: z-logger
description: Use when logging messages or errors in microservices using the Z-Logger library. Covers trace IDs, log levels (info/debug/error), and pitfalls like circular objects or improper error passing.
category: library
short_description: Conventions and gotchas for the Z-Logger internal library.
personas: ["devcore"]
---

# Z-Logger

Internal logging library used across all microservices.

## Critical Conventions

- **No console.log:** Always use `Z-Logger`. Direct console output bypasses our log aggregation.
- **Trace ID:** The logger requires a `traceId`. Ensure the `x-trace-id` header is passed to the logger to avoid orphaned logs in Datadog.
- **Error Logging:** When logging errors, pass the `Error` object as the **second argument**.
  - ✅ `logger.error('Failed to fetch user', err)`
  - ❌ `logger.error(\`Failed to fetch user: \${err}\`)` (This destroys the stack trace)

## Log Levels

| Level | Usage | Behavior |
|-------|-------|----------|
| `info` | Default level for important lifecycle events. | Captured in all environments. |
| `debug` | Detailed information for debugging. | **Ignored in Production** (Datadog agent filter). Use only in Staging. |
| `error` | Critical failures. | **Triggers PagerDuty alerts.** Use with moderation. |

## Common Pitfalls

- **Circular Objects:** The library will fail silently if it encounters a circular reference. 
  - **Solution:** Use `util.inspect(obj)` or log only specific required fields.
