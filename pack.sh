#!/bin/bash

# Minecraft Bedrock Add-on 打包脚本
# 用于将 Wolf Auto Attack V2 Add-on 打包成 .mcaddon 文件

# 设置变量
ADDON_NAME="Wolf_Auto_Attack_V2"
TEMP_DIR="tmp_pack"
MANIFEST_FILE="manifest.json"
ICON_FILE="pack_icon.png"
ENTITIES_DIR="entities"

# 颜色输出
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Minecraft Bedrock Add-on 打包工具 ===${NC}"

# 检查必要文件是否存在
echo -e "${YELLOW}检查必要文件...${NC}"
if [ ! -f "$MANIFEST_FILE" ]; then
    echo -e "${RED}错误: manifest.json 文件不存在！${NC}"
    exit 1
fi

if [ ! -f "$ICON_FILE" ]; then
    echo -e "${RED}错误: pack_icon.png 文件不存在！${NC}"
    exit 1
fi

if [ ! -d "$ENTITIES_DIR" ]; then
    echo -e "${RED}错误: entities 目录不存在！${NC}"
    exit 1
fi

echo -e "${GREEN}✓ 所有必要文件都存在${NC}"

# 从 manifest.json 读取版本信息
VERSION=$(grep -o '"version": \[[0-9, ]*\]' "$MANIFEST_FILE" | grep -o '[0-9]*' | tr '\n' '.' | sed 's/\.$//')
if [ -z "$VERSION" ]; then
    echo -e "${YELLOW}警告: 无法从 manifest.json 读取版本信息，使用默认版本${NC}"
    VERSION="2.0.0"
fi

echo -e "${YELLOW}Add-on 版本: $VERSION${NC}"

# 创建输出文件名
OUTPUT_FILE="${ADDON_NAME}_v${VERSION}.mcpack"

# 清理之前的打包文件
if [ -f "$OUTPUT_FILE" ]; then
    echo -e "${YELLOW}删除旧的打包文件...${NC}"
    rm "$OUTPUT_FILE"
fi

# 创建临时目录
echo -e "${YELLOW}创建临时目录...${NC}"
mkdir -p "$TEMP_DIR"

# 复制文件到临时目录
echo -e "${YELLOW}复制文件...${NC}"
cp "$MANIFEST_FILE" "$TEMP_DIR/"
cp "$ICON_FILE" "$TEMP_DIR/"
cp -r "$ENTITIES_DIR" "$TEMP_DIR/"

# 检查是否有其他资源文件（如物品、函数等）
for dir in items blocks functions animations animation_controllers render_controllers textures sounds; do
    if [ -d "$dir" ]; then
        echo -e "${YELLOW}找到 $dir 目录，正在复制...${NC}"
        cp -r "$dir" "$TEMP_DIR/"
    fi
done

# 打包文件
echo -e "${YELLOW}正在打包...${NC}"
cd "$TEMP_DIR"
zip -r "../$OUTPUT_FILE" . -q
cd ..

# 检查打包是否成功
if [ -f "$OUTPUT_FILE" ]; then
    FILE_SIZE=$(ls -lh "$OUTPUT_FILE" | awk '{print $5}')
    echo -e "${GREEN}✓ 打包成功！${NC}"
    echo -e "${GREEN}文件: $OUTPUT_FILE${NC}"
    echo -e "${GREEN}大小: $FILE_SIZE${NC}"
else
    echo -e "${RED}✗ 打包失败！${NC}"
    exit 1
fi

# 清理临时目录
echo -e "${YELLOW}清理临时文件...${NC}"
rm -rf "$TEMP_DIR"

echo -e "${GREEN}=== 打包完成 ===${NC}"
echo -e "${YELLOW}你可以将 '$OUTPUT_FILE' 文件导入到 Minecraft Bedrock 版中使用${NC}"
