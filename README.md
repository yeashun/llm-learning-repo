# LLM Learning Repo

这个仓库用于记录大模型应用开发的最小学习闭环:

1. 能调用一次真实的大模型 API
2. 能把实验过程记在 `notes/`
3. 能把示例代码放在 `demos/`
4. 能把评估结果放在 `evaluation/`
5. 能把样例数据放在 `datasets/`

## 目录结构

```text
llm-learning-repo/
├─ notes/          学习笔记、日报、问题记录
├─ demos/          最小可运行示例
├─ evaluation/     评估清单、运行结果
├─ datasets/       原始数据和处理后数据
├─ .env.example    环境变量模板
├─ .gitignore
└─ README.md
```

## 第一天怎么做

1. 复制 `.env.example` 为 `.env`，填入你自己的 API 配置。
2. 先跑 `demos/01_chat_completion.ps1` 或 `demos/01_chat_completion.py`。
3. 把请求是否成功、返回内容是什么、遇到的错误记到 `notes/day01.md`。
4. 把你今天使用的模型、提示词、响应结果摘要记到 `evaluation/README.md`。

## 最小调用目标

达到下面这条线就算今天合格:

- 成功向模型发出一次 `chat/completions` 或兼容请求
- 能看到返回的回答文本
- 能解释 `base_url`、`api_key`、`model`、`messages` 这四个字段的作用

## 运行方式

### PowerShell

```powershell
$env:LLM_API_KEY="你的密钥"
$env:LLM_BASE_URL="https://api.deepseek.com"
$env:LLM_MODEL="deepseek-chat"
.\demos\01_chat_completion.ps1
```

### Python

```powershell
$env:LLM_API_KEY="你的密钥"
$env:LLM_BASE_URL="https://api.deepseek.com"
$env:LLM_MODEL="deepseek-chat"
python .\demos\01_chat_completion.py
```

如果你当前终端里的 `python` 命令不可用，先激活对应虚拟环境，或者改成你本机实际的解释器路径再运行。

## 推荐约定

- 不要把真实 API Key 写进代码文件
- 统一通过环境变量传入敏感信息
- 原始数据放 `datasets/raw/`
- 清洗后的数据放 `datasets/processed/`
- 每个 demo 跑完都写 3 行笔记: 做了什么、返回了什么、下一步想验证什么
