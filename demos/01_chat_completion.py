"""
Minimal chat/completions smoke test using Python standard library only.

Works with many OpenAI-compatible providers by configuring:
- LLM_API_KEY
- LLM_BASE_URL
- LLM_ENDPOINT
- LLM_MODEL
"""

import json
import os
import sys
from pathlib import Path
from urllib import error, request


def load_dotenv() -> None:#加载环境变量，写在api配置，写在.env文件内
    script_dir = Path(__file__).resolve().parent
    candidates = [
        Path.cwd() / ".env",
        script_dir / ".env",
        script_dir.parent / ".env",
    ]

    env_path = next((path for path in candidates if path.is_file()), None)
    if env_path is None:
        return

    for raw_line in env_path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue

        key, value = line.split("=", 1)
        key = key.strip()
        value = value.strip()

        if not key or key in os.environ:
            continue

        if len(value) >= 2 and value[0] == value[-1] and value[0] in {"'", '"'}:
            value = value[1:-1]

        os.environ[key] = value


def require_env(name: str) -> str:#api配置验证
    value = os.getenv(name, "").strip()
    if not value:
        raise ValueError(f"Missing environment variable: {name}")
    return value


def main() -> int:
    load_dotenv()

    try:
        api_key = require_env("LLM_API_KEY")#身份认证密钥，证明有权限使用API
        base_url = require_env("LLM_BASE_URL").rstrip("/")#API服务器地址，不同提供商网址不同
        model = require_env("LLM_MODEL")#模型选择，根据使用需求指定、变换AI模型
        endpoint = os.getenv("LLM_ENDPOINT", "/chat/completions").strip() or "/chat/completions"
        system_prompt = os.getenv("LLM_SYSTEM_PROMPT", "You are a helpful assistant.")
        user_prompt = os.getenv("LLM_USER_PROMPT", "对比长江大学与深圳大学")
    except ValueError as exc:
        print(str(exc), file=sys.stderr)
        return 1

    if not endpoint.startswith("/"):
        endpoint = "/" + endpoint

    url = base_url + endpoint
    payload = {
        "model": model,
        "messages": [#对话内容
            {"role": "system", "content": system_prompt},#系统角色，初始定义 AI 的行为边界
            {"role": "user", "content": user_prompt},#用户问题
        ],
        "temperature": 0.2,
        "stream": False,
    }

    body = json.dumps(payload).encode("utf-8")
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
    }

    req = request.Request(url, data=body, headers=headers, method="POST")

    try:
        with request.urlopen(req, timeout=60) as resp:
            raw = resp.read().decode("utf-8")
    except error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")
        print(f"HTTP {exc.code}", file=sys.stderr)
        print(detail, file=sys.stderr)
        return 2
    except Exception as exc:
        print(f"Request failed: {exc}", file=sys.stderr)
        return 3

    try:
        data = json.loads(raw)
    except json.JSONDecodeError:
        print("Non-JSON response:")
        print(raw)
        return 4

    content = data.get("choices", [{}])[0].get("message", {}).get("content")

    print("=== Request URL ===")
    print(url)
    print("\n=== Model Reply ===")
    if content:
        print(content)
    else:
        print(json.dumps(data, ensure_ascii=False, indent=2))

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
