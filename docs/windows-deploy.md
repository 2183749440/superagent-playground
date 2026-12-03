# Windows 部署记录

环境：Windows 11 + PowerShell 7 + Node 24（DSH 自带运行时）。

## 启动之前

- 先把原型仓库 clone 到本地
- `pnpm install` 很可能卡在 npm 官方源，换国内镜像：`pnpm config set registry https://registry.npmmirror.com`
- `pnpm build` 生成 `lib/`

## 要改的 4 处（不改起不来）

原型按 Linux 写的，Windows 上会撞这几处：

1. `src/deployment.ts` 附近：`stateDir` 校验只认 `/` 开头的路径，改成也认 `D:\` 这样的盘符路径
2. `src/policy.ts` 附近：执行目录的路径校验，同样问题
3. `src/deployment.ts` 里给子进程设环境变量时用了 POSIX 的 `env` 程序，Windows 没有这个；改成把 PATH 直接塞进子进程环境
4. `src/app/sessions.ts`：Router 的工具白名单写死了 `bash`，Windows 的 DSH 只注册 `pwsh`，会报 `unknown global tool "bash"`；改成 `pwsh`

改完重新 `pnpm build`。

> 单账号测试时还需要一处开关：`src/sources/github.ts` 里「事件是谁发的，是自己就跳过」那行，加一个环境变量放行（如 `DSH_SUPERAGENT_ALLOW_SELF=1`）。这只是测试用，正式使用仍然需要第二个账号。

## 建 profile

```yaml
# <profile 目录>/cordis.patch.yml
- id: webserver
  config:
    host: 127.0.0.1
    port: 3082
- id: dsh-superagent
  config:
    stateDir: <运行数据目录>
```

## 启动

```powershell
$env:PATH = "<DSH 安装目录>\resources\runtime\primary-runtime\dependencies\node\bin;$env:PATH"
$dsh = "<DSH 安装目录>\resources\runtime\cli\bin\dsh.cmd"
Start-Process -FilePath $dsh -ArgumentList "--profile","superagent" -WindowStyle Hidden `
  -RedirectStandardOutput "<日志路径>" -RedirectStandardError "<错误日志路径>"
```

日志末尾会打印 `dsh web: http://127.0.0.1:3082/?token=...`，token 每次启动都变，打开面板要用它。

## 两个实测的墙

1. **github.com 的 git 通道时通时断**（`api.github.com` 稳定，`git clone` / `git push` 不稳）。Executor 干完活要 push，推不上去就交付不了。
2. **单账号不能自触发**：原型假设「别人 @ 它」，自己在自己仓库发 issue，GitHub 不产生通知，它收不到。要么加第二个账号当协作者，要么用上面的测试开关。

## 结果

能收到事件，但「收到事件之后叫醒 Router」这段走不通：Router 的会话建出来了，里面是空的（只有头部，225 个字符，一个回合都没跑）。试过把 `eval.mode` 从 `observe` 改成 `auto`、加专项规则、多发评论，结果一样。
