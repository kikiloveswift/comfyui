#!/bin/bash

# =============================================================================
# 2.5D 分层动画 - 模型下载脚本
# =============================================================================
# 用途: 自动下载所有必需的模型文件
# 使用: bash download_models.sh [ComfyUI路径]
# =============================================================================

set -e  # 遇到错误立即退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检测 ComfyUI 路径
if [ -z "$1" ]; then
    # 尝试自动检测
    if [ -d "../custom_nodes" ]; then
        COMFY_DIR="$(cd .. && pwd)"
    elif [ -d "./custom_nodes" ]; then
        COMFY_DIR="$(pwd)"
    else
        echo -e "${RED}❌ 错误: 无法检测 ComfyUI 路径${NC}"
        echo "用法: bash download_models.sh /path/to/ComfyUI"
        exit 1
    fi
else
    COMFY_DIR="$1"
fi

# 验证路径
if [ ! -d "$COMFY_DIR/custom_nodes" ]; then
    echo -e "${RED}❌ 错误: 不是有效的 ComfyUI 目录: $COMFY_DIR${NC}"
    exit 1
fi

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}  2.5D 动画模型下载工具${NC}"
echo -e "${BLUE}================================${NC}"
echo -e "ComfyUI 路径: ${GREEN}$COMFY_DIR${NC}\n"

# 创建下载函数
download_file() {
    local url="$1"
    local output="$2"
    local name="$3"
    
    echo -e "${YELLOW}[下载] ${name}${NC}"
    echo "  URL: $url"
    echo "  保存: $output"
    
    if [ -f "$output" ]; then
        echo -e "  ${GREEN}✓ 文件已存在,跳过${NC}"
        return 0
    fi
    
    # 创建目录
    mkdir -p "$(dirname "$output")"
    
    # 下载 (优先使用 wget, 备选 curl)
    if command -v wget &> /dev/null; then
        wget -c -O "$output" "$url" || {
            echo -e "  ${RED}✗ 下载失败${NC}"
            return 1
        }
    elif command -v curl &> /dev/null; then
        curl -L -C - -o "$output" "$url" || {
            echo -e "  ${RED}✗ 下载失败${NC}"
            return 1
        }
    else
        echo -e "  ${RED}✗ 错误: 需要 wget 或 curl${NC}"
        return 1
    fi
    
    echo -e "  ${GREEN}✓ 下载完成${NC}"
}

# =============================================================================
# 1. AnimateDiff 运动模块
# =============================================================================

echo -e "\n${BLUE}[1/5] AnimateDiff 运动模块${NC}"

ANIMATEDIFF_DIR="$COMFY_DIR/custom_nodes/ComfyUI-AnimateDiff-Evolved/models"

if [ ! -d "$COMFY_DIR/custom_nodes/ComfyUI-AnimateDiff-Evolved" ]; then
    echo -e "${YELLOW}⚠️  ComfyUI-AnimateDiff-Evolved 插件未安装${NC}"
    echo "请先运行: cd $COMFY_DIR/custom_nodes && git clone https://github.com/Kosinkadink/ComfyUI-AnimateDiff-Evolved"
else
    download_file \
        "https://huggingface.co/guoyww/animatediff/resolve/main/mm_sd_v15_v2.ckpt" \
        "$ANIMATEDIFF_DIR/mm_sd_v15_v2.ckpt" \
        "AnimateDiff v2 运动模块 (1.7GB)"
fi

# =============================================================================
# 2. IP-Adapter 模型
# =============================================================================

echo -e "\n${BLUE}[2/5] IP-Adapter 模型${NC}"

IPADAPTER_DIR="$COMFY_DIR/models/ipadapter"

download_file \
    "https://huggingface.co/h94/IP-Adapter/resolve/main/models/ip-adapter-plus_sd15.safetensors" \
    "$IPADAPTER_DIR/ip-adapter-plus_sd15.safetensors" \
    "IP-Adapter Plus SD1.5 (100MB)"

# =============================================================================
# 3. CLIP Vision 模型
# =============================================================================

echo -e "\n${BLUE}[3/5] CLIP Vision 模型${NC}"

CLIP_VISION_DIR="$COMFY_DIR/models/clip_vision"

download_file \
    "https://huggingface.co/h94/IP-Adapter/resolve/main/models/image_encoder/model.safetensors" \
    "$CLIP_VISION_DIR/clip_vision_vit_h.safetensors" \
    "CLIP Vision ViT-H (2.5GB)"

# =============================================================================
# 4. VAE 模型 (可选)
# =============================================================================

echo -e "\n${BLUE}[4/5] VAE 模型 (提升质量)${NC}"

VAE_DIR="$COMFY_DIR/models/vae"

download_file \
    "https://huggingface.co/stabilityai/sd-vae-ft-mse-original/resolve/main/vae-ft-mse-840000-ema-pruned.safetensors" \
    "$VAE_DIR/vae-ft-mse-840000-ema-pruned.safetensors" \
    "SD VAE (330MB)"

# =============================================================================
# 5. 基础模型检查
# =============================================================================

echo -e "\n${BLUE}[5/5] 检查基础模型${NC}"

CHECKPOINT_DIR="$COMFY_DIR/models/checkpoints"

if ls "$CHECKPOINT_DIR"/*.safetensors &> /dev/null; then
    echo -e "${GREEN}✓ 发现已有基础模型:${NC}"
    ls -lh "$CHECKPOINT_DIR"/*.safetensors | awk '{print "  - " $9 " (" $5 ")"}'
else
    echo -e "${YELLOW}⚠️  未发现基础模型${NC}"
    echo "请下载以下模型之一:"
    echo ""
    echo "  推荐新手:"
    echo "    DreamShaper 8"
    echo "    https://civitai.com/models/4384/dreamshaper"
    echo ""
    echo "  动漫风格:"
    echo "    Anything V5"
    echo "    https://civitai.com/models/9409/anything"
    echo ""
    echo "  下载后放到: $CHECKPOINT_DIR/"
fi

# =============================================================================
# 总结
# =============================================================================

echo -e "\n${BLUE}================================${NC}"
echo -e "${GREEN}✓ 模型下载完成!${NC}"
echo -e "${BLUE}================================${NC}"

echo -e "\n${YELLOW}磁盘空间占用:${NC}"
du -sh "$COMFY_DIR/models" 2>/dev/null || echo "  无法计算"

echo -e "\n${YELLOW}下一步:${NC}"
echo "1. 如果还没有基础模型,请从 Civitai 下载"
echo "2. 安装必需的 ComfyUI 插件 (如果还没有)"
echo "3. 加载工作流: 2.5D分层动画-专业版-RTX4090优化.json"
echo "4. 开始创作! 🎨"

echo -e "\n${YELLOW}插件安装命令:${NC}"
echo "cd $COMFY_DIR/custom_nodes"
echo "git clone https://github.com/Kosinkadink/ComfyUI-AnimateDiff-Evolved"
echo "git clone https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite"
echo "git clone https://github.com/cubiq/ComfyUI_IPAdapter_plus"

echo ""

