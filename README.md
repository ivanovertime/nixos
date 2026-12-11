<h1 align="center">NixOS Configuration</h1>

<p align="center">
  <a href="https://github.com/ivanovertime/nixos/actions/workflows/ci.yml"><img src="https://github.com/ivanovertime/nixos/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
</p>

Declarative NixOS 26.05 + Home Manager flake for my daily-driver laptop (`spica`) — GNOME desktop on Wayland, AMD hardware. Everything from kernel parameters and power management to editors, services, and custom binary packages is versioned in Git and gated by CI.

## Highlights

- **GNOME on AMD, Wayland-first**: GDM + GNOME Shell, `rclone`-mounted Google Drive, `NIXOS_OZONE_WL` keeping Electron apps native, AMD APU scanout workarounds, PipeWire audio, and custom Tela icon aliases.
- **Event-driven power & memory tuning**: `udev` + `systemd` power-profile and backlight switching on AC/battery events, Lenovo EC 80% charge-limit CLI (`battery-charge`) with a scoped sudo rule, `suspend-then-hibernate`, zram + swap, and `earlyoom` to protect the compositor under heavy dev loads.
- **Reproducible packaging & services**: Custom derivations (`autoPatchelfHook`, `dlopen` `runtimeDependencies`) for local tools, `rclone` Google Drive mount guarded by `ConditionPathExists` (GNOME 50 dropped Drive from Online Accounts), Tailscale SSH, and Docker with local log driver + weekly pruning.
- **Gated upgrades**: `nix update` bumps inputs, runs `nix flake check`, and auto-reverts `flake.lock` on failure; pre-push hooks and GitHub Actions run the same format + full system/home build checks.
- **Automatic upkeep**: Weekly store GC (`>14d`), store deduplication on write, 500 MB journal cap, and the last 10 boot generations kept.

## Layout

| Path | Responsibility |
| --- | --- |
| `flake.nix` | Inputs, overlays (unstable channel, icon variants), devShell, git hooks, formatter, and build checks |
| `hosts/spica/` | Host identity, locale, swap/hibernation device, builder sizing, and `hardware.nix` |
| `modules/` | System NixOS modules (`boot`, `power`, `networking`, `nix`, `users`, `desktop/`, `hardware/`, `services/`) |
| `home/` | Home Manager modules (`shell/`, `editors/`, `dev/`, `gui/`, `desktop/`, `programs/`) |
| `.github/workflows/` | CI running `nix fmt -- --check` and `nix flake check` on push and PR |

Conventions for editing modules and adding packages/hosts live in [AGENTS.md](AGENTS.md).

## Hardware

`spica` is a Lenovo V15 G4 ABP (Ryzen 7 7730U, 16 GB RAM, 256 GB NVMe). Hardware-specific settings are isolated to `modules/hardware/amd.nix`, `modules/power.nix`, and `hosts/spica/` (`amdgpu.sg_display=0`, AMD microcode/firmware, `kvm-amd`, zram + hibernate swap partition, and Lenovo EC battery conservation mode).

## Workflow

Updates and rebuilds go through two shell wrappers defined in `home/shell/bash.nix` (`/etc/nixos` symlinks to this repo):

```bash
nix update                # update flake.lock, verify with `nix flake check`, revert on failure
nix upgrade               # run `nix flake check`, then `sudo nixos-rebuild switch`
nix upgrade --rollback    # roll back to the previous generation
```

To update specific inputs only:

```bash
nix update nixpkgs nixpkgs-unstable
```

For local checks (or inside `nix develop` / direnv):

```bash
nix fmt -- --check        # verify formatting
nix flake check           # evaluate and build system + home-manager closures
```

## What stays out of git

Secrets and machine-local state are deliberately excluded and recreated out-of-band on a fresh install:

- **Credentials**: `~/.config/gh/hosts.yml`, `~/.config/rclone/rclone.conf`, `~/.local/share/opencode/auth.json`, `~/.gnupg/`, `~/.ssh/`.
- **Local state**: browser profiles, `~/.local/share/opencode/opencode.db`, and unmanaged files under `~/.config`.
- **User password**: set at install time, never stored in the flake.
