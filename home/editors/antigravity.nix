{ pkgs-unstable, ... }:

{
  # 26.05 still ships the 1.x package (as `antigravity`); unstable has the
  # 2.x IDE. The FHS wrapper is the same choice as vscodium.fhs here, so
  # extensions and the agent's browser tooling find system binaries.
  home.packages = [ pkgs-unstable.antigravity-ide.fhs ];
}
