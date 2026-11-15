# OpenCode integrations on Spica

Reference for the OpenCode agent setup managed by home-manager
(`home/programs/opencode/default.nix`). Covers web search, the GitHub MCP
server, and secret handling.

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

## Orchestration loop

- The primary agent is the orchestrator (25 steps): routes, never edits.
  Discovery goes to `explore`; implementation to `builder`; every builder task
  is followed by `reviewer` — always, not only for risky changes. Reviewer
  findings go back to a follow-up builder task before work is reported done.
- A builder task is one conventional commit (40 steps). Near the step limit
  with work remaining, the builder stops, commits what is verified, and reports
  the remainder; the orchestrator spawns the follow-up.
- Subagent spawns that error (quota, limit, interruption) are reported to the
  user, not retried blindly.
- Start a fresh session per feature slice; carry state in a short written
  handoff (objective / state / next step) instead of a long conversation.

## Context budget

- `compaction.buffer = "80%"`: Go models have 1M-token windows; the default 15%
  would only compact at ~850K, which sessions never reach. 80% compacts around
  200K. Measured on this machine: ~49% of all context tokens were spent while
  context exceeded 200K.
- `keep.tokens = 15000` recent tokens stay verbatim beside the summary.
- `tool_output` capped at 32 KB / 1000 lines per result.

## Diagnostics

LSP is not available to OpenCode here: V2 "accepts and preserves `lsp`
configuration, but it does not run language servers, expose LSP tools, or
produce LSP diagnostics". The config keeps `lsp = false` as a marker — flipping
it changes nothing. Compiler feedback therefore comes from project commands,
which the builder runs before reporting:

- Nix: `nix flake check`
- Svelte/TypeScript: `npm run check` (svelte-check) or `npm run build`
- estrato (Elixir): from `backend/`,
  `nix-shell ../shell.nix --run "mix precommit"` — the host has no `elixir` on
  PATH and the project does not use Docker. `elixir-ls` is wired into Helix and
  VSCodium for manual inspection, but OpenCode cannot reach it.

`next-ls` is irrelevant here: the frontends are Svelte/TypeScript, and nixpkgs
removed the package upstream. Verification is the builder's job; the reviewer's
permissions allow no build commands.

## Model economics (Go Plus)

- Workhorse: `opencode-go/deepseek-v4.1-flash` — cheapest cached read in the
  Go catalog ($0.003/M off-peak) and the largest Go Plus allowance
  ($200/mo). Orchestrator, builder, reviewer, and compaction all default to it.
- `deepseek-v4-pro` is reserved for genuinely hard slices; its allowance is
  $60/mo and cache read is ~7x flash. One 380-turn pro session measured ~$5.
- Avoid long agentic sessions on glm-5.3 (non-flash), Grok 4.7, Kimi, or Qwen3.8
  Max: pricey cache read and $15-60 allowances. Fine for one-off questions only.
- Peak pricing (2x) is Mon-Fri 01:00-04:00 and 06:00-10:00 UTC — 21:00-00:00
  and 02:00-06:00 local (this machine is UTC-4). Work before 21:00 local is
  off-peak; marathon sessions running past 21:00 pay double on the tail.
- Free models are available for deliberate light use but never pinned for
  agents (see Free models below).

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
  follow-up sessions. Never use them for builder/reviewer work or long sessions.
  They are now hidden entirely (see Model picker).

Policy: agents stay pinned to `opencode-go/deepseek-v4.1-flash` (with `#high`
variants where configured); free models are a deliberate session-start pick
for light work — never a pin, never a mid-session hop. Note:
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
- After `nix upgrade`: spawn any builder task and confirm the orchestrator sends
  it to reviewer, and that reviewer can run `git -C <path> diff` and `git show`
  without permission denials.
- After `nix upgrade`: `/models` shows seven `opencode-go` entries; searching
  "free" returns the three unlimited ones, plus whatever `console-openrouter`
  still lists and `openrouter` until its API key is removed.
