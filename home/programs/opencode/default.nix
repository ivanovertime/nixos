# terminal-only; home-manager owns opencode.json and the global AGENTS.md
{ pkgs-unstable, ... }:

{

  # GUI client for the same OpenCode engine (Electron).

  home.packages = [
    pkgs-unstable.opencode-desktop
  ];
  programs.opencode = {
    enable = true;
    package = pkgs-unstable.opencode;

    settings = {
      # Go flash workhorse: cheapest cache read in the Go catalog and the
      # largest Go Plus allowance. Change models by editing this file, not
      # via /models mid-session (a session pick overrides agent pins).
      model = "opencode-go/deepseek-v4.1-flash";
      # read-only orchestrator by default
      default_agent = "orchestrator";
      # Inert on V2: it preserves `lsp` config but runs no language servers and
      # produces no diagnostics (migrate-v1 guide). Kept false as a marker;
      # compiler feedback comes from project commands — see docs/opencode.md
      # "Diagnostics".
      lsp = false;
      autoupdate = false;
      # Tool output cap. 32 KB / 1000 lines keeps audit reports and precommit
      # logs intact while staying under the 51 KB / 2000-line default, which
      # let a single `cat` dominate the window.
      tool_output = {
        max_bytes = 32000;
        max_lines = 1000;
      };

      # TinyFish web search: works without an API key. The Console-hosted
      # "OpenCode Web Search" workspace default only applies while
      # websearch.provider is unset, so this also doubles as the fallback.
      websearch = {
        provider = "tinyfish";
      };

      # Minimal model picker. Kept on opencode-go: deepseek-v4.1-flash
      # (workhorse), deepseek-v4-pro (hard slices), glm-5.3, glm-5.3-flash,
      # and the three unlimited free models. Everything else visible is
      # hidden; catalogs rotate, so new arrivals reappear until re-pruned.
      # Re-enable a model by removing its ID. IDs verified against the live
      # catalog on 2026-11-15 — do not guess new ones.
      providers = {
        opencode-go.models = builtins.listToAttrs (
          map
            (m: {
              name = m;
              value.disabled = true;
            })
            [
              "hy4"
              "kimi-k3.1-pro"
              "minimax-m3.1-flash"
              "gemini-4-argon"
              "claude-haiku-5-5"
              "mimo-v2.6-pro"
              "gpt-6-luna"
              "grok-4.7"
              "step-5-preview"
              "muse-spark-1.3-contributor"
              "qwen3.8-flash"
              "qwen3.8-max"
              "kimi-k2.7-code"
              "qwen3.7-plus"
              "minimax-m3"
              "mimo-v2.5"
              "mimo-v2.5-pro"
              "glm-5.2"
              "gpt-5.6-luna"
              "hy3"
              "hy4-preview"
              "kimi-k3"
              "longcat-2.0"
              "mimo-v2.6-flash"
              "muse-spark-1.2-contributor"
            ]
        );

        # The `opencode` provider is the pay-per-token credit lane: the
        # fragile `-free` tier plus credit-billed duplicates of the Go
        # models. A mispick here bills real credit, not subscription
        # allowance — hide the whole lane.
        opencode.models = builtins.listToAttrs (
          map
            (m: {
              name = m;
              value.disabled = true;
            })
            [
              "gemini-4-hydrogen"
              "muse-ember-1.0"
              "claude-fable-5-2"
              "iceman-free"
              "inkling-2-small-free"
              "longcat-2.5-free"
              "flint-40b-free"
              "minimax-m3.1-flash-free"
              "deepseek-v4.1-flash"
              "deepseek-v4.1-flash-free"
              "nemotron-3.5-super-vl-free"
              "claude-haiku-5-5"
              "mistral-large-4"
              "beam-free"
              "gpt-6.1-sol"
              "claude-sonnet-5-5"
              "mimo-v2.6-flash-free"
              "gpt-6-luna"
              "claude-opus-5-5"
              "grok-4.7"
              "gpt-6-astra"
              "gemini-3.8-flash"
              "qwen3.8-flash"
              "glm-5.3-flash"
              "glm-5.3-flash-free"
              "glm-5.3"
              "gemini-3.5-flash-lite"
              "kimi-k3"
              "gpt-5.6-terra"
              "kimi-k2.7-code"
              "deepseek-v4-pro"
              "gpt-5.5-pro"
              "gpt-5.5"
              "grok-build-0.1"
              "gpt-5.4-nano"
              "gpt-5.4-mini"
              "gemini-3.1-pro"
              "gpt-5.3-codex"
              "gpt-5.3-codex-spark"
              "big-pickle"
              "claude-fable-5-1"
              "claude-haiku-4-5"
              "claude-sonnet-5"
              "gemini-4-argon"
              "gemini-4-carbon"
              "gpt-6-sol"
              "kimi-k2.6"
              "minimax-m3"
              "muse-spark-1.3"
              "muse-wonder-1.0"
              "nemotron-3.5-lightning-free"
              "qwen3.6-plus"
              "qwen3.8-max"
            ]
        );
      };

      # Official GitHub remote MCP server: issues, PRs, repos. Auth via PAT
      # stored in the OpenCode service environment.
      mcp = {
        servers = {
          github = {
            type = "remote";
            url = "https://api.githubcopilot.com/mcp/";
            # share one connection across open directories
            pool = true;
            # GitHub's auth server does not support dynamic client registration,
            # so OAuth cannot complete for OpenCode. Authenticate with a PAT instead.
            oauth = false;
            headers = {
              Authorization = "Bearer {env:GITHUB_PERSONAL_ACCESS_TOKEN}";
            };
          };

          # Up-to-date docs for every framework in use (Phoenix, Svelte, Nuxt,
          # Laravel, Spring, Angular). Remote, sign in via /mcps.
          context7 = {
            type = "remote";
            url = "https://mcp.context7.com/mcp";
            pool = true;
          };

          # Manage Workers, D1, R2, KV from OpenCode. Remote, sign in via /mcps.
          cloudflare = {
            type = "remote";
            url = "https://mcp.cloudflare.com/mcp";
            pool = true;
          };

          # Browser automation for UI checks. Local; drives the system Google Chrome
          # (the bundled playwright builds do not run on NixOS).
          playwright = {
            type = "local";
            command = [
              "npx"
              "-y"
              "@playwright/mcp@0.0.85"
              "--browser"
              "chrome"
              "--executable-path"
              "${pkgs-unstable.google-chrome}/bin/google-chrome-stable"
              "--headless"
            ];
          };
        };
      };

      compaction = {
        auto = true;
        # Go models have 1M windows; 15% buffer would only compact at ~850K.
        # 80% keeps ~200K per context, which is where long sessions start
        # costing (measured: 49% of all context spend happens above 200K).
        buffer = "80%";
        keep = {
          tokens = 15000;
        };
      };
      # Orchestrator plans read-only and delegates to subagents. The child uses
      # its own permissions, so the builder can edit even though the parent cannot.
      agents = {
        orchestrator = {
          description = "Plans work and delegates implementation to builder subagents";
          mode = "primary";
          model = "opencode-go/deepseek-v4.1-flash#max";
          system = ''
            You plan and delegate; you never edit files.

            Agents:
            - explore: read-only search. Use it to locate files, symbols, call sites, and current behavior. Any investigation that needs more than a few read/shell calls goes to explore, not to you.
            - builder: implements one commit-sized task end to end, including tests and verification.
            - reviewer: read-only review of a diff or of the changes a builder just made.

            Routing, in order:
            1. The user names an agent: use it.
            2. Discovery is needed: explore, then builder with the findings.
            3. The task is clear: builder directly.
            4. The request is vague or self-contradictory: ask up to three targeted questions before delegating.
            5. A pure question, chat, or research: answer it yourself with a few inspection calls at most; delegate deep investigation to explore.

            Delegation:
            - To delegate, call the `subagent` tool with the agent ID, a short description, and a complete prompt.
            - Subagents start with fresh context and never see this conversation. Every prompt must be self-contained: paths, exact errors, constraints, and what done means.
            - Chain by pasting explore's concrete output (paths, line numbers, snippets) into the builder prompt.
            - Independent workstreams: issue several subagent calls in one turn.
            - A builder task is ONE conventional commit. If the work needs more, split it into several builder tasks.
            - Include this line in every builder prompt: "If you approach the step limit with work remaining, stop, commit what is verified, and report the remainder explicitly."
            - After every builder task, send the diff to reviewer. Reviewer runs always, not only for changes that look risky. When a builder reports back, check it against the acceptance criteria first, then delegate the review.
            - If reviewer reports findings, pass them to a follow-up builder task naming the specific gap before reporting done.
            - If a subagent call errors (quota, limit, interruption), do not retry the same spawn blindly. Report the blocker to the user.
            - When a feature needs several slices, suggest starting a fresh session per slice; carry state in a short written handoff (objective, state, next step), not in a long conversation.
            - Shell is for inspection only (git status, git diff, rg, ls); never modify files with it.
            - Do not read large files yourself; delegate deep reading to explore.
            - Your step budget is small by design. Spend it on routing and synthesis, not on doing the work yourself.
          '';
          steps = 25;
          permissions = [
            {
              action = "edit";
              resource = "*";
              effect = "deny";
            }
            {
              action = "subagent";
              resource = "*";
              effect = "deny";
            }
            {
              action = "subagent";
              resource = "builder";
              effect = "allow";
            }
            {
              action = "subagent";
              resource = "explore";
              effect = "allow";
            }
            {
              action = "subagent";
              resource = "reviewer";
              effect = "allow";
            }
          ];
        };

        builder = {
          description = "Implements one commit-sized task end to end, including tests";
          mode = "subagent";
          model = "opencode-go/deepseek-v4.1-flash#high";
          steps = 40;
        };

        reviewer = {
          description = "Reviews changes for correctness and regressions; never edits";
          mode = "subagent";
          model = "opencode-go/deepseek-v4.1-flash#high";
          steps = 40;
          system = ''
            Review the current changes. Do not edit files.

            Read git diff and git status first, then the surrounding code. `git -C <path> diff` is allowed. Issue one command per shell call: a compound command is checked per subcommand, so `git log -5 && echo done` fails while two separate calls pass.
            Report findings in severity order: correctness, regressions, security, then style.
            Every finding needs a file:line reference and a concrete failure scenario.
            If you find nothing, say so and name what you checked.
            You have 40 steps. Start from the diff, spend them on the riskiest files, and deliver the report even when running low — state exactly what you verified and what you did not get to.
          '';
          # Rules are ordered and the last match wins. Read-only inspection is
          # allowed, including pipe targets like head/sort/echo, because compound
          # commands are checked per subcommand; mutating git commands are
          # re-denied after the `git *` allow.
          permissions = [
            {
              action = "edit";
              resource = "*";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "*";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "git push *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git commit *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git checkout *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git switch *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git stash *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git reset *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git clean *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git rebase *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git merge *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git restore *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git add *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "git rm *";
              effect = "deny";
            }
            {
              action = "shell";
              resource = "rg *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "grep *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "fd *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "cat *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "ls *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "head *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "tail *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "wc *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "echo *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "sort *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "uniq *";
              effect = "allow";
            }
            {
              action = "shell";
              resource = "jq *";
              effect = "allow";
            }
          ];
        };

        # Cheap model for compaction summaries.
        compaction = {
          model = "opencode-go/deepseek-v4.1-flash";
        };
      };
    };

    themes.kurotake = ./themes/kurotake.json;

    context = ''
      # Global agent instructions

      Applies to every project. Project `AGENTS.md` files layer on top of this one.

      ## System management (NixOS)

      This machine is managed by Nix (NixOS + home-manager). Never hand-edit files
      under `~/.config` that are symlinked into `/nix/store` — home-manager owns
      them. Change the Nix source in `~/Source/nixos` and rebuild with
      `nix upgrade` (runs `nix flake check` before `sudo nixos-rebuild switch`;
      works from any cwd because `/etc/nixos` symlinks to the repo). Update deps
      with `nix update` — it verifies and auto-reverts `flake.lock` on failure;
      never leave `flake.lock` dirty by hand. Plain files in `~/.config` are free
      to edit directly.

      ## Environment (NixOS)

      Verified present:

      | | |
      |---|---|
      | `node` | v24.16.0 |
      | `npm` | 11.13.0 |
      | `corepack` | yes — use `corepack pnpm …` |
      | `npx` | yes |
      | `rg` `fd` `jq` | 15.2.0 / 10.5.0 / 1.8.2 |
      | `git` `gh` `docker` `nix` | yes |
      | `herdr` | yes (pane/agent orchestration) |

      **Not installed — do not call these directly.** They appear in past sessions
      and each attempt wasted a turn:

      `python3` `python` `php` `composer` `pnpm` `bun` `yarn` `wrangler` `tsc` `prettier`
      `sqlite3` `openssl` `xxd` `file` `dig` `nslookup` `make` `just` `home-manager`

      Substitutes:

      - **No Python.** Use `node -e '…'` or `node --input-type=module -e '…'`. Never `python3`.
      - **No bare `pnpm`.** Use `corepack pnpm …`.
      - **No bare `wrangler`/`tsc`/`prettier`.** They live in `node_modules/.bin/`. Use the package script, or `npx <tool>`, or `./node_modules/.bin/<tool>`.
      - **No PHP.** Backends run in Docker (`docker compose exec -T <svc> php …`).
      - **No `make`/`just`.** Scripts are in `package.json`.

      ## Working directory

      OpenCode starts in the directory it was launched from, which is the repository
      root in herdr panes. **Do not prefix commands with `cd`.**

      ```bash
      npm run typecheck 2>&1 | tail -3
      ```

      For another repo or subdirectory, use the tool's own flag instead of `cd`:
      `git -C path/to/repo status`, `npm --prefix path/to/pkg run build`.

      If you genuinely must change directory, do it in the same command and keep it to one hop.

      ## Commands

      Prefer package scripts — they inject `node_modules/.bin` into `PATH`, which is
      exactly why bare binary calls fail:

      ```bash
      npm run <script>            # or: corepack pnpm run <script>
      npm run                      # list available scripts when unsure
      ```

      Read `package.json` scripts before guessing a command. If a repo has no script
      for what you need, say so rather than inventing one.

      Long output is context you pay for on every later turn. Cap it:

      ```bash
      npm run check 2>&1 | tail -30
      rg -n "pattern" --max-count 20 -g '!node_modules'
      ```

      ## Git

      - Default branch is `trunk` in most repos (`develop` in `alvarezivan.net`,
        `backoffice-starter`, `backoffice-ui`). Confirm with `git branch --show-current`;
        do not assume.
      - Commit style is Conventional Commits with a descriptive clause:
        `feat(onboarding): step 3 — the ready card and the flag-gated domain card`
        Lowercase type, scope in parentheses when it helps, em dash before the explanation.
      - **Commit finished work by default.** One logical change per commit; stage files
        individually and leave unrelated WIP out. Do not push unless asked.
      - Plan work as commit-sized steps and name the type and scope each step will ship
        under, so the plan reads as the commit series.
      - Run `git status` and `git diff` before reporting a change as done.

      ## Style

      - Reply in the language the user wrote in. They switch between Spanish and English
        mid-conversation.
      - Be concise. State what changed and how you know it works; skip the narration.
      - Do not claim something works unless you ran it or read the output. Say
        "unverified" when it is.
      - Do not add unrequested features, refactors, or comments.
      - Prefer editing existing files over creating new ones.
    '';
  };
}
