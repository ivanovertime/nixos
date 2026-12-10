{ pkgs, ... }:

let
  # Toggle the EC "Long Life" charge ceiling (80 %) from Linux. The BIOS of this
  # laptop has no switch for it, and the EC keeps the mode across reboots, so
  # this script is the only way to flip it. Kernel >= 6.18 exposes charge_types
  # ("Standard" / "Long_Life"); older kernels use the deprecated conservation_mode
  # node (0 / 1) — fall back to it when charge_types is absent.
  batteryCharge = pkgs.writeShellApplication {
    name = "battery-charge";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      node=/sys/class/power_supply/BAT0/charge_types
      max=Standard
      cap=Long_Life

      if [ ! -e "$node" ]; then
        for candidate in \
          /sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode \
          /sys/devices/pci0000:00/0000:00:14.3/PNP0C09:00/VPC2004:00/conservation_mode; do
          if [ -e "$candidate" ]; then
            node="$candidate"
            max=0
            cap=1
            break
          fi
        done
      fi

      case "''${1:-}" in
        max | longlife)
          if [ ! -w "$node" ]; then
            echo "battery-charge: $node is not writable (try sudo)" >&2
            exit 1
          fi
          if [ "$1" = "max" ]; then
            echo "$max" > "$node"
          else
            echo "$cap" > "$node"
          fi
          ;;
        status)
          if [ ! -r "$node" ]; then
            echo "battery-charge: no readable charge node" >&2
            exit 1
          fi
          ;;
        *)
          echo "usage: battery-charge {max|longlife|status}" >&2
          exit 1
          ;;
      esac

      echo "mode:  $(cat "$node")"
      if [ -r /sys/class/power_supply/BAT0/capacity ]; then
        echo "level: $(cat /sys/class/power_supply/BAT0/capacity)%"
      fi
    '';
  };

  # Brightness (%) applied when the machine switches to mains / battery. This
  # laptop has no ambient light sensor, so battery-aware fixed levels are the
  # closest to "auto brightness" it can get; adjust here.
  brightnessAc = 60;
  brightnessBat = 40;

  # Applied on every AC plug/unplug (udev) and at boot: power profile for the
  # CPU and brightness for the panel. Manual changes survive until the next
  # power event, which reapplies these defaults.
  powerState = pkgs.writeShellApplication {
    name = "power-state";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.power-profiles-daemon
    ];
    text = ''
      online=0
      for d in /sys/class/power_supply/*/; do
        [ -r "$d/type" ] || continue
        case "$(cat "$d/type")" in
          Mains | USB)
            if [ "$(cat "$d/online" 2>/dev/null || echo 0)" = 1 ]; then
              online=1
              break
            fi
            ;;
        esac
      done

      if [ "$online" = 1 ]; then
        profile=performance
        pct=${toString brightnessAc}
      else
        profile=power-saver
        pct=${toString brightnessBat}
      fi

      # With After=power-profiles-daemon the daemon normally owns its bus name
      # already; retry briefly in case a udev-triggered start races the boot
      # start of the daemon. Brightness below applies either way.
      tries=10
      until powerprofilesctl set "$profile" 2>/dev/null; do
        tries=$((tries - 1))
        if [ "$tries" -le 0 ]; then
          echo "power-state: profile $profile not applied" >&2
          break
        fi
        sleep 1
      done

      for bl in /sys/class/backlight/*/; do
        [ -r "$bl/max_brightness" ] || continue
        max=$(cat "$bl/max_brightness")
        echo $((max * pct / 100)) > "$bl/brightness"
      done
    '';
  };
in
{
  services.upower = {
    enable = true;
    percentageLow = 20;
    percentageCritical = 10;
    # 5 % ~= 1.7 Wh: enough to write the hibernation image even on a worn pack
    percentageAction = 5;
    # HybridSleep would leave the session in RAM, which dies with the battery
    criticalPowerAction = "Hibernate";
  };

  # Lid close suspends; after 2 h on the worn pack it hibernates instead of
  # trickling the battery down to the 5 % critical floor.
  services.logind.settings.Login.HandleLidSwitch = "suspend-then-hibernate";
  systemd.sleep.settings.Sleep.HibernateDelaySec = "2h";

  # power-state.service below calls powerprofilesctl; the daemon must be on
  # the bus. (Was enabled from the niri module before it was removed.)
  services.power-profiles-daemon.enable = true;

  # React to the AC adapter (ADP0) and USB-C PD source going online/offline.
  # udev coldplug replays the adapter's "add" event at boot, so this needs no
  # wantedBy: enabling it into multi-user.target closes an ordering cycle
  # (systemd orders a target after the units enabled into it, this unit is
  # After=power-profiles-daemon, and the upstream daemon unit is ordered
  # After=multi-user.target).
  # --no-block keeps the udev worker from waiting on the (instant) script.
  systemd.services.power-state = {
    description = "Set power profile and brightness for the current power source";
    after = [ "power-profiles-daemon.service" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${powerState}/bin/power-state";
    };
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", ATTR{online}=="[01]", RUN+="${pkgs.systemd}/bin/systemctl start --no-block power-state.service"
  '';

  environment.systemPackages = [ batteryCharge ];

  # Passwordless toggle for the charge ceiling; the script only writes one
  # sysfs node. sudo compares resolved path strings, so match the PATH symlink
  # users actually invoke — the store path alone never matches.
  security.sudo.extraRules = [
    {
      users = [ "ivan" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/battery-charge";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
