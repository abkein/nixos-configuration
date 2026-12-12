{ config, ipkgs, ... }: {
  age.secrets =
    let
      opts = {
        mode = "0400";
        owner = config.services.mineru.user;
        group = config.services.mineru.group;
      };
    in
    {
      "mineru-llm-api.token" = opts;
      "mineru-huggingface.token" = opts;
    };

  services.mineru = {
    # enable = true;
    package = ipkgs.mineru-full;
    models = {
      huggingFaceTokenFile = config.age.secrets."mineru-huggingface.token".path;
    };
    prefetch = {
      enable = true;
      models = [
        "MinerU-4_models_torch"
        "MinerU-4_models_onnx"
        "MinerU2.5-Pro-2605-1.2B"
        "MinerU2.5-Pro-2605-1.2B-GGUF"
      ];
    };
    api = {
      enable = true;
      host = "0.0.0.0";
      openFirewall = true;
      tier = "standard";
      # extraArgs = [ "--preload-models" ];
      llmAidedApiKeyFile = config.age.secrets."mineru-llm-api.token".path;
    };
    webui = {
      enable = true;
      host = "0.0.0.0";
      openFirewall = true;
    };
    vlm = {
      enable = true;
      host = "0.0.0.0";
      openFirewall = true;
      engine = "llama-cpp";
    };
  };
}
