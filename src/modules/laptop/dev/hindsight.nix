{ pkgs, ... }:
let
  llmUrl = "http://192.168.1.10:18080/v1";
  # hs-decide-1-flash on vLLM CUDA on the desktop (RTX 2060): ~/ai/hs-decide
  # there, served on :8188 in float16. Reached through Doormouse's TCP route
  # on homesrv (:18081 -> 192.168.1.13:8188) so a request wakes the desktop.
  decisionUrl = "http://192.168.1.10:18081";
  # Doormouse wakes the desktop and forwards :18082 to its embedding service on :8189.
  kbEmbeddingsUrl = "http://192.168.1.10:18082/v1";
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

        # Only knowledge-bank ingestion and search use the remote embedder.
        HINDSIGHT_API_KB_EMBEDDINGS_PROVIDER = "openai";
        HINDSIGHT_API_KB_EMBEDDINGS_BASE_URL = kbEmbeddingsUrl;
        HINDSIGHT_API_KB_EMBEDDINGS_MODEL = "google/embeddinggemma-2";
        HINDSIGHT_API_KB_EMBEDDINGS_DIMENSIONS = "768";
        HINDSIGHT_API_KB_EMBEDDINGS_MODALITIES = "text,image";
        HINDSIGHT_API_KB_EMBEDDINGS_MAX_IN_FLIGHT = "2";

        # hs-decide-1-flash for consolidation, reflect and page refresh; recall
        # stays on the local reranker (provider none) so recall never depends on
        # the desktop being awake.
        HINDSIGHT_API_DECISION_MODEL_PROVIDER = "hindsight";
        HINDSIGHT_API_DECISION_MODEL_BASE_URL = decisionUrl;
        HINDSIGHT_API_DECISION_MODEL_MODEL = "hs-decide-1-flash";
        HINDSIGHT_API_DECISION_MODEL_API_KEY = "not-needed";
        # Server window is 16384; Hindsight counts the whole request body with
        # o200k_base, so keep its ceiling below the model window.
        HINDSIGHT_API_DECISION_MODEL_MAX_REQUEST_TOKENS = "12000";
        HINDSIGHT_API_DECISION_MODEL_MAX_CONCURRENT = "2";
        HINDSIGHT_API_DECISION_MODEL_TIMEOUT = "120";
        HINDSIGHT_API_RECALL_DECISION_MODEL_PROVIDER = "none";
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
