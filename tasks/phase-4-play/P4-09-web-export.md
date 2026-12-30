# P4-09: Web export and GitHub Pages

**Create or edit only:** `export_presets.cfg`, `.github/workflows/pages.yml`

## Web preset
Add a preset to `export_presets.cfg` with exactly these settings:
- name `Web`, platform `Web`
- export_path `build/web/index.html`
- exclude_filter `tests/*,tools/*,docs/*,tasks/*`
- `variant/thread_support=false`
- `variant/extensions_support=false`

Also: add `build/` to `.gitignore`, and create `build/.gdignore` locally so Godot never imports the build output. These are the only other files this task may touch.

## GitHub Pages workflow
Create `.github/workflows/pages.yml`:
- Trigger on push to `main` and on manual dispatch (`workflow_dispatch`).
- Permissions: `contents: read`, `pages: write`, `id-token: write`.
- The deploy job uses `environment: github-pages`.
- Steps, in order:
  1. `actions/checkout@v7`
  2. Download Godot 4.7.2-stable (Linux x86_64) and its export templates from the godotengine/godot GitHub release. Put the templates in `~/.local/share/godot/export_templates/4.7.2.stable/` and make the editor available as `godot` on PATH.
  3. `mkdir -p build/web`
  4. `godot --headless --path . --import`
  5. `godot --headless --path . --export-release Web build/web/index.html`
  6. `actions/configure-pages@v6`
  7. `actions/upload-pages-artifact@v5` with path `build/web`
  8. `actions/deploy-pages@v5`

## Human step
In the repository: Settings > Pages > Source = "GitHub Actions".

## Human check
- [ ] The live URL loads
- [ ] Keyboard controls work
- [ ] One full match finishes
- [ ] The browser console has no errors

## Done when

1. `python tools/rr.py check P4-09` prints `PASS P4-09`.
2. STOP. Tell the human what to look at. Only the human runs `python tools/rr.py approve P4-09`.