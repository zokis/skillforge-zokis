---
name: skillforge-help
description: Use when you need to navigate the local skill catalog or want to understand which categories exist in this repo.
short_description: Auto-generated catalog navigator for this repo.
category: meta
personas: ["devcore", "orquestra"]
---
# Skill Catalog (`skillforge-help`)

Use this skill to find which other skill in this repo is most relevant to
the task at hand. The catalog is auto-generated from the frontmatter of
every `skills/<name>/SKILL.md`, grouped by the categories declared in
`skillforge.toml`.

## Categories

The lists below live in `refs/` and are regenerated automatically — do
not edit them by hand. Only categories that have at least one skill are
emitted, so a fresh repo with no `library` skills won't ship a
`library.md` ref.

With the default `skillforge.toml`, you'll see:

- `refs/meta.md` — skills about this repo itself (e.g. this guide, the
  skill generator).

Add your own categories to `skillforge.toml` and they will appear here as
soon as a skill declares them.

## Tips

- The lists update only after running `python3 scripts/regen_index.py`.
  If you added a skill and it's not listed, run the script.
- The script also keeps `README.md` in sync. The lint check fails if the
  index drifts from the frontmatter.
- Skills can opt in to "personas" — meta-skills grouped by role.
  Configure persona slugs in `skillforge.toml`'s `[personas]` table to
  enable that feature; otherwise it's a no-op.
