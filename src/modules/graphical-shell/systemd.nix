{
  HOME,
  SYSTEM_BIN,
  pkgs,
  lib,
  ...
}:
{
  systemd.user =
    let
      after-river-started = {
        Unit = {
          # when river-session.target started, this must be started (or running)
          # (unlike bind, it does not start river-session.target if it is not started)
          Requisite = [ "river-session.target" ];
          Requires = [ "river.service" ];
          After = [
            "river-session.target"
            "river.service"
          ];
          # When river-sesion.target is stopped or restarted, this service is
          # also stopped/restarted
          PartOf = [ "river-session.target" ];
        };
        Install.WantedBy = [ "river-session.target" ];
      };
      # in-graphical-session = {
      #   Unit = {
      #     Requisite = [ "graphical-session.target" ];
      #     After = [ "graphical-session.target" ];
      #     PartOf = [ "graphical-session.target" ];
      #   };
      #   Install.WantedBy = [ "graphical-session.target" ];
      # };
    in
    {
      enable = true;

      # default.target (builtin) - start up right as user logs in
      # river-session.target - start up after river specifically has started
      # graphical-session.target (builtin) - start up after wayland compositor is started
      targets = {
        river-session = {
          Unit = {
            Description = "River session.";
            Documentation = [ "man:systemd.target(5)" ];
            # to start this target, graphical-session.target also needs to be
            # started.
            BindsTo = [ "graphical-session.target" ];
            # if something stops graphical-session.target, this target also needs
            # to be stopped
            PartOf = [ "graphical-session.target" ];
            # river-session.target must be reached before graphical-session.target
            Before = [ "graphical-session.target" ];
            # prevent systemd --user start <this target>
            RefuseManualStart = "yes";
            StopWhenUnneeded = "yes";
          };
        };
      };

      services = {
        river = {
          Unit = {
            Description = "River wayland compositor";
            # don't reload river.service when switching home-manager configuration
            X-SwitchMethod = "keep-old";
            Documentation = [ "man:river(1)" ];
            BindsTo = [ "river-session.target" ];
            PartOf = [ "river-session.target" ];
            Before = [ "river-session.target" ];
          };
          Service = {
            # process is classified as "started" when the process notifies systemd
            # that it has "started" rather than the point right when it is executed
            #
            # this "notification" comes inside the end of the river/init file
            Type = "notify";
            # since we will emit the notification from the end of river/init and not the
            # river process itself, we must include this option to allow notification from
            # any process
            NotifyAccess = "all";
            # remove environment variables set by river compositor after it exits
            ExecStopPost = "${SYSTEM_BIN}/systemctl --user unset-environment WAYLAND_DISPLAY DISPLAY XCURSOR_SIZE XDG_CURRENT_DESKTOP";
            # slice with slightly higher priority on resources
            Slice = "session.slice";
            ExecStart = "${SYSTEM_BIN}/river";
            Restart = "on-failure";
            RestartSec = 0;
            UnsetEnvironment = [
              "WAYLAND_DISPLAY"
              "DISPLAY"
              "WLR_BACKENDS"
            ];
            # because rootless kind requires `Delegate=yes` for the systemd service
            # that owns the process running `kind`
            # (https://kind.sigs.k8s.io/docs/user/rootless/) and `Delegate=yes` is
            # not inherited from parent systemd services, we must explicitly set
            # Delegate=yes on river.service because it owns the terminal that is
            # likely to be running `kind create cluster`
            Delegate = "yes";
          };
        };

        mako = lib.recursiveUpdate after-river-started {
          Unit.Description = "Mako notification daemon.";
          Service = {
            Type = "simple";
            ExecStart = "${lib.getExe' pkgs.mako "mako"}";
            Restart = "on-failure";
            RestartSec = 0;
          };
        };

        sandbar = lib.recursiveUpdate after-river-started {
          Unit.Description = "Bar for river compositor.";
          Service = {
            Type = "simple";
            ExecStart = "${lib.getExe' pkgs.nushell "nu"} ${HOME}/.config/river/bar.nu";
            WorkingDirectory = "${HOME}/.config/river";
            Restart = "on-failure";
            RestartSec = 0;
          };
        };

        paisa = {
          Unit = {
            Description = "Personal finance tool.";
          };
          Service = {
            Type = "simple";
            ExecStart = "${lib.getExe' pkgs.paisa "paisa"} serve";
            WorkingDirectory = "${HOME}/Applications/Paisa/";
            Restart = "on-failure";
            RestartSec = 0;
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };

        camofox = {
          Unit = {
            Description = "Camofox MCP daemon.";
          };
          Service = {
            Type = "simple";
            ExecStart = lib.getExe' pkgs.camofox "camofox-browser";
            Restart = "on-failure";
            RestartSec = 0;
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };

        awsync = {
          Unit = {
            Description = "synchronize activitywatch data";
          };
          Service = {
            Type = "oneshot";
            ExecStart = "${lib.getExe' pkgs.activitywatch "aw-sync"} sync";
            WorkingDirectory = HOME;
            Restart = "on-failure";
            RestartSec = 0;
          };
          Install = {
            WantedBy = [ "default.target" ];
          };
        };

        empty-trash = {
          Unit = {
            Description = "Empty trash files older than 30 days.";
          };
          Service = {
            Type = "oneshot";
            ExecStart = "${lib.getExe' pkgs.trash-cli "trash-empty"} 30";
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
      timers = {
        empty-trash = {
          Unit.Description = "Empty trash files older than 30 days every day.";
          Timer = {
            OnCalendar = "*-*-* 00:00:00";
            Persistent = true;
          };
          Install.WantedBy = [ "timers.target" ];
        };

        awsync = {
          Unit.Description = "Sync activitywatch.";
          Timer = {
            OnCalendar = "*-*-* 00:00:00";
            Persistent = true;
          };
          Install.WantedBy = [ "timers.target" ];
        };
      };
    };
}
