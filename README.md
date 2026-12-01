# cadtobom.dev

The website and installers for [cad-to-bom](https://github.com/moaazsidat/cad-to-bom), served by a Cloudflare Worker.

| Path | What it serves |
| --- | --- |
| `public/index.html` | The landing page. |
| `public/install.sh` | `curl -fsSL https://cadtobom.dev/install.sh \| sh` (macOS, Linux). |
| `public/install.ps1` | `irm https://cadtobom.dev/install.ps1 \| iex` (Windows). |
| `public/skill/SKILL.md` | The agent skill the installers put in place. A copy of `skills/cad-to-bom/SKILL.md` in cad-to-bom. |
| `public/brand/` | The logo, copied from cad-to-bom's `brand/`. |
| `src/index.js` | Serves the installers as plain text, and `/install` by user agent; everything else is static. |

The installers make sure uv is installed, install or upgrade `cad-to-bom` with `uv tool install --upgrade`, and copy the skill into `~/.claude/skills`, `~/.codex/skills` and `~/.agents/skills` where those folders exist.

## Working on it

```bash
scripts/sync.sh ../cad-to-bom     # refresh the logo and skill from a cad-to-bom checkout
npx wrangler dev                  # http://localhost:8787
npx wrangler deploy               # cadtobom.dev and www.cadtobom.dev (www redirects)
```
