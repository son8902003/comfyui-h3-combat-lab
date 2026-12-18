# comfyui-h3-combat-lab

RunPod Docker lab template tách riêng để thử nghiệm **MiniMax H3 + SelfLift Combat VFX** (theo workflow *NPChocdungAI Ep4*), không làm ảnh hưởng đến repo production `comfyui-minimax`.

## Điểm khác biệt với `comfyui-minimax`
- Nâng **ComfyUI core lên `>= v0.46`** ngay trong `Dockerfile` để hỗ trợ `BlockSparseAttention` & `ModelAttentionBackend`.
- Chỉ cài gọn **6 custom nodes** của bộ Ep4:
  - `comfyui-minimax-h3-audio-T8`
  - `comfyui-SelfLift`
  - `ComfyUI-YCNodes-MiniMax-H3`
  - `ComfyUI-KJNodes`
  - `ComfyUI-Pixaroma`
  - `rgthree-comfy`
- Đóng gói sẵn workflow `workflows/NPChocdungAI-Minimax H3-Combat-clean.json` và bộ prompt mẫu `prompts/NPChocdungAI-Ep4-Prompts.txt`.

## Biến môi trường RunPod
| Biến | Mặc định | Mô tả |
|---|---|---|
| `download_h3_combat` | `true` | Tự tải 6 file model lõi (~41 GB): Hybrid `b25-49-int8`, `qwen3vl_32b_nvfp4`, Video/Audio VAE, `latent_upscaler_3d_fp16_V2`, `taeh3`. |
| `download_h3_combat_loras` | `false` | Tự tải Turbo LoRA `dmad v4` + 6 LoRA combat từ Civitai vào đúng thư mục `models/loras/h3 video/`. |
| `CIVITAI_TOKEN` | _(trống)_ | API token Civitai (khuyên đặt nếu bật `download_h3_combat_loras=true`). |
| `HF_TOKEN` | _(trống)_ | Token Hugging Face (tùy chọn). |

## Docker Image (GHCR)
```text
ghcr.io/son8902003/comfyui-h3-combat-lab:latest
```
