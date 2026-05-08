# Contributing to skillforge

Skills are markdown files that give AI agents the context of your codebase
or domain: business rules, tables, conventions, gotchas. They are not
documentation of the code — think of them as what you'd tell someone new
to the team on day one.

## Recommended workflow

The goal is to make capturing knowledge as easy as possible:

1. **Brain-dump.** Drop your raw notes, drafts, or Slack threads into
   `notes/`.
2. **AI beautify.** Ask your agent (Claude / Gemini / Codex) to read your
   notes and create the skill:
   > "Use the `generate-skill-from-notes` skill to turn `notes/my-note.md`
   > into a new skill."
3. **Re-index.** Run `python3 scripts/regen_index.py`. This will:
   - Add the skill to `README.md`.
   - Update `skills/skillforge-help/refs/<category>.md`.
   - Inject the skill into matching personas (if `personas` is set in
     the frontmatter and the persona is declared in `skillforge.toml`).
4. **Human validation (critical).** Review what the AI generated. Add the
   context it can't infer: historical decisions, edge cases, tribal
   knowledge.
5. **Lint.** Run `./scripts/lint.sh`.

---

## Skill structure

### Directory and file
- Create at `skills/<skill-name>/SKILL.md`.
- Use kebab-case (e.g. `pricing-rules`).
- For large skills, split deep details into `refs/*.md`.

### Frontmatter (YAML)
Every `SKILL.md` must start with:

```yaml
---
name: skill-name             # must match the directory name
description: Use when...     # long-form trigger string for the AI
category: workflow           # must match a slug in skillforge.toml
short_description: ...       # short, human one-liner for indexes
personas: [pm, analyst]      # optional, slugs from skillforge.toml's [personas]
---
```

### Language
This template uses English; you can author your skills in any language —
the lint and index tooling don't care. Pick one and stick with it.

---

## What to document?

| Yes (context) | No (auto-generated docs) |
| :--- | :--- |
| Implicit rules and constraints | Self-explanatory API docs |
| Tables, joins, FKs | Source code pasted without explanation |
| "Why we did it this way" | Personal style preferences |
| Operational fallbacks and gotchas | State that changes daily |

## Validation

Before submitting a PR:

1. `python3 scripts/regen_index.py` has been run.
2. `./scripts/lint.sh` passes (validates frontmatter and catches index
   drift).
3. `./scripts/test.sh` passes (runs the install/uninstall/lint smoke
   tests).
