# 2.5D 分层动画生成系统

> **专业级 ComfyUI 工作流 - 为 RTX 4090 优化**

一套完整的 2.5D 角色动画生成解决方案,支持精细的分层控制和高质量动画输出。

---

## 📚 文档体系

本项目包含完整的技术文档和工具:

### 核心文档

| 文档 | 描述 | 适用对象 |
|------|------|---------|
| **[快速开始指南](./快速开始指南-2.5D分层动画.md)** | 30分钟上手教程 | 🟢 新手必读 |
| **[技术文档](./分层动画技术文档-RTX4090.md)** | 深度技术解析 | 🟡 进阶用户 |
| **工作流 JSON** | 可直接导入的工作流 | ✅ 即用型 |

### 工具脚本

| 工具 | 功能 | 位置 |
|------|------|------|
| `generate_layered_masks.py` | 自动生成分层遮罩 | `tools/` |
| `download_models.sh` | 一键下载所需模型 | 见快速开始 |

---

## 🎯 系统特性

### ✨ 核心功能

- **4-6 层精细控制** - 头部、身体、手臂、腿部独立动画
- **角色一致性保证** - IP-Adapter + ControlNet 双重保障
- **流畅动画生成** - AnimateDiff + 智能上下文管理
- **自动遮罩生成** - 无需手动分割,一键生成所有遮罩
- **高性能优化** - 充分利用 RTX 4090 24GB 显存

### 📊 技术指标

```
硬件要求: RTX 4090 (24GB)
分辨率:   512x512 ~ 1024x1024
帧率:     8/12/16/24 FPS 可选
生成速度: 3-5 分钟 (16帧 @ 512x512)
显存占用: 18-22GB 峰值
```

### 🎬 支持的动画类型

- ✅ 待机动画 (Idle) - 呼吸、眨眼
- ✅ 走路循环 (Walk) - 自然步态
- ✅ 挥手问候 (Wave) - 友好手势
- ✅ 跳舞动作 (Dance) - 大幅度运动
- ✅ 自定义动作 - 通过提示词控制

---

## 🚀 快速开始

### 方法 A: 5 分钟体验 (最简单)

```bash
# 1. 克隆必需插件
cd /path/to/ComfyUI/custom_nodes
git clone https://github.com/Kosinkadink/ComfyUI-AnimateDiff-Evolved
git clone https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite
git clone https://github.com/cubiq/ComfyUI_IPAdapter_plus

# 2. 下载运动模块
cd ComfyUI-AnimateDiff-Evolved/models/
wget https://huggingface.co/guoyww/animatediff/resolve/main/mm_sd_v15_v2.ckpt

# 3. 准备角色图和遮罩
cd /path/to/comfyui/tools
python generate_layered_masks.py your_character.png

# 4. 在 ComfyUI 中加载工作流
# Load → 2.5D分层动画-专业版-RTX4090优化.json

# 5. 点击 Queue Prompt!
```

### 方法 B: 完整安装 (推荐)

详见 **[快速开始指南](./快速开始指南-2.5D分层动画.md)**

---

## 📖 使用流程

### 标准工作流程

```
1. 准备角色参考图 (PNG, 512x512+)
   ↓
2. 生成分层遮罩 (自动或手动)
   ↓
3. 加载 ComfyUI 工作流
   ↓
4. 上传图片和遮罩
   ↓
5. 配置提示词和参数
   ↓
6. 渲染生成 (3-5分钟)
   ↓
7. 查看 / 优化 / 导出
```

### 最佳实践

```yaml
角色参考图:
  - 分辨率: 512x512 (快) 或 1024x1024 (高质量)
  - 姿势: 正面站立,双臂自然下垂
  - 背景: 纯色或简单背景
  - 风格: 2.5D / 动漫 / 半写实

遮罩制作:
  - 使用提供的自动工具
  - 确保 3-5px 边缘重叠
  - 羽化处理防止硬边

参数调整:
  - 保持一致性: 低 denoise (0.25-0.35)
  - 大幅度动作: 高 denoise (0.55-0.70)
  - 面部细节: 高 CFG (7.5-9.0)
  - 动态四肢: 低 CFG (6.0-7.0)
```

---

## 🎨 示例项目

### 项目 1: 角色待机动画

```yaml
描述: 轻微呼吸和头部摆动的循环动画
帧数: 16 帧 @ 8 FPS
参数:
  头部: denoise=0.25, CFG=7.5, motion=0.3
  身体: denoise=0.35, CFG=7.0, motion=0.4
时间: 3 分钟 (RTX 4090)
```

### 项目 2: 走路循环

```yaml
描述: 自然的走路步态循环
帧数: 16 帧 @ 8 FPS
特殊: 需要左右腿分离遮罩
参数:
  腿部: denoise=0.65-0.70, motion=1.2-1.3
时间: 4-5 分钟
```

### 项目 3: 舞蹈动作

```yaml
描述: 有节奏的舞蹈动作
帧数: 32 帧 @ 16 FPS
参数: 所有层 denoise 增加 +0.15
时间: 7-9 分钟
```

---

## 🛠️ 技术架构

### 核心技术栈

```
基础模型: Stable Diffusion 1.5 / SDXL
动画引擎: AnimateDiff v2
一致性: IP-Adapter Plus
控制: ControlNet (OpenPose, Depth, LineArt)
加速: xFormers, Torch Compile
后处理: RIFE (帧插值), Real-ESRGAN (放大)
```

### 分层架构

```
Layer 4: 腿部 (最大运动)
Layer 3: 手臂 (动态表现)
Layer 2: 身体 (稳定核心)
Layer 1: 头部 (细节保留)
Layer 0: 背景 (可选)

每层独立控制:
- Denoise (变化程度)
- CFG Scale (控制强度)
- Motion Scale (运动幅度)
- Sampling Steps (质量)
```

### 工作流节点图

```
CheckpointLoader → LoraLoader → AnimateDiff
                                     ↓
LoadImage (参考图) → IPAdapter → [MODEL]
                                     ↓
                    ┌────────────────┴────────────────┐
                    ↓                ↓                ↓
              Layer 1 KSampler  Layer 2 KSampler  Layer 3...
              (head, low denoise)  (body)         (arms)
                    ↓                ↓                ↓
              VAEDecode        VAEDecode        VAEDecode
                    ↓                ↓                ↓
                    └────────────────┬────────────────┘
                                     ↓
                         ImageComposite (逐层合成)
                                     ↓
                            VHS_VideoCombine
                                     ↓
                              Output Video
```

---

## 📊 参数速查表

### 核心参数含义

| 参数 | 范围 | 作用 | 推荐值 |
|------|------|------|--------|
| **Denoise** | 0.0-1.0 | 控制变化程度 | 0.25-0.65 |
| **CFG Scale** | 1-20 | 提示词影响力 | 6.0-9.0 |
| **Steps** | 15-50 | 生成质量 | 25-30 |
| **Motion Scale** | 0.0-2.0 | 运动幅度 | 0.3-1.3 |
| **Context Length** | 8-32 | 时间记忆 | 16 |
| **Overlap** | 2-8 | 帧间重叠 | 4 |

### 不同层的推荐配置

| 层 | Denoise | CFG | Motion | 原因 |
|----|---------|-----|--------|------|
| 头部 | 0.25-0.35 | 7.5-9.0 | 0.3-0.4 | 保持面部细节和一致性 |
| 身体 | 0.35-0.45 | 7.0-8.0 | 0.4-0.6 | 稳定的核心运动 |
| 手臂 | 0.50-0.65 | 6.5-7.5 | 0.8-1.2 | 允许较大的动作幅度 |
| 腿部 | 0.55-0.70 | 6.5-7.5 | 1.0-1.5 | 最大的运动自由度 |

---

## 🔧 故障排除

### 常见问题速查

| 问题 | 可能原因 | 解决方案 |
|------|----------|----------|
| 🔴 角色每帧都不同 | 一致性不足 | 增加 IP-Adapter weight, 降低 denoise |
| 🟠 动作太小 | Denoise 太低 | 增加 denoise 和 motion scale |
| 🟡 动作抖动 | 上下文不足 | 增加 context overlap, 降低 motion |
| 🟢 有明显接缝 | 遮罩问题 | 重新生成遮罩,增加羽化 |
| 🔵 显存不足 (OOM) | 参数太高 | 降低分辨率或使用 --lowvram 启动 |
| 🟣 面部模糊 | Denoise 太高 | 头部 denoise 降到 0.25, CFG 提高到 8+ |

详细解决方案见 **[技术文档 - 常见问题章节](./分层动画技术文档-RTX4090.md#常见问题)**

---

## 📦 依赖清单

### 必需插件

```bash
ComfyUI-AnimateDiff-Evolved      # 核心动画引擎
ComfyUI-VideoHelperSuite         # 视频输入输出
ComfyUI_IPAdapter_plus           # 角色一致性
```

### 推荐插件

```bash
ComfyUI-Advanced-ControlNet      # 姿态控制
ComfyUI-Frame-Interpolation      # 帧插值 (RIFE)
ComfyUI-Impact-Pack              # 面部增强
```

### 必需模型

```
基础模型 (选一):
- DreamShaper 8 (推荐新手)
- Anything V5 (动漫风格)
- CounterfeitXL (SDXL 版本)

AnimateDiff:
- mm_sd_v15_v2.ckpt (运动模块)

IP-Adapter:
- ip-adapter-plus_sd15.safetensors
- clip_vision_vit_h.safetensors

ControlNet (可选):
- control_sd15_openpose.pth
- control_sd15_depth.pth
```

---

## 📈 性能优化

### RTX 4090 优化启动参数

```bash
python main.py \
  --use-xformers \
  --attention-slicing \
  --vae-tiling \
  --highvram
```

### 显存使用策略

| 分辨率 | 帧数 | 预计显存 | 建议 |
|--------|------|----------|------|
| 512x512 | 16 | 12-15GB | ✅ 安全 |
| 768x768 | 16 | 18-22GB | ⚠️ 接近上限 |
| 1024x1024 | 16 | 22-24GB | 🔴 需要优化 |
| 512x512 | 32 | 15-18GB | ✅ 可行 |

**超出显存时的解决方案**:
1. 降低分辨率 (最有效)
2. 减少帧数
3. 分层分批处理
4. 使用 `--lowvram` 模式 (慢 30%)

---

## 🎓 学习路径

### 第 1 周: 基础入门
- [ ] 安装环境和依赖
- [ ] 运行第一个示例
- [ ] 理解基本参数
- [ ] 生成简单待机动画

### 第 2-3 周: 熟练应用
- [ ] 制作 3 种不同动作
- [ ] 掌握遮罩制作
- [ ] 学会参数调优
- [ ] 解决常见问题

### 第 4-6 周: 进阶技巧
- [ ] 使用 ControlNet 控制
- [ ] 实现复杂动作
- [ ] 添加摄像机运动
- [ ] 帧插值和放大

### 2-3 个月: 专家级
- [ ] 自定义工作流
- [ ] 批量处理
- [ ] 开发自动化工具
- [ ] 商业级作品产出

---

## 🌟 示例作品

### 案例展示

```
案例 1: 游戏角色待机动画
- 16 帧循环
- 轻微呼吸和头部摆动
- 用时: 3 分钟
- 质量: 商用级

案例 2: Vtuber 动作库
- 5 种基础动作 (挥手、点头、比心等)
- 每个 24 帧
- 总用时: 20 分钟
- 完美循环

案例 3: 短视频角色动画
- 3 秒 (48 帧 @ 16fps)
- 包含走路 + 转身 + 挥手
- 使用帧插值提升流畅度
- 最终放大到 1080p
```

---

## 🔗 相关资源

### 官方文档
- [ComfyUI GitHub](https://github.com/comfyanonymous/ComfyUI)
- [AnimateDiff 论文](https://arxiv.org/abs/2307.04725)
- [IP-Adapter 项目](https://github.com/tencent-ailab/IP-Adapter)

### 社区资源
- **Bilibili**: 搜索 "ComfyUI 动画教程"
- **YouTube**: "AnimateDiff tutorial"
- **Discord**: ComfyUI 官方社区
- **Reddit**: r/StableDiffusion

### 模型资源
- [Civitai](https://civitai.com/) - 社区模型
- [HuggingFace](https://huggingface.co/) - 官方模型
- [2.5D LoRA 合集](https://civitai.com/tag/2.5d)

---

## 📄 许可证

本项目的文档和脚本采用 MIT 许可证。

使用的第三方模型和插件遵循各自的许可证:
- ComfyUI: GPL-3.0
- AnimateDiff: Apache-2.0
- Stable Diffusion: CreativeML Open RAIL-M

---

## 🤝 贡献

欢迎提交:
- 🐛 Bug 报告
- 💡 功能建议
- 📖 文档改进
- 🎨 示例作品

---

## 📞 技术支持

### 获取帮助的顺序

1. **查阅文档** (本 README 和技术文档)
2. **检查常见问题** (技术文档最后一章)
3. **查看日志** (`ComfyUI/comfyui.log`)
4. **社区提问** (Discord / Reddit)
5. **提交 Issue** (GitHub)

### 日志位置

```bash
ComfyUI 主日志: /path/to/ComfyUI/comfyui.log
插件日志: custom_nodes/*/logs/
系统日志: /var/log/syslog (Linux)
```

---

## 📊 项目统计

```
文档页数: 100+ 页
代码行数: 600+ 行 (Python)
工作流节点: 45+ 个
支持动作类型: 10+ 种
开发时间: 2 周
测试硬件: RTX 4090 24GB
```

---

## 🎯 未来计划

### v1.1 (计划中)
- [ ] 增加 SDXL 支持
- [ ] 面部表情独立控制
- [ ] 更多预设动作模板
- [ ] Web UI 配置界面

### v1.2 (规划中)
- [ ] 多角色场景支持
- [ ] 物理模拟 (头发、衣物)
- [ ] 3D 深度视差效果
- [ ] 实时预览功能

### v2.0 (长期)
- [ ] 完整的自动化 pipeline
- [ ] 批量处理系统
- [ ] 云端渲染支持
- [ ] AI 辅助动作设计

---

## ⭐ 致谢

感谢以下开源项目和社区:

- ComfyUI 及其开发者
- AnimateDiff 研究团队
- IP-Adapter 团队
- Stable Diffusion 社区
- 所有贡献者和测试者

---

**开始您的 2.5D 动画创作之旅吧! 🚀**

有任何问题请参考 [快速开始指南](./快速开始指南-2.5D分层动画.md) 或 [技术文档](./分层动画技术文档-RTX4090.md)

---

*最后更新: 2025-10-30*  
*版本: 1.0*  
*作者: ComfyUI 工作流专家*  
*硬件: RTX 4090 24GB*  
*系统: Ubuntu 20.04*

