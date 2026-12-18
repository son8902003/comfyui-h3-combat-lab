#!/usr/bin/env bash
# pre_launch hook for comfyui-h3-combat-lab (MiniMax H3 + SelfLift Combat VFX)

cr_root="/ComfyUI"
if [ -d "/workspace/ComfyUI" ]; then
    cr_root="/workspace/ComfyUI"
fi
cr_mdir="$cr_root/models"

# Copy bundled workflow to ComfyUI workflows directory
wf_src="${TEMPLATE_DIR:-/comfyui-h3-combat-lab}/workflows"
wf_dest="$cr_root/user/default/workflows"
if [ -d "$wf_src" ]; then
    mkdir -p "$wf_dest"
    cp -n "$wf_src"/*.json "$wf_dest"/ 2>/dev/null || true
fi

_dl_hf() {
    local url="$1"
    local dest="$2"
    if [ -s "$dest" ]; then
        echo "[pre_launch] exists, skipping: $(basename "$dest")"
        return 0
    fi
    mkdir -p "$(dirname "$dest")"
    echo "[pre_launch] downloading $(basename "$dest")..."
    if [ -n "${HF_TOKEN:-}" ] && [ "$HF_TOKEN" != "token_here" ]; then
        curl -fSL -C - -H "Authorization: Bearer $HF_TOKEN" -o "$dest.part" "$url" && mv "$dest.part" "$dest" \
            || echo "[pre_launch] warning: failed to download $url"
    else
        curl -fSL -C - -o "$dest.part" "$url" && mv "$dest.part" "$dest" \
            || echo "[pre_launch] warning: failed to download $url"
    fi
}

_dl_civitai() {
    local version_id="$1"
    local dest="$2"
    if [ -s "$dest" ]; then
        echo "[pre_launch] exists, skipping: $(basename "$dest")"
        return 0
    fi
    mkdir -p "$(dirname "$dest")"
    local url="https://civitai.com/api/download/models/${version_id}"
    echo "[pre_launch] downloading Civitai version ${version_id} -> $(basename "$dest")..."
    if [ -n "${CIVITAI_TOKEN:-}" ] && [ "$CIVITAI_TOKEN" != "token_here" ]; then
        curl -fSL -C - -H "Authorization: Bearer $CIVITAI_TOKEN" -o "$dest.part" "$url" && mv "$dest.part" "$dest" \
            || echo "[pre_launch] warning: failed to download Civitai $version_id"
    else
        curl -fSL -C - -o "$dest.part" "$url" && mv "$dest.part" "$dest" \
            || echo "[pre_launch] warning: failed to download Civitai $version_id (set CIVITAI_TOKEN if gated)"
    fi
}

# 1. Core MiniMax H3 + SelfLift models (~41 GB) - enabled by default (set download_h3_combat=false to skip)
if [ "${download_h3_combat:-true}" = "true" ]; then
    echo "[pre_launch] download_h3_combat=true -> downloading MiniMax H3 SelfLift core models..."
    _dl_hf "https://huggingface.co/smhfacct/Minimax-H3-fl2va-ref2va-hybrid-models/resolve/main/minimax_h3_hybrid_fl2va_ref2va_b25-49-int8.safetensors" \
           "$cr_mdir/diffusion_models/minimax_h3_hybrid_fl2va_ref2va_b25-49-int8.safetensors"
    _dl_hf "https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main/text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors" \
           "$cr_mdir/text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors"
    _dl_hf "https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_video_vae_int8_convrot.safetensors" \
           "$cr_mdir/vae/minimax_h3_video_vae_int8_convrot.safetensors"
    _dl_hf "https://huggingface.co/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_audio_vae_fp32.safetensors" \
           "$cr_mdir/vae/minimax_h3_audio_vae_fp32.safetensors"
    _dl_hf "https://huggingface.co/dseditor/minimax-h3-studio-assets/resolve/main/latent_upscale_models/minimax_h3_latent_upscaler_3d_fp16_V2.safetensors" \
           "$cr_mdir/latent_upscale_models/minimax_h3_latent_upscaler_3d_fp16_V2.safetensors"
    _dl_hf "https://huggingface.co/Kijai/MiniMax-H3-TAE/resolve/main/vae_approx/taeh3.safetensors" \
           "$cr_mdir/vae_approx/taeh3.safetensors"
fi

# 2. Turbo LoRA + 6 Combat LoRAs from Civitai (enable via download_h3_combat_loras=true, set CIVITAI_TOKEN)
if [ "${download_h3_combat_loras:-false}" = "true" ]; then
    echo "[pre_launch] download_h3_combat_loras=true -> downloading Ep4 Turbo + Combat LoRAs..."
    _lora_dir="$cr_mdir/loras/h3 video"
    _dl_civitai "3391964" "$_lora_dir/minimax_h3_dmad_full_dareties_v4_step600_comfy_fro.safetensors"
    _dl_civitai "3465243" "$_lora_dir/H3_Fight_Flow_V2.safetensors"
    _dl_civitai "3415263" "$_lora_dir/SuperHunman v1.safetensors"
    _dl_civitai "3283995" "$_lora_dir/Bunny_weapon_combatV1.safetensors"
    _dl_civitai "3366092" "$_lora_dir/Motion_Repair_V2.safetensors"
    _dl_civitai "3389300" "$_lora_dir/motion_speed_slider_mmh3_v1.1.safetensors"
    _dl_civitai "3395642" "$_lora_dir/h3-realism-people-t2v-i2v-r2v.safetensors"
    unset _lora_dir
fi

unset -f _dl_hf _dl_civitai
unset cr_root cr_mdir wf_src wf_dest
