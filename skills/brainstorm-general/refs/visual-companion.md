# Visual Companion

Browser-based visual brainstorming for layout, mockups, diagrams, and spatial comparisons.

## When to Use
- UI mockups, wireframes, layouts, architecture diagrams, and visual comparisons.
- Spatial relationships and design polish.
- Questions where seeing the option is materially better than reading about it.

## When Not to Use
- Requirements, scope, tradeoff lists, or purely conceptual A/B/C questions.
- Technical decisions and clarifying questions that do not benefit from a visual surface.
- Any UI topic that is only textually interesting. Ask whether seeing it actually helps.

## Flow
1. Check whether the next question is visual.
2. If yes, offer the companion in its own message.
3. Start the local server with `scripts/start-server.sh --project-dir /path/to/project`.
4. Save `screen_dir` and `state_dir` from the startup JSON.
5. Write HTML fragments into `screen_dir`.
6. Ask the user to open the URL and click choices if needed.
7. On the next turn, read `state_dir/events` and continue from the selection.
8. Stop the session with `scripts/stop-server.sh $SESSION_DIR` when done.

## Server Lifecycle
- `scripts/start-server.sh` creates a session under `.skillforge/brainstorm/` when `--project-dir` is used.
- The startup JSON includes `screen_dir` and `state_dir`.
- `state_dir/server-info` is the source of truth for the active session.
- `state_dir/server-stopped` means the session is over and should be restarted.
- Sessions under `/tmp` are ephemeral; sessions under the project directory persist.

## Routing Rules
- Browser: mockups, wireframes, layouts, architecture diagrams, visual comparisons, and spatial relationships.
- Terminal: scope, requirements, conceptual alternatives, tradeoff lists, technical decisions, clarifying questions.
- If the question is "Would seeing this help?" choose the browser only when the answer is clearly yes.

## HTML Rules
- Write content fragments only; do not include `<html>` unless full control is needed.
- The server wraps fragments with `scripts/frame-template.html`.
- Use semantic filenames such as `layout.html`, `visual-style.html`, or `platform.html`.
- Never reuse filenames for new screens; create `-v2`, `-v3`, and so on for iterations.
- Keep 2 to 4 options per screen.

## Content Fragments
Supported patterns include:
- `.options` for single-select or multi-select choices.
- `.cards` for design cards or visual alternatives.
- `.mockup` for preview containers.
- `.split` for side-by-side comparisons.
- `.pros-cons` for direct tradeoff review.

## Browser Events
- Clicks are recorded in `state_dir/events` as JSON lines.
- The last click is usually the current selection.
- If there is no events file, rely on terminal feedback only.

## Cleanup
- Use `scripts/stop-server.sh $SESSION_DIR` to end the session.
- Keep project-backed sessions in `.skillforge/brainstorm/` for later review.
- Let ephemeral `/tmp` sessions disappear on stop.

## Reference Files
- `scripts/server.cjs` — HTTP + WebSocket server.
- `scripts/start-server.sh` — session launcher.
- `scripts/stop-server.sh` — session terminator.
- `scripts/frame-template.html` — HTML shell around fragments.
- `scripts/helper.js` — browser-side event bridge and selection handling.
