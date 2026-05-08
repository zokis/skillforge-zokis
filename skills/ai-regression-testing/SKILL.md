---
name: ai-regression-testing
description: Strategies for catching AI-introduced regressions and blind spots. Use when AI agents modify API routes or backend logic, or when a bug is fixed and needs a regression test.
short_description: Regression testing strategies to catch AI-introduced blind spots.
category: engineering
personas: ["devcore", "orquestra"]
---

# AI Regression Testing: Breaking the Blind Spot Loop

AI agents often carry the same assumptions from implementation into their self-review, creating systematic blind spots. Automated regression tests are the only reliable way to break this loop.

## The Core Problem
AI writes fix → AI reviews fix → AI misses the same edge case twice. 
The most common AI-introduced regression is the **Path Inconsistency**: fixing the production path while breaking (or forgetting) the sandbox/mock path.

## Core Principles
1.  **Test Where Bugs Cluster:** Don't chase 100% coverage. Write tests for bugs that were actually found.
2.  **Sandbox-First:** Leverage project sandbox/mock modes for fast, DB-free API testing.
3.  **Mechanical Before Qualitative:** Always run `npm run test` and `npm run build` BEFORE performing an AI-based code review.
4.  **Parity is Priority:** Ensure sandbox and production paths return the exact same data shape.

## The AI Bug-Check Workflow
1.  **Automated Tests:** Run the test suite and TypeScript build. If they fail, fix them immediately.
2.  **Qualitative Review:** Check for known AI patterns (see below).
3.  **Regression Creation:** For every bug fixed, propose/write a regression test to prevent its re-introduction.

## Common AI Regression Patterns
- **Sandbox/Production Mismatch:** New fields added to production path but missing in the sandbox mock.
- **SELECT Clause Omission:** New column added to API response but omitted from the DB `select()` query.
- **Error State Leakage:** Error flags are set but stale data isn't cleared from the state.
- **Optimistic Update Rollback:** UI updates immediately but doesn't restore previous state on API failure.

## Implementation & Patterns
See [refs/patterns.md](refs/patterns.md) for:
- Vitest/Next.js Sandbox Setup.
- API Request Helpers.
- Regression Test Templates.
- Validation Patterns for DB-free testing.

## Anti-Patterns
- Trusting AI self-review as a substitute for automated tests.
- Skipping sandbox tests because "it's just mock data."
- Writing tests for code that has never broken.
- Masking `null` or `undefined` with aggressive type casting.
