# sharadox-white-color-theme-visual-studio-code

Sharadox White, the user's minimalist light color theme for VS Code, published on the Visual Studio Marketplace as
`Sharadox.sharadox-white-color-theme-visual-studio-code`. Repo: `github.com/Sharadox/sharadox-white-color-theme-visual-studio-code`
(public, Sharadox Verifiable Source License 0.1.0). It mirrors Sharadox Black
(`Sharadox/sharadox-black-color-theme-visual-studio-code`, the original): same keys, black and white swapped.

## Rules
- **Sharadox org: hands off.** Change only this repo, never org settings, rulesets or other repos.
- Branch flow: `<task>.development` is squash-merged into `development`, and `development` is merged into `index`
  through a PR that needs the **Branch flow** and **Verify** checks. Commit on the task branch without asking; merge
  only with the user's permission; delete the task branch right after it is merged into `development`.
- **Publishing:** only `index` publishes (`.github/workflows/publish.yml`, Marketplace Trusted Publishing policy
  "Release workflow White", no token). A version is published once, so every release bumps `version` in
  `package.json` and adds a `CHANGELOG.md` entry on the task branch.
- Run `test/index.sh` before committing: JSONC parse, valid colors, no old values, exact package contents and a
  `vsce package`.
- Style: tabs (YAML: 2 spaces), `·` as text separator, commit messages are one past-tense sentence ending with a
  period. Commit email: `39776725+MicaelPiresCom@users.noreply.github.com`.

## Palette (mirror of Black)
- Highlights, borders, selections and find matches: black at 15% (`#00000026`), in the editor and the terminal.
- Floating surfaces (menus, command palette, widgets, notifications): white at 85% (`#FFFFFFD9`). Pages stay opaque
  `#FFFFFF`. The button separator is white at 15% (`#FFFFFF26`) on the black buttons (the original dark value was a leftover; user-checked 2026-12-02).
- Text `#000000`; secondary text and icons `#5E5E5E` (mirror of Black's `#A1A1A1`).
- No custom colors: the few colored values (gutter marks, inline chat diff) and the syntax token colors (Light+) are as
  in the original theme, on purpose.
