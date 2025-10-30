#!/bin/bash

# =============================================================================
# 2.5D 分层动画 - 2025 最新模型下载脚本
# =============================================================================
# 更新日期: 2025-10-30
# 模型版本: 2024-2025 最新发布
# =============================================================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# 检测 ComfyUI 路径
if [ -z "$1" ]; then
    if [ -d "../custom_nodes" ]; then
        COMFY_DIR="$(cd .. && pwd)"
    elif [ -d "./custom_nodes" ]; then
        COMFY_DIR="$(pwd)"
    else
        echo -e "${RED}❌ 错误: 无法检测 ComfyUI 路径${NC}"
        echo "用法: bash download_models_2025.sh /path/to/ComfyUI"
        exit 1
    fi
else
    COMFY_DIR="$1"
fi

if [ ! -d "$COMFY_DIR/custom_nodes" ]; then
    echo -e "${RED}❌ 错误: 不是有效的 ComfyUI 目录: $COMFY_DIR${NC}"
    exit 1
fi

echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  2.5D 动画模型下载 - 2025 最新版      ║${NC}"
echo -e "${CYAN}╔════════════════════════════════════════╗${NC}"
echo -e "ComfyUI 路径: ${GREEN}$COMFY_DIR${NC}\n"

# 下载函数
download_file() {
    local url="$1"
    local output="$2"
    local name="$3"
    local size="$4"
    
    echo -e "\n${PURPLE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}📥 ${name}${NC}"
    echo -e "${CYAN}   大小: ${size}${NC}"
    echo -e "${CYAN}   URL: ${url}${NC}"
    echo -e "${CYAN}   保存: ${output}${NC}"
    
    if [ -f "$output" ]; then
        echo -e "   ${GREEN}✓ 文件已存在，跳过${NC}"
        return 0
    fi
    
    mkdir -p "$(dirname "$output")"
    
    if command -v wget &> /dev/null; then
        wget -c --progress=bar:force -O "$output" "$url" 2>&1 | \
            grep --line-buffered "%" | \
            sed -u 's/^/   /'
    elif command -v curl &> /dev/null; then
        curl -L -C - --progress-bar -o "$output" "$url"
    else
        echo -e "   ${RED}✗ 错误: 需要 wget 或 curl${NC}"
        return 1
    fi
    
    if [ $? -eq 0 ]; then
        echo -e "   ${GREEN}✓ 下载完成${NC}"
        return 0
    else
        echo -e "   ${RED}✗ 下载失败${NC}"
        return 1
    fi
}

# 选择方案
echo -e "${YELLOW}请选择下载方案:${NC}\n"
echo -e "${GREEN}1.${NC} 🏆 顶级质量方案 (SDXL)"
echo -e "   - Animagine XL V3.1 + AnimateDiff SDXL"
echo -e "   - 总大小: ~10.5GB"
echo -e "   - 显存需求: 20-24GB"
echo -e "   - 质量: ⭐⭐⭐⭐⭐\n"

echo -e "${GREEN}2.${NC} ⚡ 速度优化方案 (SD 1.5)"
echo -e "   - Counterfeit V3 + AnimateDiff V3"
echo -e "   - 总大小: ~5.7GB"
echo -e "   - 显存需求: 12-16GB"
echo -e "   - 质量: ⭐⭐⭐⭐\n"

echo -e "${GREEN}3.${NC} 💎 平衡方案 (推荐新手)"
echo -e "   - PonyDiffusion XL V6 + AnimateDiff V3"
echo -e "   - 总大小: ~9.4GB"
echo -e "   - 显存需求: 18-22GB"
echo -e "   - 质量: ⭐⭐⭐⭐⭐\n"

echo -e "${GREEN}4.${NC} 📦 只下载核心组件"
echo -e "   - AnimateDiff V3 + IP-Adapter"
echo -e "   - 总大小: ~2GB"
echo -e "   - 说明: 只更新动画组件\n"

read -p "$(echo -e ${CYAN}请输入选项 [1-4]:${NC} )" choice

case $choice in
    1) SCHEME="premium" ;;
    2) SCHEME="fast" ;;
    3) SCHEME="balanced" ;;
    4) SCHEME="minimal" ;;
    *)
        echo -e "${RED}无效选项${NC}"
        exit 1
        ;;
esac

echo -e "\n${GREEN}已选择: $SCHEME 方案${NC}\n"
sleep 1

# =============================================================================
# 核心组件 (所有方案都需要)
# =============================================================================

echo -e "\n${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║        核心组件下载                    ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"

# AnimateDiff V3
ANIMATEDIFF_DIR="$COMFY_DIR/custom_nodes/ComfyUI-AnimateDiff-Evolved/models"

if [ ! -d "$COMFY_DIR/custom_nodes/ComfyUI-AnimateDiff-Evolved" ]; then
    echo -e "${YELLOW}⚠️  检测到 AnimateDiff 插件未安装${NC}"
    echo -e "正在克隆插件..."
    cd "$COMFY_DIR/custom_nodes"
    git clone https://github.com/Kosinkadink/ComfyUI-AnimateDiff-Evolved
fi

download_file \
    "https://huggingface.co/guoyww/animatediff/resolve/main/v3_sd15_adapter.ckpt" \
    "$ANIMATEDIFF_DIR/v3_sd15_adapter.ckpt" \
    "AnimateDiff V3 适配器 (2024最新)" \
    "1.82GB"

# IP-Adapter FaceID Plus V2 (革命性更新)
IPADAPTER_DIR="$COMFY_DIR/models/ipadapter"

download_file \
    "https://huggingface.co/h94/IP-Adapter/resolve/main/sdxl_models/ip-adapter-faceid-plusv2_sd15.bin" \
    "$IPADAPTER_DIR/ip-adapter-faceid-plusv2_sd15.bin" \
    "IP-Adapter FaceID Plus V2 (面部一致性革命)" \
    "257MB"

# CLIP Vision (更新版)
CLIP_VISION_DIR="$COMFY_DIR/models/clip_vision"

download_file \
    "https://huggingface.co/h94/IP-Adapter/resolve/main/models/image_encoder/model.safetensors" \
    "$CLIP_VISION_DIR/clip_vision_vit_h.safetensors" \
    "CLIP Vision ViT-H" \
    "2.5GB"

# VAE (通用)
VAE_DIR="$COMFY_DIR/models/vae"

download_file \
    "https://huggingface.co/stabilityai/sd-vae-ft-mse-original/resolve/main/vae-ft-mse-840000-ema-pruned.safetensors" \
    "$VAE_DIR/vae-ft-mse-840000-ema-pruned.safetensors" \
    "SD VAE (高质量)" \
    "330MB"

if [ "$SCHEME" = "minimal" ]; then
    echo -e "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}✅ 核心组件下载完成!${NC}"
    echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    exit 0
fi

# =============================================================================
# 基础模型 (根据方案)
# =============================================================================

echo -e "\n${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║        基础模型下载                    ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"

CHECKPOINT_DIR="$COMFY_DIR/models/checkpoints"

case $SCHEME in
    premium)
        echo -e "${PURPLE}🏆 顶级方案: Animagine XL V3.1${NC}"
        download_file \
            "https://huggingface.co/cagliostrolab/animagine-xl-3.1/resolve/main/animagine-xl-3.1.safetensors" \
            "$CHECKPOINT_DIR/animagine-xl-3.1.safetensors" \
            "Animagine XL V3.1 (2024年8月)" \
            "6.46GB"
        
        # AnimateDiff SDXL
        download_file \
            "https://huggingface.co/guoyww/animatediff/resolve/main/animatediff_sdxl_v1.ckpt" \
            "$ANIMATEDIFF_DIR/animatediff_sdxl_v1.ckpt" \
            "AnimateDiff SDXL V1.0" \
            "2.1GB"
        
        # IP-Adapter SDXL
        download_file \
            "https://huggingface.co/h94/IP-Adapter/resolve/main/sdxl_models/ip-adapter-plus_sdxl_vit-h.safetensors" \
            "$IPADAPTER_DIR/ip-adapter-plus_sdxl_vit-h.safetensors" \
            "IP-Adapter SDXL Plus" \
            "847MB"
        ;;
    
    fast)
        echo -e "${PURPLE}⚡ 速度方案: Counterfeit V3.0${NC}"
        download_file \
            "https://civitai.com/api/download/models/125771" \
            "$CHECKPOINT_DIR/counterfeit_v30.safetensors" \
            "Counterfeit V3.0 (2024更新)" \
            "2.13GB"
        ;;
    
    balanced)
        echo -e "${PURPLE}💎 平衡方案: PonyDiffusion XL V6${NC}"
        download_file \
            "https://civitai.com/api/download/models/290640" \
            "$CHECKPOINT_DIR/pony_diffusion_v6_xl.safetensors" \
            "PonyDiffusion XL V6 (2024年6月)" \
            "6.62GB"
        
        # IP-Adapter SDXL
        download_file \
            "https://huggingface.co/h94/IP-Adapter/resolve/main/sdxl_models/ip-adapter-plus_sdxl_vit-h.safetensors" \
            "$IPADAPTER_DIR/ip-adapter-plus_sdxl_vit-h.safetensors" \
            "IP-Adapter SDXL Plus" \
            "847MB"
        ;;
esac

# =============================================================================
# LoRA 模型 (SDXL 方案)
# =============================================================================

if [ "$SCHEME" = "premium" ] || [ "$SCHEME" = "balanced" ]; then
    echo -e "\n${BLUE}╔════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║        LoRA 模型下载                   ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
    
    LORA_DIR="$COMFY_DIR/models/loras"
    
    download_file \
        "https://civitai.com/api/download/models/243521" \
        "$LORA_DIR/2.5d_style_v2_xl.safetensors" \
        "2.5D Style v2.0 XL (2024)" \
        "144MB"
    
    download_file \
        "https://civitai.com/api/download/models/194512" \
        "$LORA_DIR/perfect_hands_xl_v2.safetensors" \
        "Perfect Hands XL V2 (2024)" \
        "75MB"
fi

# =============================================================================
# ControlNet (可选)
# =============================================================================

echo -e "\n${YELLOW}是否下载 ControlNet 模型? (DWPose - 1.45GB) [y/N]:${NC} "
read -r download_controlnet

if [ "$download_controlnet" = "y" ] || [ "$download_controlnet" = "Y" ]; then
    echo -e "\n${BLUE}╔════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║        ControlNet 下载                 ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
    
    CONTROLNET_DIR="$COMFY_DIR/models/controlnet"
    
    download_file \
        "https://huggingface.co/thibaud/controlnet-sd-xl-1.0/resolve/main/control-dwpose-xl-1.0.safetensors" \
        "$CONTROLNET_DIR/control-dwpose-xl-1.0.safetensors" \
        "DWPose XL (2024年7月)" \
        "1.45GB"
fi

# =============================================================================
# 完成总结
# =============================================================================

echo -e "\n${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║           下载完成! ✅                 ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"

echo -e "\n${CYAN}📊 统计信息:${NC}"
echo -e "方案: ${YELLOW}$SCHEME${NC}"
echo -e "ComfyUI 路径: ${YELLOW}$COMFY_DIR${NC}"

echo -e "\n${CYAN}💾 磁盘占用:${NC}"
if [ -d "$COMFY_DIR/models" ]; then
    du -sh "$COMFY_DIR/models" 2>/dev/null | awk '{print "  模型总大小: " $1}'
fi

echo -e "\n${CYAN}📦 已下载模型:${NC}"
case $SCHEME in
    premium)
        echo -e "  ✓ Animagine XL V3.1 (SDXL)"
        echo -e "  ✓ AnimateDiff SDXL V1.0"
        echo -e "  ✓ IP-Adapter FaceID Plus V2"
        echo -e "  ✓ IP-Adapter SDXL Plus"
        echo -e "  ✓ 2.5D Style v2.0 XL LoRA"
        echo -e "  ✓ Perfect Hands XL V2 LoRA"
        ;;
    fast)
        echo -e "  ✓ Counterfeit V3.0 (SD 1.5)"
        echo -e "  ✓ AnimateDiff V3"
        echo -e "  ✓ IP-Adapter FaceID Plus V2"
        ;;
    balanced)
        echo -e "  ✓ PonyDiffusion XL V6"
        echo -e "  ✓ AnimateDiff V3"
        echo -e "  ✓ IP-Adapter SDXL Plus"
        echo -e "  ✓ 2.5D Style v2.0 XL LoRA"
        ;;
esac
echo -e "  ✓ CLIP Vision ViT-H"
echo -e "  ✓ SD VAE"

echo -e "\n${YELLOW}🚀 下一步:${NC}"
echo -e "1. 重启 ComfyUI"
echo -e "2. 加载工作流: ${CYAN}2.5D分层动画-专业版-RTX4090优化.json${NC}"
echo -e "3. 在 CheckpointLoader 节点选择新模型"
echo -e "4. 开始创作! 🎨"

echo -e "\n${YELLOW}📝 模型位置:${NC}"
echo -e "  基础模型: ${CYAN}$CHECKPOINT_DIR${NC}"
echo -e "  AnimateDiff: ${CYAN}$ANIMATEDIFF_DIR${NC}"
echo -e "  IP-Adapter: ${CYAN}$IPADAPTER_DIR${NC}"
echo -e "  LoRA: ${CYAN}$LORA_DIR${NC}"

echo -e "\n${YELLOW}📖 详细文档:${NC}"
echo -e "  查看 ${CYAN}推荐模型清单-2025最新版.md${NC} 了解更多"

echo -e "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}感谢使用! 祝创作愉快! 🎬✨${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

