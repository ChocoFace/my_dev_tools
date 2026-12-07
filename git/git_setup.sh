#!/bin/bash
#这个是帮助初次服务器上传到git上需要连接ssh
#
#1.添加执行权限 chmod +x git_setup.sh
#2.运行脚本 ./git_setup.sh your_email@example.com
#3.自己去建立一个项目库，然后就可以将自己的项目库连接发给ai了
set -e

EMAIL="${1:-your_email@example.com}"
KEY_PATH="$HOME/.ssh/id_ed25519"

# 1. 创建 SSH 密钥（已有则跳过）
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

if [ ! -f "$KEY_PATH" ]; then
    ssh-keygen -t ed25519 -N "" -f "$KEY_PATH" -C "$EMAIL"
    echo "SSH 密钥生成成功。"
else
    echo "检测到已有 SSH 密钥，跳过生成。"
fi

# 2. 打印公钥
echo ""
echo "========== 请复制下面的公钥 =========="
cat "${KEY_PATH}.pub"
echo "======================================"
echo "请添加到 GitHub -> Settings -> SSH and GPG keys -> New SSH key"

# 3. 等待用户确认
read -r -p "添加完成后，输入 y 继续: " confirm

if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "已退出，请添加公钥后重新运行脚本。"
    exit 1
fi

# 4. 测试 SSH 身份认证
echo ""
echo "正在测试 GitHub SSH 认证..."

set +e
SSH_OUTPUT=$(ssh -T -o StrictHostKeyChecking=accept-new git@github.com 2>&1)
SSH_STATUS=$?
set -e

echo "$SSH_OUTPUT"

if [[ "$SSH_OUTPUT" == *"successfully authenticated"* ]]; then
    echo ""
    echo "GitHub SSH 环境初始化成功！"
    echo "后续可以使用 Codex 配置仓库、commit 和 push。"
else
    echo ""
    echo "SSH 认证失败，请检查公钥是否正确添加。"
    exit 1
fi