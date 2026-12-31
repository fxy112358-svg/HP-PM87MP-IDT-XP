# HP PM87MP · IDT audio fix for Windows XP x86

Restore sound from the rear green jack when IDT reports it as the front pink microphone. This is an unofficial **post-install registry patch**. The driver binaries are unchanged and are not included.

## Compatibility

- HP PM87MP, Windows XP 32-bit, IDT 5.10.6427.0
- HDAUDIO\FUNC_01&VEN_111D&DEV_76F3&SUBSYS_103C2AF7 (tested revision 1002)
- The two settings below restored playback on one machine after manual testing. The new combined script has not been tested on XP hardware. The IDT panel can still show the wrong jack. Microphone input and other ports are unverified.

## Install and undo

1. Install IDT 5.10.6427.0 using STHDA.INF and restart. [Third-party driver archive](https://dl.driverpack.io/driverpacks/repack/Sound_IDT/IDT/HP/All5x86x64/HP_5.10.6427_NetGui/IDT-HP-All5x86x64-HP_5.10.6427_NetGui-drp.zip). Reference SHA-256 for the archive used during testing is B25D4A5A78C5946DA52FD0BE567B846DDAE3F4B23120AA68A9669352F686B659. Verify the driver source independently.
2. Download [the release ZIP](https://github.com/fxy112358-svg/HP-PM87MP-IDT-XP/releases/latest/download/PM87MP-XP-v1.0.zip) on a modern computer. Extract into a writable folder on XP. Lower speaker volume.
3. As an administrator, open PM87MP.vbs with Windows Script Host. Choose **Yes** to apply, **No** to restore stock driver values, or **Cancel** to exit. Restart XP and test the rear green jack.
4. A local .reg backup of both previous values is created before writing. To undo the last change exactly, import that backup on the same driver installation and restart. Never share the backup or reuse it after reinstalling the driver.

## 中文说明

适用于惠普 PM87MP 主板的 XP 32 位系统。先安装上方指定版本的 IDT 驱动并重启。解压补丁，在可写目录中以管理员身份双击 PM87MP.vbs。选“是”应用修复，选“否”恢复驱动默认值，选“取消”退出。调低音量，重启后测试后置绿色口。要精确恢复修改前的状态，请双击本次生成的 .reg 备份并重启，仅限同一次驱动安装。

一台实机分步修改后已恢复声音，合并脚本尚未在 XP 实机验证。控制面板仍可能显示前置粉色麦克风，其他接口未验证。如果声音已经正常，无需重复操作。

## Registry changes

The script locates the device through WMI and checks its driver version and alternate pin configuration. Paths are relative to the device driver key.

| Setting | Stock | Applied |
| --- | --- | --- |
| Settings\Pin\0B\CfgDflt (DWORD) | 0x02A19021 | 0x0221901F |
| Settings\SlavedHpMutesSpeakers (BINARY) | 01 | 00 |

Changing mute alone did not restore sound. Playback returned after selecting the headphone configuration encoded by AltCfg (1F 90 21 02). Whether the mute change is required remains untested.
