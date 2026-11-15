# OpenCode integrations on Spica

Reference for the OpenCode agent setup managed by home-manager
(`home/programs/opencode/default.nix`). Covers the agent workflow, web search,
the GitHub MCP server, model economics, and secret handling.

## Web search

- Provider: **TinyFish** — `websearch.provider = "tinyfish"`, works without an
  API key.
- The Console workspace (Bitmosfera) pushes `websearch.provider = "opencode"`
  (hosted OpenCode Web Search, $0.01/search, billed to the workspace). The
  hosted endpoint returned HTTP 503 on 2026-11-07, so the local explicit
  provider is the active fallback; local config wins over the workspace
  default while it is set.
- Switch back: set `websearch.provider` to `"opencode"` (or delete the block)
  once the Console side is working.

## GitHub MCP server

- Official remote server: `https://api.githubcopilot.com/mcp/` (default
  toolsets: context, repos, issues, pull_requests, users).
- GitHub's auth server does not support dynamic client registration, so
  OpenCode's OAuth flow fails ("Incompatible auth server: does not support
  dynamic client registration"). Auth is a classic PAT with
  `oauth = false` and `Authorization: Bearer {env:GITHUB_PERSONAL_ACCESS_TOKEN}`.
- The PAT lives in the OpenCode service environment, never in the store or
  the repo: `opencode service set env GITHUB_PERSONAL_ACCESS_TOKEN ghp_...`
  (classic PAT, scope `repo`).

## Secrets policy

- Rule: no secret in `.nix` files — the Nix store is world-readable.
- Current approach: per-tool secret stores (`opencode service set env`).
- Pending: sops-nix (age-encrypted, decrypted to `/run/secrets` at
  activation) for machine-level secrets. Not yet added.

## Workflow

Stock OpenCode agents — no custom routing, no permission matrix, no step caps:

- **build** (default): the coding agent. Reads, edits, runs the verification
  commands from `AGENTS.md`, and commits finished work by default (`AGENTS.md`
  wins if the two ever disagree).
- **plan**: plans without editing project files. It may write OpenCode plan
  files when asked; shell commands stay permission-controlled.
- **general** / **explore** (subagents): research and search. The primary agent
  launches them itself when useful; they run in the background and report back.

`shift+tab` cycles primary agents, so a session can start in `plan` and switch
to `build` once the slices are agreed. A task is worked as slices: plan it,
build one slice, read `git diff`, commit (`type(scope): …`), repeat.

Agents inherit the session model; compaction runs on that same session model —
no agent or compaction model is pinned in the config. Compaction therefore
inherits that model's cost and limits, free-lane limits included, so a
free-model session can die at compaction, which the removed pin used to prevent.

## Context budget

Context handling is at the documented defaults, which means the keys are
deliberately **unset** in the config:

- `compaction`: `auto = true`, `keep.tokens = 15000`, `buffer = "15%"`. The
  buffer is the share of the context window kept free, so the default only
  compacts near the end of a 1M-token window, which is exactly the point — long
  windows stay usable without premature summaries.
- `tool_output`: 51 200 bytes / 2000 lines per result.

If context cost needs capping again, one change in
`home/programs/opencode/default.nix` does it: raise the `compaction.buffer`
percentage, since larger values compact earlier. The ~80% buffer this replaced
compacted at ~200K of a 1M window and was chosen because about 49% of context
spend was measured above 200K tokens; it makes a reasonable starting point.
Adding a `tool_output` block with `max_bytes` / `max_lines` below the default is
an independent, optional second lever.

## Diagnostics

LSP is not available to OpenCode here: V2 "accepts and preserves `lsp`
configuration, but it does not run language servers, expose LSP tools, or
produce LSP diagnostics". The config does not set `lsp` at all — V2 runs no
language servers either way, so there is nothing to flip; if a future V2 does
run them, an unset `lsp` would mean enabled, whereas the removed explicit
`false` meant off. Compiler feedback
therefore comes from project commands, which you or the agent runs before
reporting:

- Nix: `nix flake check`
- Svelte/TypeScript: `npm run check` (svelte-check) or `npm run build`
- estrato (Elixir): from `backend/`,
  `nix-shell ../shell.nix --run "mix precommit"` — the host has no `elixir` on
  PATH and the project does not use Docker. `elixir-ls` is wired into Helix and
  VSCodium for manual inspection, but OpenCode cannot reach it.

`next-ls` is irrelevant here: the frontends are Svelte/TypeScript, and nixpkgs
removed the package upstream.

## Model economics (Go Plus)

- Workhorse: `opencode-go/deepseek-v4.1-flash` — cheapest cached read in the
  Go catalog ($0.003/M off-peak) and the largest Go Plus allowance
  ($200/mo). It is the session model, and compaction runs on the session
  model, so summaries stay on it without a pin.
- `deepseek-v4-pro` is reserved for genuinely hard slices; its allowance is
  $60/mo and cache read is ~7x flash. One 380-turn pro session measured ~$5.
- Avoid long agentic sessions on glm-5.3 (non-flash), Grok 4.7, Kimi, or Qwen3.8
  Max: pricey cache read and $15-60 allowances. Fine for one-off questions only.
- Peak pricing (2x) is Mon-Fri 01:00-04:00 and 06:00-10:00 UTC — 21:00-00:00
  and 02:00-06:00 local (this machine is UTC-4). Work before 21:00 local is
  off-peak; marathon sessions running past 21:00 pay double on the tail.
- Free models are available for deliberate light use but are not used for
  real work (see Free models below).

## Free models

Two different free lanes — treat them very differently:

- **Go-lane free models** (`opencode-go/beam-free`, `opencode-go/longcat-2.5-free`,
  `opencode-go/iceman-contributor-free`): $0 and **unlimited** (limited-time
  promo), served through the Go subscription, consume no allowance. `beam-free`
  carries the full reasoning-variant set. These are the "free when I can"
  models — pick one at the start of a light chat or research session.
- **Free-tier models** (`opencode/deepseek-v4.1-flash-free`,
  `opencode/glm-5.3-flash-free`, …): separate tiny limits, a 200K window, and a
  32K output cap. On this machine they died mid-task ("Free usage limit
  reached", "Insufficient account funds" on a compaction request) and cost
  follow-up sessions. Never use them for long sessions or real work.
  They are now hidden entirely (see Model picker).

Policy: the session model stays `opencode-go/deepseek-v4.1-flash`. Agents
inherit it, and compaction writes its summaries with it because no compaction
model is pinned; free models are a deliberate session-start pick for light
work — never a pin, never a mid-session hop. Note:
`OPENCODE_DISABLE_FREE_MODELS=1` was considered and rejected because it hides
the unlimited Go-lane free models along with the fragile tier.

## Model picker

The picker stays minimal on purpose. Kept on `opencode-go`:
`deepseek-v4.1-flash` (workhorse), `deepseek-v4-pro` (hard slices),
`glm-5.3`, `glm-5.3-flash`, and the three unlimited free models (`beam-free`,
`longcat-2.5-free`, `iceman-contributor-free`). Hidden via
`providers.<provider>.models.<id>.disabled = true` in the Nix config:

- `opencode-go`: every other catalog entry, newest and older versions alike —
  the kimi, grok, qwen, gemini, gpt-luna, claude-haiku, step, hy, minimax, mimo,
  and muse families.
- `opencode` (the credit lane): the entire lane, all versions — the fragile
  `-free` tier, including the `deepseek-v4.1-flash-free` and `glm-5.3-flash-free`
  variants that previously died mid-task, plus pay-per-token credit duplicates
  of the Go models. A mispick there bills real credit, not allowance; the lane
  is redundant with the subscription.

Two lanes the config cannot prune:

- `openrouter` (126 models, rotates): remove the API key instead —
  `opencode auth logout openrouter` from a terminal — and `opencode auth login`
  again when an experiment needs it.
- `console-openrouter` (the Bitmosfera Console workspace gateway): arrives
  with the Console sign-in, which also carries the Go subscription — logging
  out of it would kill Go, so do not. Its `:free` entries can still surface in
  a "free" search; if that becomes annoying, review the workspace integrations
  in the Console.

Catalogs rotate: new models reappear as providers add them, and hiding a
family's newest model can unshadow an older sibling — both rounds disable older
versions too, so only genuinely new arrivals reappear. Hidden entries go stale
harmlessly. Re-enable any model by removing its ID from the disable list.

## Verify

- `opencode mcp list` → `✓ github connected`
- `opencode service get` → env keys present (values are not printed)
- `opencode api get /api/config` → effective merged config
- After `nix upgrade`: a new session starts on `build`, `shift+tab` cycles to
  `plan`, and the agent list contains no custom agents.
- After `nix upgrade`, the rendered config shows the tuning keys are gone:
  `node -e 'console.log(Object.keys(require(process.env.HOME+"/.config/opencode/opencode.json")))'`
  → no `tool_output`, `compaction`, `lsp`, or `agents` keys, and `autoupdate`
  is `false`.
- After `nix upgrade`: `/models` shows seven `opencode-go` entries; searching
  "free" returns the three unlimited ones, plus whatever `console-openrouter`
  still lists and `openrouter` until its API key is removed.
