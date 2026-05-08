# AI Regression Patterns & Templates

## Sandbox Test Setup (Vitest)
Force sandbox mode to enable lightning-fast, DB-free API tests.

```typescript
// __tests__/setup.ts
process.env.SANDBOX_MODE = "true";
process.env.NEXT_PUBLIC_SUPABASE_URL = "";
process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY = "";
```

## API Regression Template
Focus on the response contract. Ensure fields added to production also exist in sandbox.

```typescript
import { describe, it, expect } from "vitest";
import { GET } from "@/app/api/user/profile/route";
import { createTestRequest, parseResponse } from "../../helpers";

const REQUIRED_FIELDS = ["id", "email", "notification_settings"];

describe("GET /api/user/profile", () => {
  it("returns all contract fields in sandbox mode", async () => {
    const req = createTestRequest("/api/user/profile");
    const res = await GET(req);
    const { status, json } = await parseResponse(res);

    expect(status).toBe(200);
    REQUIRED_FIELDS.forEach(field => {
      expect(json.data).toHaveProperty(field);
    });
  });

  // Specific regression test for BUG-R1 (Missing notification_settings)
  it("prevents BUG-R1: notification_settings must be present", async () => {
    const res = await GET(createTestRequest("/api/user/profile"));
    const { json } = await parseResponse(res);
    expect("notification_settings" in json.data).toBe(true);
  });
});
```

## AI Regression Patterns to Hunt

### 1. Sandbox/Production Mismatch
AI often forgets to update the mock data return in the sandbox path.
```typescript
// FAIL: Missing field in sandbox
if (isSandbox()) return { id, name }; 
return { id, name, new_field };

// PASS: Shape parity
if (isSandbox()) return { id, name, new_field: null };
return { id, name, new_field };
```

### 2. SELECT Clause Omission
AI adds the field to the return object but forgets the database query.
```typescript
// FAIL
const { data } = await db.from('t').select('id, name');
return { ...data, new_field: data.new_field }; // undefined!
```

### 3. Missing Rollback
Optimistic UI updates that don't restore state on failure.
```typescript
// PASS: Capture previous state
const prev = [...items];
setItems(items.filter(i => i.id !== id));
try {
  await api.delete(id);
} catch {
  setItems(prev); // Rollback
}
```
