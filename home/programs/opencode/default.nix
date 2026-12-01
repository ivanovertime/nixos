# home-manager owns opencode.json and the global AGENTS.md
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Wrapper pins both `node` and `npx` on PATH without polluting the user's
  # shell PATH (important when OpenCode Desktop starts outside a login shell).
  playwrightMcp = pkgs.writeShellApplication {
    name = "playwright-mcp";
    runtimeInputs = [ pkgs.nodejs ];
    text = ''
      exec npx -y @playwright/mcp@0.0.85 \
        --browser chrome \
        --executable-path ${pkgs.unstable.google-chrome}/bin/google-chrome-stable \
        --headless \
        "$@"
    '';
  };
in
{
  # GUI client for the same OpenCode engine (Electron).
  home.packages = [
    pkgs.unstable.opencode-desktop
  ];

  programs.opencode = {
    enable = true;
    package = pkgs.unstable.opencode;

    settings = {
      # Go flash workhorse: cheapest cache read in the Go catalog and the
      # largest Go Plus allowance. Change models by editing this file, not
      # via /models mid-session (a session pick overrides agent pins).
      model = "opencode-go/deepseek-v4.1-flash";
      # Deliberate deviation from the default (auto-update): home-manager owns
      # the package, so a self-update cannot write to the /nix/store binary.
      autoupdate = false;

      # TinyFish web search: works without an API key. The Console-hosted
      # "OpenCode Web Search" workspace default only applies while
      # websearch.provider is unset, so this also doubles as the fallback.
      websearch = {
        provider = "tinyfish";
      };

      providers = import ./disabled-models.nix;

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

          # Browser automation for UI checks. Local; drives the system Google Chrome
          # (the bundled playwright builds do not run on NixOS).
          playwright = {
            type = "local";
            command = [ (lib.getExe playwrightMcp) ];
          };

          # The real Chrome through the "OpenCode Browse" extension: the relay
          # (127.0.0.1:19988) starts on demand when an agent calls these tools,
          # and the paired extension reconnects to it. browse is not a Nix
          # package on purpose — it self-updates from its release channel, so
          # it lives in ~/.local/bin and only this MCP entry is managed here.
          # `browse install` wrote this same entry into opencode.json once
          # (2026-11-17) and the next home-manager activation wiped it; keep
          # it here so rebuilds stop doing that.
          browse = {
            type = "local";
            command = [
              "${config.home.homeDirectory}/.local/bin/browse"
              "mcp"
            ];
            cwd = config.home.homeDirectory;
            pool = true;
            environment.OPENCODE_BROWSER_RUNTIME = "auto-update";
          };
        };
      };
    };

    themes.kurotake = ./themes/kurotake.json;
    context = builtins.readFile ./context.md;
  };
}
