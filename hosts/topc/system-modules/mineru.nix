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
    package = ipkgs.mineru-rocm-full;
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
      preloadModels = true;
      llmAidedApiKeyFile = config.age.secrets."mineru-llm-api.token".path;
      settings = {
        update_check.enabled = false;
        render.latex_delimiters = {
          display = {
            left = "$$";
            right = "$$";
          };
          inline = {
            left = "$";
            right = "$";
          };
        };
        model = {
          small_backend = "torch";
        };
        llm_aided = {
          enable_thinking = true;
          allow_partial_title_leveling = true;
          base_url = "https://openrouter.ai/api/v1";
          model = "deepseek/deepseek-v4.1-flash-1017";
          features = {
            cross_page_table_cell_merge = true;
            title_leveling = true;
          };
        };
      };
      extraEnvironment =
        let
          proxy = "socks5h://127.0.0.1:1081";
          no_proxy = "127.0.0.1,localhost,::1";
        in
        {
          HSA_TOOLS_DISABLE_REGISTER = "1";
          # /nix/store/9mslhsrwnnkhrwi8ixx84r9fviar5d27-python3.14-transformers-5.22.1/lib/python3.14/site-packages/transformers/integrations/sdpa_attention.py:174: UserWarning: Flash Efficient attention on Current AMD GPU is still experimental. Enable it with TORCH_ROCM_AOTRITON_ENABLE_EXPERIMENTAL=1. (Triggered internally at /build/pytorch/aten/src/ATen/native/transformers/hip/sdp_utils.cpp:528.)
          # /nix/store/9mslhsrwnnkhrwi8ixx84r9fviar5d27-python3.14-transformers-5.22.1/lib/python3.14/site-packages/transformers/integrations/sdpa_attention.py:174: UserWarning: Mem Efficient attention on Current AMD GPU is still experimental. Enable it with TORCH_ROCM_AOTRITON_ENABLE_EXPERIMENTAL=1. (Triggered internally at /build/pytorch/aten/src/ATen/native/transformers/hip/sdp_utils.cpp:588.)
          TORCH_ROCM_AOTRITON_ENABLE_EXPERIMENTAL = "1";

          HTTP_PROXY = proxy;
          HTTPS_PROXY = proxy;
          SOCKS_PROXY = proxy;
          ALL_PROXY = proxy;

          http_proxy = proxy;
          https_proxy = proxy;
          socks_proxy = proxy;
          all_proxy = proxy;

          NO_PROXY = no_proxy;
          no_proxy = no_proxy;
        };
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
      settings.model.small_backend = "torch";
    };
  };
}
