{ pkgs, ... }:
let
  llmUrl = "http://192.168.1.10:18080/v1";
in
{
  services.podman = {
    enable = true;
    # The server image is digest-pinned; don't enable the user-wide update/prune timer.
    autoUpdate.enable = false;
    containers.hindsight = {
      description = "Hindsight memory server (rootless Podman)";
      autoStart = true;
      image = "ghcr.io/vectorize-io/hindsight@sha256:d0d945aebef83315ed7e6347a2472849b28fb0107987dc80eef6d35dc74d3c8a";
      ports = [
        "127.0.0.1:8888:8888"
        "127.0.0.1:9999:9999"
      ];
      volumes = [
        "hermes-hindsight-gemma-pg:/home/hindsight/.pg0"
        "hermes-hindsight-model-cache:/home/hindsight/.cache/huggingface:U"
      ];
      environment = {
        HINDSIGHT_API_LLM_PROVIDER = "openai";
        HINDSIGHT_API_LLM_BASE_URL = llmUrl;
        HINDSIGHT_API_LLM_API_KEY = "not-needed";
        HINDSIGHT_API_LLM_MODEL = "gemma-4-E2B-it-qat-UD-Q4_K_XL.gguf";
      };
      extraConfig = {
        Unit.StartLimitIntervalSec = 0;
        Container = {
          Notify = "healthy";
          HealthCmd = ''/app/api/.venv/bin/python -c 'import urllib.request; urllib.request.urlopen("http://127.0.0.1:8888/health", timeout=2).close()' '';
          HealthInterval = "10s";
          HealthTimeout = "5s";
          HealthStartPeriod = "120s";
          HealthOnFailure = "kill";
          StopTimeout = 30;
        };
        Service = {
          ExecStartPre = "${pkgs.curl}/bin/curl --fail --silent --show-error --max-time 8 --output /dev/null ${llmUrl}/models";
          Restart = "always";
          RestartSec = "15s";
          TimeoutStartSec = "150s";
          TimeoutStopSec = "45s";
        };
      };
    };
  };
}
