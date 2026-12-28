{ inputs, config, pkgs, ... }: 
let
  pkgs-master = import inputs.nixpkgs-master {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };
in
{
  services = {
    llama-cpp = {
      enable = false;
      # Use nixpkgs-master for llama.cpp >= v1.1.1 (build 12977+) which supports Qwen4 qwen4 tokenizer
      package = pkgs-master.llama-cpp.override { 
        cudaSupport = true;
      };
      settings = {
        models-preset = (pkgs.formats.ini { }).generate "models-preset.ini"{
          # Default options for all models
          "*" = {
            # Disable automatic GPU memory fit check (our 8GB GPU can't hold this model fully)
            no-fit = "on";
            # Offload ~20 layers to GPU (remaining layers run on CPU via system RAM)
            ngl = "20";
            # Other defaults from Qwen3.6 config
            flash-attn = "on";
            cache-type-k = "q4_0";
            cache-type-v = "q4_0";
            threads = 16;
          };
          # Qwen3.6-35B-A3B (working model, kept for compatibility)
          "qwen3.6-35b-a3b" = {
            hf-repo = "unsloth/Qwen3.6-35B-A3B-GGUF";
            hf-file = "Qwen3.6-35B-A3B-UD-Q6_K.gguf";
            alias = "qwen3.6-35b-a3b";
            ctx-size = "262144";
            rope-scaling = "yarn";
            rope-scale = "2";
            yarn-orig-ctx = "131072";
            temp = "1.0";
            top-p = "0.95";
            top-k = "20";
            min-p = "0.0";
            presence-penalty = "0.0";
          };

          # Qwen4-35B-A3B (new model — requires llama.cpp build 12969+)
          "qwen4-35b-a3b" = {
            hf-repo = "unsloth/Qwen4-35B-A3B-GGUF";
            hf-file = "Qwen4-35B-A3B-UD-Q4_K_XL-00001-of-00002.gguf";
            alias = "qwen4-35b-a3b";
            ctx-size = "262144";
            rope-scaling = "yarn";
            rope-scale = "2";
            yarn-orig-ctx = "131072";
            temp = "1.0";
            top-p = "0.95";
            top-k = "20";
            min-p = "0.0";
            presence-penalty = "0.0";
          };

          "qwen3.5-4b" = {
            hf-repo = "Qwen/Qwen3.5-4B-GGUF";
            hf-file = "Qwen3.5-4B-Q4_K_M.gguf";
            alias = "qwen3-4b";
            ctx-size = "32768";
            temp = "0.6";
            top-p = "0.95";
            top-k = "20";
            presence-penalty = "0.0";
          };
        };
        # Only keep one model in memory at a time (LRU swap)
        # Prevents running out of RAM when loading large models
        models-max = 1;
      };
    };
  };
}
