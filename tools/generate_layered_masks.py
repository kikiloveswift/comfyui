#!/usr/bin/env python3
"""
分层遮罩生成工具
用于 2.5D 动画角色的自动分层遮罩生成

依赖:
pip install opencv-python numpy pillow segment-anything
"""

import cv2
import numpy as np
from PIL import Image
import argparse
import os
from pathlib import Path


class LayeredMaskGenerator:
    """分层遮罩生成器"""
    
    def __init__(self, input_image_path, output_dir="masks"):
        self.input_path = input_image_path
        self.output_dir = Path(output_dir)
        self.output_dir.mkdir(exist_ok=True)
        
        # 加载图像
        self.image = cv2.imread(str(input_image_path))
        if self.image is None:
            raise ValueError(f"无法加载图像: {input_image_path}")
        
        self.height, self.width = self.image.shape[:2]
        print(f"✓ 加载图像: {self.width}x{self.height}")
    
    def create_body_proportions(self):
        """
        基于标准人体比例创建初始分层点
        假设角色为标准 8 头身，居中站立
        """
        # 假设角色居中，占图像 80% 高度
        char_top = int(self.height * 0.1)
        char_bottom = int(self.height * 0.9)
        char_height = char_bottom - char_top
        
        # 标准人体比例点 (8头身)
        proportions = {
            'top': char_top,
            'chin': char_top + int(char_height * 0.125),    # 1/8 头部底部
            'neck': char_top + int(char_height * 0.14),     # 颈部
            'shoulders': char_top + int(char_height * 0.18), # 肩膀
            'chest': char_top + int(char_height * 0.30),    # 胸部
            'waist': char_top + int(char_height * 0.45),    # 腰部
            'hips': char_top + int(char_height * 0.58),     # 胯部
            'knees': char_top + int(char_height * 0.75),    # 膝盖
            'ankles': char_top + int(char_height * 0.92),   # 脚踝
            'bottom': char_bottom,
            'center_x': self.width // 2,
            'body_width': int(self.width * 0.25)  # 假设身体宽度
        }
        
        return proportions
    
    def create_head_mask(self, proportions, feather=3):
        """生成头部遮罩"""
        mask = np.zeros((self.height, self.width), dtype=np.uint8)
        
        # 头部区域 (椭圆)
        center = (proportions['center_x'], 
                  (proportions['top'] + proportions['chin']) // 2)
        axes = (int(proportions['body_width'] * 0.8),  # 宽度
                proportions['chin'] - proportions['top'])  # 高度
        
        cv2.ellipse(mask, center, axes, 0, 0, 360, 255, -1)
        
        # 颈部扩展
        neck_rect = [
            proportions['center_x'] - proportions['body_width'] // 4,
            proportions['chin'],
            proportions['body_width'] // 2,
            proportions['neck'] - proportions['chin'] + 5  # 与身体重叠
        ]
        cv2.rectangle(mask, 
                     (neck_rect[0], neck_rect[1]),
                     (neck_rect[0] + neck_rect[2], neck_rect[1] + neck_rect[3]),
                     255, -1)
        
        # 羽化边缘
        if feather > 0:
            mask = cv2.GaussianBlur(mask, (feather*2+1, feather*2+1), 0)
        
        return mask
    
    def create_body_mask(self, proportions, feather=3):
        """生成身体遮罩"""
        mask = np.zeros((self.height, self.width), dtype=np.uint8)
        
        # 躯干区域 (梯形 - 上窄下宽)
        pts = np.array([
            # 肩膀 (上)
            [proportions['center_x'] - int(proportions['body_width'] * 0.9),
             proportions['shoulders']],
            [proportions['center_x'] + int(proportions['body_width'] * 0.9),
             proportions['shoulders']],
            # 胯部 (下)
            [proportions['center_x'] + int(proportions['body_width'] * 0.85),
             proportions['hips']],
            [proportions['center_x'] - int(proportions['body_width'] * 0.85),
             proportions['hips']],
        ], np.int32)
        
        cv2.fillPoly(mask, [pts], 255)
        
        # 颈部连接 (与头部重叠)
        neck_rect = [
            proportions['center_x'] - proportions['body_width'] // 4,
            proportions['neck'] - 5,  # 向上重叠
            proportions['body_width'] // 2,
            proportions['shoulders'] - proportions['neck'] + 5
        ]
        cv2.rectangle(mask, 
                     (neck_rect[0], neck_rect[1]),
                     (neck_rect[0] + neck_rect[2], neck_rect[1] + neck_rect[3]),
                     255, -1)
        
        if feather > 0:
            mask = cv2.GaussianBlur(mask, (feather*2+1, feather*2+1), 0)
        
        return mask
    
    def create_arm_mask(self, proportions, side='both', feather=4):
        """
        生成手臂遮罩
        side: 'left', 'right', 'both'
        """
        mask = np.zeros((self.height, self.width), dtype=np.uint8)
        
        arm_width = int(proportions['body_width'] * 0.35)
        arm_length = proportions['hips'] - proportions['shoulders']
        
        def draw_arm(x_offset):
            # 上臂
            upper_arm = [
                int(proportions['center_x'] + x_offset),
                proportions['shoulders'],
                arm_width,
                int(arm_length * 0.5)
            ]
            cv2.ellipse(mask,
                       (upper_arm[0] + upper_arm[2]//2, 
                        upper_arm[1] + upper_arm[3]//2),
                       (upper_arm[2]//2, upper_arm[3]//2),
                       0, 0, 360, 255, -1)
            
            # 前臂
            forearm = [
                int(proportions['center_x'] + x_offset),
                proportions['shoulders'] + int(arm_length * 0.45),
                arm_width,
                int(arm_length * 0.55) + 20  # 扩展到手
            ]
            cv2.ellipse(mask,
                       (forearm[0] + forearm[2]//2,
                        forearm[1] + forearm[3]//2),
                       (forearm[2]//2, forearm[3]//2),
                       0, 0, 360, 255, -1)
        
        # 绘制手臂
        if side in ['left', 'both']:
            # 左臂 (图像右侧)
            draw_arm(int(proportions['body_width'] * 0.9))
        
        if side in ['right', 'both']:
            # 右臂 (图像左侧)
            draw_arm(-int(proportions['body_width'] * 1.9))
        
        if feather > 0:
            mask = cv2.GaussianBlur(mask, (feather*2+1, feather*2+1), 0)
        
        return mask
    
    def create_leg_mask(self, proportions, side='both', feather=4):
        """
        生成腿部遮罩
        side: 'left', 'right', 'both'
        """
        mask = np.zeros((self.height, self.width), dtype=np.uint8)
        
        leg_width = int(proportions['body_width'] * 0.5)
        leg_spacing = int(proportions['body_width'] * 0.2)
        
        def draw_leg(x_offset):
            # 大腿
            thigh = [
                int(proportions['center_x'] + x_offset),
                proportions['hips'],
                leg_width,
                proportions['knees'] - proportions['hips']
            ]
            cv2.ellipse(mask,
                       (thigh[0] + thigh[2]//2,
                        thigh[1] + thigh[3]//2),
                       (thigh[2]//2, thigh[3]//2),
                       0, 0, 360, 255, -1)
            
            # 小腿 + 脚
            calf = [
                int(proportions['center_x'] + x_offset),
                proportions['knees'] - 10,  # 与大腿重叠
                int(leg_width * 0.8),
                proportions['bottom'] - proportions['knees'] + 10
            ]
            cv2.ellipse(mask,
                       (calf[0] + calf[2]//2,
                        calf[1] + calf[3]//2),
                       (calf[2]//2, calf[3]//2),
                       0, 0, 360, 255, -1)
        
        if side in ['left', 'both']:
            draw_leg(leg_spacing)
        
        if side in ['right', 'both']:
            draw_leg(-leg_spacing - leg_width)
        
        if feather > 0:
            mask = cv2.GaussianBlur(mask, (feather*2+1, feather*2+1), 0)
        
        return mask
    
    def create_full_character_mask(self, feather=2):
        """生成完整角色遮罩 (用于背景分离)"""
        mask = np.zeros((self.height, self.width), dtype=np.uint8)
        
        props = self.create_body_proportions()
        
        # 合并所有层
        mask = cv2.max(mask, self.create_head_mask(props, 0))
        mask = cv2.max(mask, self.create_body_mask(props, 0))
        mask = cv2.max(mask, self.create_arm_mask(props, 'both', 0))
        mask = cv2.max(mask, self.create_leg_mask(props, 'both', 0))
        
        # 形态学操作填充空隙
        kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (15, 15))
        mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, kernel)
        
        if feather > 0:
            mask = cv2.GaussianBlur(mask, (feather*2+1, feather*2+1), 0)
        
        return mask
    
    def visualize_masks(self, masks_dict):
        """可视化所有遮罩"""
        colors = {
            'head': (255, 100, 100),    # 红色
            'body': (100, 255, 100),    # 绿色
            'arms': (100, 100, 255),    # 蓝色
            'legs': (255, 255, 100),    # 黄色
            'full': (255, 255, 255)     # 白色
        }
        
        # 创建合成图
        overlay = self.image.copy()
        
        for name, mask in masks_dict.items():
            if name == 'full':
                continue
            color = colors.get(name, (128, 128, 128))
            mask_3ch = cv2.cvtColor(mask, cv2.COLOR_GRAY2BGR)
            colored = np.zeros_like(self.image)
            colored[:] = color
            overlay = cv2.addWeighted(overlay, 1.0, 
                                     cv2.bitwise_and(colored, colored, mask=mask),
                                     0.4, 0)
        
        # 保存可视化
        vis_path = self.output_dir / "masks_visualization.png"
        cv2.imwrite(str(vis_path), overlay)
        print(f"✓ 可视化保存: {vis_path}")
        
        return overlay
    
    def generate_all_masks(self, separate_limbs=False):
        """
        生成所有遮罩
        separate_limbs: 是否分离左右手臂/腿部
        """
        props = self.create_body_proportions()
        masks = {}
        
        print("\n生成遮罩...")
        
        # 头部
        print("  [1/4] 头部遮罩...")
        masks['head'] = self.create_head_mask(props, feather=3)
        
        # 身体
        print("  [2/4] 身体遮罩...")
        masks['body'] = self.create_body_mask(props, feather=3)
        
        # 手臂
        print("  [3/4] 手臂遮罩...")
        if separate_limbs:
            masks['left_arm'] = self.create_arm_mask(props, 'left', feather=4)
            masks['right_arm'] = self.create_arm_mask(props, 'right', feather=4)
        else:
            masks['arms'] = self.create_arm_mask(props, 'both', feather=4)
        
        # 腿部
        print("  [4/4] 腿部遮罩...")
        if separate_limbs:
            masks['left_leg'] = self.create_leg_mask(props, 'left', feather=4)
            masks['right_leg'] = self.create_leg_mask(props, 'right', feather=4)
        else:
            masks['legs'] = self.create_leg_mask(props, 'both', feather=4)
        
        # 完整角色
        masks['full'] = self.create_full_character_mask(feather=2)
        
        return masks
    
    def save_masks(self, masks_dict):
        """保存所有遮罩"""
        print("\n保存遮罩文件...")
        saved_files = []
        
        for name, mask in masks_dict.items():
            filename = f"{name}_mask.png"
            filepath = self.output_dir / filename
            
            # 确保遮罩是 0-255 范围
            mask_normalized = np.clip(mask, 0, 255).astype(np.uint8)
            
            # 保存
            cv2.imwrite(str(filepath), mask_normalized)
            print(f"  ✓ {filename}")
            saved_files.append(str(filepath))
        
        return saved_files
    
    def create_guide_image(self, props):
        """创建参考线图像"""
        guide = self.image.copy()
        
        # 绘制参考线
        lines = [
            ('头顶', props['top'], (255, 0, 0)),
            ('下巴', props['chin'], (255, 100, 0)),
            ('颈部', props['neck'], (255, 150, 0)),
            ('肩膀', props['shoulders'], (255, 200, 0)),
            ('腰部', props['waist'], (200, 200, 0)),
            ('胯部', props['hips'], (100, 255, 0)),
            ('膝盖', props['knees'], (0, 255, 100)),
            ('脚踝', props['ankles'], (0, 200, 255)),
        ]
        
        for label, y, color in lines:
            cv2.line(guide, (0, y), (self.width, y), color, 2)
            cv2.putText(guide, label, (10, y - 5),
                       cv2.FONT_HERSHEY_SIMPLEX, 0.6, color, 2)
        
        # 中心线
        cv2.line(guide, (props['center_x'], 0),
                (props['center_x'], self.height), (0, 255, 255), 2)
        
        guide_path = self.output_dir / "proportions_guide.png"
        cv2.imwrite(str(guide_path), guide)
        print(f"✓ 比例参考线: {guide_path}")
        
        return guide


def main():
    parser = argparse.ArgumentParser(
        description="2.5D 动画分层遮罩生成工具",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
示例:
  # 基础使用
  python generate_layered_masks.py character.png
  
  # 分离左右手臂和腿部
  python generate_layered_masks.py character.png --separate-limbs
  
  # 指定输出目录
  python generate_layered_masks.py character.png -o my_masks/
        """
    )
    
    parser.add_argument('input', type=str,
                       help='输入角色图像路径')
    parser.add_argument('-o', '--output', type=str, default='masks',
                       help='输出目录 (默认: masks/)')
    parser.add_argument('--separate-limbs', action='store_true',
                       help='分离左右手臂和腿部 (用于走路等动画)')
    parser.add_argument('--no-viz', action='store_true',
                       help='不生成可视化图像')
    
    args = parser.parse_args()
    
    # 检查输入文件
    if not os.path.exists(args.input):
        print(f"❌ 错误: 文件不存在 - {args.input}")
        return 1
    
    print("=" * 60)
    print("  2.5D 分层遮罩生成工具")
    print("=" * 60)
    
    try:
        # 创建生成器
        generator = LayeredMaskGenerator(args.input, args.output)
        
        # 生成比例参考线
        props = generator.create_body_proportions()
        generator.create_guide_image(props)
        
        # 生成所有遮罩
        masks = generator.generate_all_masks(separate_limbs=args.separate_limbs)
        
        # 保存遮罩
        saved_files = generator.save_masks(masks)
        
        # 可视化
        if not args.no_viz:
            print("\n生成可视化...")
            generator.visualize_masks(masks)
        
        # 统计
        print("\n" + "=" * 60)
        print(f"✓ 完成! 共生成 {len(saved_files)} 个遮罩文件")
        print(f"✓ 输出目录: {args.output}/")
        print("=" * 60)
        
        print("\n下一步:")
        print("1. 查看 masks_visualization.png 检查遮罩质量")
        print("2. 查看 proportions_guide.png 确认身体比例")
        print("3. 如果需要，用 Photoshop/GIMP 手动调整遮罩")
        print("4. 将遮罩文件导入 ComfyUI 工作流")
        
        return 0
        
    except Exception as e:
        print(f"\n❌ 错误: {e}")
        import traceback
        traceback.print_exc()
        return 1


if __name__ == '__main__':
    exit(main())

