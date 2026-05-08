# TDD Patterns & Templates

## Unit Testing (Jest/Vitest)
```typescript
import { render, screen, fireEvent } from '@testing-library/react'
import { Component } from './Component'

describe('Component', () => {
  it('renders expected content', () => {
    render(<Component />)
    expect(screen.getByText('Target')).toBeInTheDocument()
  })

  it('handles interaction', () => {
    const fn = jest.fn()
    render(<Component onClick={fn} />)
    fireEvent.click(screen.getByRole('button'))
    expect(fn).toHaveBeenCalledTimes(1)
  })
})
```

## API Integration (Next.js)
```typescript
import { NextRequest } from 'next/server'
import { GET } from './route'

describe('GET /api/resource', () => {
  it('returns 200 and data', async () => {
    const req = new NextRequest('http://localhost/api/resource')
    const res = await GET(req)
    expect(res.status).toBe(200)
    expect(await res.json()).toMatchObject({ success: true })
  })
})
```

## E2E Testing (Playwright)
```typescript
import { test, expect } from '@playwright/test'

test('user journey', async ({ page }) => {
  await page.goto('/')
  await page.fill('input[name="search"]', 'query')
  await page.click('button[type="submit"]')
  await expect(page.locator('[data-testid="result"]')).toHaveCount(5)
})
```

## Mocking Strategies
### External DB (Supabase)
```typescript
jest.mock('@/lib/supabase', () => ({
  supabase: {
    from: () => ({
      select: () => Promise.resolve({ data: [], error: null })
    })
  }
}))
```

### Cache/Services (Redis/AI)
```typescript
jest.mock('@/lib/redis', () => ({
  checkHealth: () => Promise.resolve({ connected: true })
}))
jest.mock('@/lib/openai', () => ({
  generate: () => Promise.resolve('mock_response')
}))
```
