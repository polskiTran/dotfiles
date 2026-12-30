# Agent First-Run Setup

Runbook for a coding agent bootstrapping a fresh machine (Linux / WSL2 / macOS) from this dotfiles repo. Check what is already installed before modifying existing files, and never overwrite credentials or auth state.

## 1. Link global instructions and Claude settings

Run `./bootstrap.sh` from the dotfiles repo root to link `AGENTS.md` (shared across Claude Code, Codex, and Gemini/Antigravity), Claude's `settings.json`, and shell/mise configs.

Manual fallback if bootstrapping only agent configs:

```bash
DOTFILES_AGENTS="$(cd "$(dirname "$0")" && pwd)" # or /path/to/dotfiles/agents

mkdir -p ~/.claude ~/.codex ~/.gemini/config

ln -sfn "$DOTFILES_AGENTS/AGENTS.md" ~/.claude/CLAUDE.md
ln -sfn "$DOTFILES_AGENTS/AGENTS.md" ~/.codex/AGENTS.md
ln -sfn "$DOTFILES_AGENTS/AGENTS.md" ~/.gemini/GEMINI.md
ln -sfn "$DOTFILES_AGENTS/claude/settings.json" ~/.claude/settings.json
```

If any target already exists as a regular file with local changes, diff it before replacing.

## 2. Verify core runtimes

Global instructions expect these on `PATH`:

- **Node ≥ 22** and **`pnpm`** (via `mise`)
- **`uv`** for Python (`AGENTS.md` forbids bare `python`/`pip`)
- **`gh`** (GitHub CLI) for issues and PRs

Check with:

```bash
node -v && pnpm -v && uv --version && gh --version
```

## 3. Install `agent-browser`'s browser binary

`agent-browser` itself is installed via `mise` (`shell/mise/config.toml`). On a fresh machine, download its Chromium binary once:

```bash
agent-browser install
```

Smoke-test that Chrome launches cleanly:

```bash
agent-browser --session first-run-smoke open "data:text/html,<title>OK</title><h1>OK</h1>"
agent-browser --session first-run-smoke snapshot -i
agent-browser --session first-run-smoke close
```

### `agent-browser` quirks on Linux / WSL2
- **Missing shared libraries:** if launching Chrome fails with `error while loading shared libraries`, run `sudo agent-browser install --with-deps`.
- **Fallback browser binary:** if `agent-browser install` cannot run, you can point `AGENT_BROWSER_EXECUTABLE_PATH` at an existing Playwright Chromium binary, but `agent-browser install` is preferred to avoid outdated-Chromium warnings.
- **Session isolation:** always pass `--session <name>` (generate a stable worktree name with `agent-browser session id --scope worktree --prefix task`) on every command. The default unnamed session is shared across all agents on the machine and persists across conversations. Always run `agent-browser --session <name> close` when done.
- **Network response bodies:** `agent-browser network requests` lists status codes only; fetch a response body with a second call `agent-browser network request <id>`.

## 4. Install global skills

Install the `agent-browser` skill globally for Claude Code, Codex, Gemini CLI, and Antigravity:

```bash
npx -y skills add vercel-labs/agent-browser --skill agent-browser -g -a claude-code codex gemini-cli antigravity -y
```

Verify the symlinks landed in `~/.agents/skills/agent-browser`, `~/.claude/skills/agent-browser`, and `~/.gemini/config/skills/agent-browser` (Codex reads `~/.agents/skills` directly).

Optional skills used on this machine (install if working with Railway):
- `use-railway` in `~/.agents/skills/`, `~/.claude/skills/`, `~/.codex/skills/`, and `~/.gemini/config/skills/`.

### Skill & plugin quirks
- **Discovery stub:** `~/.agents/skills/agent-browser/SKILL.md` is a discovery stub, not the full command reference. Run `agent-browser skills get core` once to read the CLI-version-matched guide.
- **Tool-preference conflict:** the upstream `agent-browser` skill description says to prefer `agent-browser` over built-in browser tools. `AGENTS.md` takes precedence:
  - **Playwright** (or the project's verification harness) for deterministic multi-viewport sweeps, regression tests, and CI.
  - **`agent-browser`** for agent-side interactive exploration and live debugging.
  - **T3 `preview_*`** when the user wants to see or drive the live page together.
- **Claude Code plugins:** `claude/settings.json` enables `pstack@cursor-plugins`, `mattpocock-skills@mattpocock`, `cloudflare@cloudflare`, and `railway@railway-skills` via `extraKnownMarketplaces`. Linking `settings.json` declares them, but Claude Code still needs network/GitHub access on first launch (or `/plugin` sync) to download their caches into `~/.claude/plugins/`.

## 5. Playwright & project-level browser quirks

Playwright is normally installed per project (not globally). When bootstrapping a repo that uses Playwright:

```bash
pnpm install
pnpm exec playwright install --with-deps chromium
```

- **WebKit on Linux / WSL2:** `pnpm exec playwright install webkit` downloads the binary, but it will **not** launch until OS dependencies are installed (`sudo pnpm exec playwright install-deps webkit`, covering `libwebkitgtk-6.0`, `libgtk-4`, `libsoup-3.0`, `libWPEWebKit-2.0`, `libgst*`, `libflite*`).
- **Scratch scripts & module resolution:** running ad-hoc Node scripts from `/tmp` with `import 'playwright'` fails with `ERR_MODULE_NOT_FOUND` unless you run from inside the project or set `NODE_PATH=<repo>/node_modules`.
- **Fresh git worktrees (T3 Code):** new worktrees do not inherit `node_modules` or untracked local skills. Run `pnpm install` before invoking browser verification scripts, and watch for hardcoded localhost ports colliding across concurrent worktrees.
- **Resource contention:** running Playwright browser suites in parallel with multi-viewport sweeps on WSL2 can trigger `Target page, context or browser has been closed` timeouts. Run browser suites serially or when the machine is idle.

## 6. T3 Code quirks

- **Shared browser (`preview_*`):** T3's system prompt forbids calling `preview_*` unasked to self-verify edits. Use `preview_*` when the user asks to view/drive a live tab together; `aria-ref` locators expire on navigation or DOM updates—take a fresh `preview_snapshot` or use CSS selectors when stale.
- **Sudo inside T3:** never ask for a `sudo` password in chat; use T3's `request_secret` tool (`delivery: "file"`).

## 7. Verification checklist

Before reporting first-run setup complete, verify:

- [ ] `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, and `~/.gemini/GEMINI.md` match `agents/AGENTS.md`
- [ ] `~/.claude/settings.json` matches `agents/claude/settings.json`
- [ ] `which agent-browser` resolves and the data-URL smoke test passes without shared-lib errors
- [ ] `agent-browser` skill is present in `~/.agents/skills/agent-browser`, `~/.claude/skills/agent-browser`, and `~/.gemini/config/skills/agent-browser`
- [ ] `node`, `pnpm`, `uv`, and `gh` are on `PATH`
