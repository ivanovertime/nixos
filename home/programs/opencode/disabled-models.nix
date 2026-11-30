# Minimal model picker. Kept on opencode-go: deepseek-v4.1-flash
# (workhorse), deepseek-v4-pro (hard slices), glm-5.3, glm-5.3-flash,
# and the three unlimited free models. Everything else visible is
# hidden; catalogs rotate, so new arrivals reappear until re-pruned.
# Re-enable a model by removing its ID. IDs verified against the live
# catalog on 2026-11-15 — do not guess new ones.
let
  disableAll =
    models:
    builtins.listToAttrs (
      map (m: {
        name = m;
        value.disabled = true;
      }) models
    );
in
{
  opencode-go.models = disableAll [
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
  ];

  # The `opencode` provider is the pay-per-token credit lane: the
  # fragile `-free` tier plus credit-billed duplicates of the Go
  # models. A mispick here bills real credit, not subscription
  # allowance — hide the whole lane.
  opencode.models = disableAll [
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
  ];
}
