---
name: generate-skill-from-notes
description: Use when you receive raw notes, brain-dumps, or prose with team/domain context that should become one or more skills (SKILL.md) in this repo
short_description: Turn raw notes or brain-dumps into well-formed SKILL.md files.
category: meta
---

# Generate a Skill from Notes

## Overview

Convert raw, unstructured notes into curated `SKILL.md` files for this
repo. Notes are usually messy — they mix topics, contradict themselves,
have no structure. Curation is the job: separate topics, write a tight
`description` that triggers reliably, cut the noise, keep only the context
the agent can't infer from the code.

## When to use

- The user points to a note file (e.g. `notes/business.md`) and asks you
  to "generate a skill" / "turn this into a skill".
- The user pastes a brain-dump and wants it archived as a skill.
- An existing `SKILL.md` has grown too large and a section should become a
  separate skill.

## Process

1. **Read the source.** Don't infer from the file name — read everything.
2. **Decide topic boundaries.** A note often covers multiple topics that
   should become separate skills (e.g. business model + pricing pipeline =
   two skills). Treat boundary as your first decision.
3. **Estimate size and structure.** Count distinct sub-domains and
   estimate the size of the resulting `SKILL.md`. If it crosses the
   threshold (see "When to split into `refs/`" below), plan for `SKILL.md`
   + `refs/`.
4. **For large notes (>300 lines resulting or >5 sub-domains):
   brainstorm the structure before writing.** Propose: skill name,
   `description`, list of `refs/<domain>.md` with sub-topic → file mapping.
   **Ask which categories the skill belongs to** (slugs declared in
   `skillforge.toml`) and **which personas, if any** (slugs from
   `[personas]`). Wait for the user to confirm before implementing.
5. **For small notes:** propose `name`, a one-line `description`
   ("Use when...") and a `short_description`. **Suggest the relevant
   `category` and personas** (if your repo has them configured). Use
   `templates/SKILL.md` as the starting point.
6. **Show the proposal to the user.** Don't write to disk yet. Wait for
   approval or adjustments.
7. **When approved, implement:**
   - Create `skills/<name>/SKILL.md` (and `refs/*.md` if applicable). The
     frontmatter must include `name`, `description`, `category` (required),
     and `short_description` (one line). `personas` is optional.
   - Run `python3 scripts/regen_index.py` to update `README.md`, the
     `skillforge-help/refs/`, and any persona injections automatically.
   - Run `./scripts/lint.sh` (also validates that the indexes are in sync).
   - Move the source to `notes/.archive/YYYY-MM-DD-<original-name>`.
     Preserve, don't delete — re-curating is common.
   - **Don't commit.** Leave everything in the working tree and inform the
     user — they decide when and on which branch to commit.
8. **If the source is too thin** (one real sentence): tell the user, don't
   pad. A missing skill is better than a vague one.

## When to split into `refs/`

Default: keep everything in `SKILL.md`. Consider `refs/` when:

- The resulting `SKILL.md` would exceed **~300 lines**.
- The note covers **>5 distinct sub-domains** that will be consulted
  separately (e.g. catalog of events by domain, table catalog by model).
- Some readers need pieces others don't — the agent skips `refs/` when the
  task doesn't ask for that detail.

When splitting, the standard structure is:

```
skills/<name>/
├── SKILL.md          # high-level: context + conventions + index of refs
└── refs/
    ├── <domain_1>.md
    ├── <domain_2>.md
    └── ...
```

The `SKILL.md` should have:
- Overview + scope (what it is, what it isn't).
- Critical conventions every reader needs.
- Common usage / query patterns.
- **Linked index** of `refs/<domain>.md` files with one-line description each.
- Where to find more (source code, dashboards, etc.).

Small sub-domains can be consolidated into a single `refs/other.md` —
don't force one file per micro-domain.

## Required frontmatter

```yaml
---
name: <skill-name>             # matches the directory
description: Use when ...      # long-form trigger
category: <slug>               # required; must match skillforge.toml
short_description: ...         # optional, one line for indexes
personas: [<slug>, <slug>]     # optional; only if your repo has personas
---
```

The categories your repo accepts are defined in `skillforge.toml`. The
default config ships three (`workflow`, `library`, `meta`); add or
remove as you see fit.

`short_description` is optional. If absent, `description` is used in
indexes — works, just verbose. Worth filling when `description` is over
~150 characters.

If your repo defines personas in `skillforge.toml`, suggest the relevant
slugs in the skill's frontmatter; otherwise leave the field out.

## Checklist when creating a new skill

- [ ] `skills/<name>/SKILL.md` created, frontmatter complete (with
      `category`).
- [ ] `refs/*.md` created if applicable.
- [ ] `python3 scripts/regen_index.py` ran (updates README + refs + any
      persona injections).
- [ ] `./scripts/lint.sh` passes (includes index-sync check).
- [ ] If the repo has personas, the relevant ones are listed in the
      skill's `personas:` field.
- [ ] Source moved to `notes/.archive/YYYY-MM-DD-<original-name>`.
- [ ] Working tree ready — **the user decides when to commit**.

## Quick reference

| Situation | What to do |
|-----------|------------|
| One well-defined topic | One skill (`SKILL.md` only) |
| Two clear topics in the same note | Propose two skills, ask before splitting |
| One topic but >5 sub-domains or >300 lines | One skill with `refs/` (brainstorm the split first) |
| Vague / short note | Push back: "this is too thin — expand or skip" |
| A `SKILL.md` already exists for this topic | Edit the existing one instead of creating a new one |

## What goes where

- **`description`** = trigger conditions, nothing else. Never summarize
  the skill's own workflow. Start with "Use when...".
- **`SKILL.md` body** = context the agent can't infer from the code:
  tables, business rules, gotchas, fallbacks, historical decisions. **Keep
  it high-level when there's a `refs/`.**
- **`refs/<domain>.md`** = deep detail consulted on demand (long catalogs,
  type lists, detailed schemas).
- **Doesn't go anywhere:** code documentation that's already
  self-evident, state that changes weekly, personal preferences.

## Common errors

- **Generating one skill from a note that should become two.** A note that
  mixes "business model" with "pricing pipeline" → two skills, not one.
- **Echoing the note literally.** Curation is the point: cut tangents,
  restructure for findability. If the note has Python code (e.g. a Django
  class), turn it into a markdown table of fields / indexes — more useful
  to the agent.
- **A `description` that summarizes the workflow** ("Use when generating
  SQL — this skill teaches you joins"). Wrong. Just say *when*: "Use when
  writing queries against `<dataset>.<table>`".
- **Deleting the input** after generating the skill. Archive, always.
- **Forgetting to run `regen_index.py`.** Without it, the README and
  `skillforge-help/refs/` drift — lint catches this, but if you forget and open a
  PR, CI will fail. Run it right after creating the skill.
- **Forgetting `category` in the frontmatter.** `regen_index.py` skips
  skills without `category` (with a warning). May be why "my new skill
  doesn't show up in the index".
- **Forcing everything into `SKILL.md` when the note is large.** If it
  passes 300 lines or has many sub-domains, split into `refs/`.
- **Committing during generation.** Leave the work in the working tree
  and let the user decide when / on which branch to commit.

## Where files live

- Source notes: `notes/<anything>.md` (gitignored)
- Generated skills: `skills/<name>/SKILL.md` (committed via PR)
- Detailed refs: `skills/<name>/refs/<domain>.md` (committed via PR)
- Archived sources: `notes/.archive/YYYY-MM-DD-<original-name>` (gitignored)
