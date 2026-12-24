# PaxStella 自动更新通道

这个仓库只做一件事：通过 GitHub Releases 保存 `PaxStella.exe`，并由仓库根目录的
`latest.json` 告知客户端当前版本、下载地址、文件大小和 SHA-256。

## 当前状态

- App 标识：`PaxStella`
- 当前版本：`1.0.0`
- 更新资产：`PaxStella.exe`，普通用户只需要这一个文件
- 清单地址：`https://raw.githubusercontent.com/LuoDingDang/PaxStella-updates/main/latest.json`
- 备用清单：`https://github.com/LuoDingDang/PaxStella-updates/releases/latest/download/latest.json`

## 客户端怎么工作

更新客户端已经编译进 `PaxStella.exe`。程序启动后会在后台执行：

1. 读取 `latest.json`，按数字比较版本号。
2. 只有远程版本更高时才下载 `PaxStella.exe`。
3. 核对文件大小和 SHA-256。
4. 校验通过后替换当前 EXE，旧文件保留为 `PaxStella.exe.old`。
5. 新版本在下次启动时生效；单次网络失败不会影响当前程序运行。

日志位于 `%LOCALAPPDATA%\PaxStella\update.log`。普通用户无需安装 Python、Node
或 PowerShell 模块，也无需手动解压。

`v1.0.0` 是第一个带自动更新功能的版本。更早的、不含更新器的旧 EXE 不会自行升级，
需要用户最后手动替换一次 `PaxStella.exe`；以后发布的版本可以自动更新。

## 发布新版本

在源码副本 `work\Neptune` 中修改版本号：

`recovered\application_owner\paxstella_version.hpp`

```cpp
#define PAXSTELLA_CLIENT_VERSION L"1.0.1"
```

重新编译 Release x64 后，把新生成的 EXE 放到 `dist\PaxStella.exe`，再执行：

```powershell
& 'C:\Program Files\Python314\python.exe' tools\publish.py `
  --version 1.0.1 `
  --files dist\PaxStella.exe `
  --notes "修复问题并更新版本" `
  --push-manifest
```

脚本会创建 `v1.0.1` Release、上传 EXE 和 `latest.json`，并把根目录清单提交回本仓库。
不要在 GitHub 网页上手动修改根目录 `latest.json`。

也可以用仓库根目录的 `publish-next.ps1` 完成“改版本号、编译、上传”：

```powershell
.\publish-next.ps1 -Version 1.0.1 -Notes "修复问题并更新版本"
```

## 注意

- 仓库必须是公开的，Release 资产才能免登录下载。
- 发布版本号必须递增；客户端不会把相同版本号重新下载一遍。
- 不要上传私钥、账号令牌或用户配置。
- 国内镜像属于第三方服务，客户端已配置多镜像回退和 GitHub 直连兜底。
- 当前清单没有强制签名；SHA-256 可以发现损坏、截断或下载内容不符，但高安全场景应进一步启用清单签名。
