---
name: tdd-workflow
description: Enforce Test-Driven Development (TDD). Use when writing features, fixing bugs, or refactoring. Mandates tests before code and 80%+ coverage.
short_description: Strict TDD protocol. Tests before code. 80%+ coverage mandate.
category: engineering
personas: ["devcore"]
---

# TDD Workflow: Test Before Code

"Code without tests is broken by design."

## Core Mandates

1.  **Tests First:** Write failing test BEFORE implementation. No exceptions.
2.  **Coverage:** 80% minimum (Unit + Integration + E2E).
3.  **Isolation:** Mock external services. Test logic, not infrastructure.
4.  **Refactor:** Only refactor on green. Keep tests passing.

## The 7-Step Loop

1.  **User Journey:** Define `As a [role], I want [action], so that [benefit]`.
2.  **Test Cases:** Define happy paths, edge cases, and error scenarios.
3.  **Red:** Run tests. Ensure they fail.
4.  **Green:** Write minimal code to pass.
5.  **Refactor:** Optimize code. No duplication. High readability.
6.  **Verify:** Run coverage report. Ensure 80%+ threshold.
7.  **Final Polish:** Pre-commit lint + test run.

## Test Types & Organization

- **Unit:** Functions, logic, components. Location: `src/**/*.test.tsx`.
- **Integration:** API endpoints, DB interactions. Location: `src/app/api/**/*.test.ts`.
- **E2E:** Critical user flows. Browser automation. Location: `e2e/*.spec.ts`.

## Implementation Patterns
See [refs/patterns.md](refs/patterns.md) for:
- Unit Test Templates (Jest/Vitest).
- API Integration Patterns.
- E2E Workflows (Playwright).
- Mocking Strategies (Supabase, Redis, OpenAI).

## Anti-Patterns
- Testing implementation details (test behavior instead).
- Brittle selectors (use semantic/data-testid instead).
- Inter-test dependencies (isolation is mandatory).
- Skipping tests for "simple" changes.
