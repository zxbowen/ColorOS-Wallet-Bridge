# ColorOS Wallet Bridge · 门禁卡助手

**[⬇ 下载 Magisk 安装包 · Download for Magisk (v0.1.0)](https://github.com/zxbowen/ColorOS-Wallet-Bridge/raw/refs/heads/main/ColorOS-Wallet-Bridge.zip)**

[中文使用指南](#先看兼容性) · [English guide](#english-guide) · [反馈问题 / Issues](https://github.com/zxbowen/ColorOS-Wallet-Bridge/issues)

**中文**　刷了国际版系统后，OPPO 钱包无法登录或创建空白门禁卡？这个开源 Magisk 模块让部分 OPPO 和一加手机在一次启动中使用本机启动镜像记录的型号，并可在已适配的固件上加载用户提供的国行账号组件。目标是让你保留国际版系统，用大陆版 OPPO 钱包申请空白 NFC 门禁卡，再请物业授权录入。下一次正常重启即可退出测试。

**English**　Having trouble signing in to OPPO Wallet or creating a blank NFC access card after installing a global ROM? This open-source Magisk module lets selected OPPO and OnePlus phones use the model recorded in their own boot image for one boot. On a supported firmware build it can also load mainland China account components that you supply. The goal is to keep your global ROM, request a blank card in the mainland Chinese OPPO Wallet app and have your building manager enroll it. Reboot again to end the trial.

**作者 / Authors**　[zxbowen](https://github.com/zxbowen) & OpenAI Codex（AI 协作开发 / AI-assisted development）  
**v0.1.0** · MIT · 实验版 / Experimental · 非官方项目 / Unofficial

下载上方的 `ColorOS-Wallet-Bridge.zip`，无需解压或编译。GitHub 的 **Code → Download ZIP** 是源码包，不能直接刷入。  
Use the download link above. Select the ZIP directly in Magisk without extracting it. **Code → Download ZIP** contains the source tree and cannot be installed in Magisk.

## 先看兼容性

| 设备环境 | 可用路径 | 验证情况 |
| --- | --- | --- |
| 国行一加 15T，PLZ110，项目 25821，移植 CPH2745_17.0.2.301(EX01) | 本地提供匹配的国行账号组件 | 私有原型在 Magisk 31.1 上生成过空白卡，进入物业补录页。曾出现国际版账号进程闪退 |
| 已内置兼容的 com.oplus.account 系统组件，且符合下方型号检查 | 仅临时读取本机启动镜像的型号 | 实验路径，尚无其他机型实测 |
| 仅有国际版账号中心，且固件未适配 | 安装中止 | 需要独立验证账号组件、签名和固件布局 |

公开版做过脚本和模拟环境测试，尚未完成整包真机验证。物业录入、实际开门、重启后保留卡片的结果均待验证。Root 和钱包本身不能保证开卡成功，仍需厂商支持、安全芯片和物业设备兼容。

## 使用步骤

1. 先备份重要数据，确保知道如何在启动异常时停用 Magisk 模块。需要 Magisk 27+、NFC、eSE 和官方大陆版 OPPO 钱包（`com.finshell.wallet`）。安装器只检测包名，应用来源请自行核实。若已装私有测试模块，先移除旧模块并重启。
2. 已内置国行账号系统组件的用户可直接尝试安装。缺少该组件的一加 15T 用户请先按下一节准备两个本地文件。
3. 在 Magisk → 模块 → 从本地安装，选择本页的安装包。核对提示后重启。兼容检查失败时请保留原系统，勿强行刷入。
4. 解锁后打开钱包，自己登录大陆账号，选择「门禁卡 → 更多 → 创建空白卡」。成功后到物业处办理授权录入。请勿重复申请已生成的卡片。
5. 进入 Magisk 的后台服务阶段后，模块会把开关设为关闭，当前启动仍然生效。再次重启恢复原有型号和系统组件。以后需要再用，打开模块开关并重启。

**风险**　账号服务切换可能导致闪退、退出登录、同步异常或无法开机，切回后也可能需要重新登录。提前停用并移除模块再更新系统。若手机在后台服务启动前卡住，自动关闭可能尚未执行。可尝试 Android 安全模式停用模块，或在能访问解密数据的恢复环境中创建空文件 `/data/adb/modules/coloros_wallet_bridge/disable` 后重启。不要清空数据。

## 一加 15T 的本地组件

仅针对上表中的精确固件组合。从自己有权使用的国行 PLZ110 17.0.0.107(CN01) 固件中提取以下原始文件，复制到手机内部存储的 `Download/ColorOS-Wallet-Bridge/` 下。保留文件名，两个文件直接放在该目录内。公开包不附带或联网下载厂商软件。

| 文件 | SHA-256 |
| --- | --- |
| KeKeUserCenter.apk | `4a3aeb28836e91ed1f5cde698dade7f51c334348a7a528859c9283a624e362d0` |
| KeKeUserCenterAccount.apk | `4c1d6e735eadb752efc9a1190d61808ff37b1d6b6a147551955fecacce0dc914` |

安装器核对国际版账号 APK 和本地两个文件的散列，复制后再次校验。缺件或校验不符时停止。不要使用陌生来源的账号程序。

## 原理与限制

- 只接受 OPPO / OnePlus、带 Oplus ROM 版本的 CPH 四位数字 EX01 系统。启动镜像型号须符合 P 加两位大写字母、两位数字和结尾 0。启动镜像也可能来自移植包，这个检查不能证明真实硬件身份。
- 仅在本次启动中将 `ro.product.model` 设为本机 `ro.product.bootimage.model` 的值。没有手动指定其他机型的入口。系统固件、区域和语言保持原值。
- 设备与固件组合的摘要只保存在本机模块目录。模块脚本不联网，不读取账号密码、卡号、IMEI 或聊天记录。钱包和账号服务各自有独立的数据处理规则。
- 看到 710005（机型未在 TSM 中配置）请核实官方支持范围。看到 999101 请核对账号服务与登录状态。模块不提供厂商授权，不复制实体卡，也不写入物业权限。

## 构建与测试

在源码根目录使用 Python 3.9+ 和 POSIX shell。构建脚本只打包七个白名单文件，将两个安装入口放进 Magisk 要求的 META-INF 路径。输出文件须为新文件。

```sh
sh run.sh
sh installer.sh
python3 build.py rebuilt.zip
```

发布包 SHA-256 为 `d078519c459421a61800d9607a14aa8d4c3c229ae4e722207a4f667f4d051955`。构建脚本会打印摘要，便于比对。安装规范参考 [Magisk 开发指南](https://topjohnwu.github.io/Magisk/guides.html)。

欢迎通过 Issue 报告机型、公开固件版本、Magisk 版本、错误码及测试阶段。请勿上传账号、设备序列号、门禁卡信息、完整日志或厂商 APK。新增适配请提供对应固件的测试结果和回退记录。

MIT 许可仅覆盖本项目原创代码与文档。产品名称及厂商软件归各自权利人所有。

## English guide

### What has been tested?

A private prototype on a mainland OnePlus 15T (PLZ110, project 25821) running the CPH2745_17.0.2.301(EX01) port with Magisk 31.1 reached the building management enrollment screen after generating a blank card. The international account process crashed during testing. The public ZIP has passed script and simulated installation tests only. Physical enrollment, opening a door and card persistence after reboot are still unverified.

### Before installing

- You need Magisk 27+, NFC, an embedded secure element (eSE), and the official mainland Chinese OPPO Wallet app. Root alone is insufficient. Issuance depends on the manufacturer and enrollment requires permission from the access system operator.
- The experimental model-only path requires an existing system copy of `com.oplus.account`. The installer checks for OPPO or OnePlus branding, Oplus ROM properties, a CPHxxxx EX01 build and a compatible boot image model pattern. These checks cannot establish hardware identity or guarantee support.
- Without that account service, only the exact OnePlus 15T configuration above has a local component profile. Extract the two unmodified APKs listed in the Chinese table from your own PLZ110 17.0.0.107(CN01) firmware. Place them directly in `Download/ColorOS-Wallet-Bridge/` on the phone. The installer checks the hashes and rejects other versions. No proprietary software is included or downloaded.
- Back up your data and prepare a recovery method. Switching account services can interrupt sync, sign you out, crash apps or prevent startup. Remove older private test modules and reboot before installing.

### Install and use

1. Download **ColorOS-Wallet-Bridge.zip** at the top of this page. Open **Magisk → Modules → Install from storage**, select that ZIP, review the installer output and reboot if successful.
2. Sign in to the mainland OPPO Wallet app yourself. Choose **门禁卡 (Access cards) → 更多 (More) → 创建空白卡 (Create blank card)**. Have your property manager enroll the card. The module cannot issue permissions or clone a physical card.
3. The switch turns off when the Magisk service stage runs. The trial remains active until the next reboot. To repeat it, enable the switch and reboot. Remove the module before a system update. If startup fails before the switch turns off, try Android safe mode or create an empty `/data/adb/modules/coloros_wallet_bridge/disable` file in recovery with decrypted data access, then reboot.

### Privacy and verification

The scripts run locally and do not read account credentials, card numbers, IMEI or chat history. Wallet and account services have separate privacy policies. Report only the public model, firmware build, Magisk version, error code and test stage. Never post account details, serial numbers, access card data, full logs or proprietary APKs.

Use Python 3.9+ and a POSIX shell to run the build and test commands above. The build uses a seven-file allowlist. Compare the printed SHA-256 with the published checksum. MIT covers this project's original code and documentation only.
