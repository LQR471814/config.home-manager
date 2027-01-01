{ pkgs, ... }:
{
  # Keep this on demand: it shares the desktop GPU with llama.cpp and hs-decide.
  systemd.user.services.embeddinggemma-2 = {
    Unit = {
      Description = "EmbeddingGemma 2 (FP32 CUDA)";
      ConditionPathExists = [
        "%h/ai/embeddinggemma-2/run.sh"
        "%h/ai/embeddinggemma-2/model/model.safetensors"
      ];
    };

    Service = {
      Type = "exec";
      WorkingDirectory = "%h/ai/embeddinggemma-2";
      ExecStart = "${pkgs.bash}/bin/bash %h/ai/embeddinggemma-2/run.sh";
      Environment = [
        "EMBED_HOST=127.0.0.1"
        "EMBED_PORT=8189"
      ];
      Restart = "on-failure";
      RestartSec = 15;
    };
  };
}
