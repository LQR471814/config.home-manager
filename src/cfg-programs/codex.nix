_:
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
      };
    };
  };
}
