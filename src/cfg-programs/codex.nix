{ pkgs, ... }:
{
  programs.codex = {
    enable = true;
    mutableSettings = true;
    settings = {
      model = "gpt-6-luna";
      model_reasoning_effort = "high";
      tui = {
        status_line = [
          "model-with-reasoning"
          "current-dir"
          "context-remaining"
          "five-hour-limit"
          "weekly-limit"
          "used-tokens"
        ];
        status_line_use_colors = true;
        screen_reader_detection_done = true;
        notifications = true;
        notification_condition = "always";
        notification_method = "bel";
      };
      hooks =
        let
          notify = msg: {
            type = "command";
            command = "${pkgs.libnotify}/bin/notify-send 'Codex' '${msg}' >/dev/null";
            async = true;
          };
        in
        {
          PermissionRequest = [
            {
              hooks = [
                (notify "Needs permission.")
              ];
            }
          ];
          Stop = [
            {
              hooks = [
                (notify "Turn finished.")
              ];
            }
          ];
        };
    };
  };
}
