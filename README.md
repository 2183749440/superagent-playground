# superagent-playground

[DeepSeek Harness 的 Super-agent 原型](https://github.com/deepseek-ai/dsh-superagent-prototype)（MIT）在一台 Windows 机器上的试装记录。

不是官方分支，也不打算维护成产品。留着当一次真实踩坑的存档。

## 试到哪一步（2026-12-02 状态）

| 环节 | 结果 |
| --- | --- |
| 依赖安装 / 构建 | 通过（npm 官方源太慢，换国内镜像） |
| Windows 启动 | 通过（改了 4 处源码，见 `docs/windows-deploy.md`） |
| 面板 / 配置页 | 通过 |
| GitHub 事件接入 | 通过（收到事件计数从 0 涨到 7） |
| 事件 → 开单 | **没通**：Router 会话建出来了但是空的，一次评估都没跑 |

结论：能跑、能收活、不能自己往下走。它真正解决的问题（一个人同时管多个会话）目前不需要，所以停在「教学样例」这一档。

## 目录

- `docs/windows-deploy.md` —— 在 Windows 上跑起来要改哪几处、怎么启动
- `scripts/start-superagent.ps1` —— 起服务并打开面板的一键脚本（PowerShell）

## 说明

原型是研究性质的：官方原话说代码大量由 Agent 生成、可能有 bug、和内部版本也不一致，性能数字来自合成负载，只作初步参考。
