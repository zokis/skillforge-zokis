---
name: brainstorm-coding
description: Use BEFORE starting any feature, component, or behavior change. This is a mandatory pre-implementation phase to extract intent, define constraints, and validate architecture. Prohibits any code or implementation skills until the design is explicitly approved.
category: ideation
short_description: Mandatory pre-implementation design and architecture protocol.
personas: ["devcore"]
---

# Brainstorm Coding (Design-First Protocol)

Rigorous pre-implementation protocol. The goal is to ensure that intent, constraints, and architecture are validated before any line of code is written.

## Fundamental Guidelines

- **Trigger:** ALWAYS activate before starting a new feature, behavior change, or configuration modification.
- **Code Block:** It is forbidden to invoke implementation skills or generate code/scaffolding until the design is explicitly approved.
- **Output:** A validated specification document (`docs/specs/YYYY-MM-DD-<topic>-design.md`).

## Protocol Process

1.  **Context Scanning:** Read files, docs, and recent commits. Map the current state.
2.  **Iterative Clarification:** Ask **one question at a time**. Focus on purpose, constraints, and success criteria. Continue until the scope is locked.
3.  **Approach Proposals:** Present 2-3 technical options with trade-offs. Give an explicit recommendation with justification.
4.  **Design Review:** Present the architecture, components, and data flow. Await explicit approval for each section.
5.  **Spec Writing:** Save the specification in Markdown. Perform a self-review to avoid placeholders or contradictions.
6.  **Transition:** Only after final user approval, invoke the execution/writing plan.

## Design Rules (Zokis' Standards)

- **YAGNI:** Ruthlessly strip non-essential features.
- **Isolation:** Single responsibility per unit. Explicit interfaces.
- **Legacy Respect:** Follow existing patterns. Fix only what blocks the current goal (no unrelated refactoring).
- **Scope Control:** If the file grows too large, split it. Smaller units = more reliable edits.

## Anti-Patterns (Fatal Errors)

- Ignoring design because it's a "simple task".
- Skipping the explicit approval step.
- Generating code prematurely.
- Asking multiple questions in a single prompt.
