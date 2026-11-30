#!/bin/sh
# 启动 Easel Web 工作台（本机开发模式，端口 7860）
#
# 必须清掉两类环境变量，否则 easel web / uvicorn 启动即失败：
#   1) 代理：本机 shell 里的 NO_PROXY 含 [::1]，httpx 会抛
#      InvalidURL: Invalid port: ':1]'
#   2) provider 密钥：ANTHROPIC_AUTH_TOKEN 等会被上游当成不该出现的密钥
set -e
cd "$(dirname "$0")"
mkdir -p /tmp/easel-dsh

if [ ! -x .venv/bin/easel ]; then
  echo "找不到 .venv/bin/easel。" >&2
  echo "首次请先装依赖并编前端，例如：" >&2
  echo "  bash setup.sh" >&2
  echo "  或：uv venv --python 3.12 && uv pip install -e . && (cd web/frontend && npm install && npm run build)" >&2
  exit 1
fi

exec env -u HTTP_PROXY -u HTTPS_PROXY -u http_proxy -u https_proxy \
     -u NO_PROXY -u no_proxy -u ALL_PROXY -u all_proxy -u NODE_USE_ENV_PROXY \
     -u ANTHROPIC_AUTH_TOKEN -u ANTHROPIC_API_KEY \
     -u CLAUDE_CODE_OAUTH_TOKEN \
     -u ARK_API_KEY -u XAI_API_KEY -u GEMINI_API_KEY -u VIDU_API_KEY \
     -u DASHSCOPE_API_KEY -u MINIMAX_API_KEY -u AGNES_API_KEY \
     -u OPENAI_API_KEY -u GOOGLE_APPLICATION_CREDENTIALS \
     .venv/bin/easel web --port 7860 \
     >> /tmp/easel-dsh/web.log 2>&1
