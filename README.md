# 剑侠情缘 all-in-one for HarmonyOS（JXQY for Harmony）

基于源仓库 [Upwined/JXQY-all-in-one](https://github.com/Upwined/JXQY-all-in-one)（剑侠情缘 / Sword Heroes' Fate）移植的 **HarmonyOS（鸿蒙）原生版本**。

游戏以 C++ / SDL3 原生实现（JxqyEngine v1.2.7），通过 ArkTS 壳工程以 XComponent（SURFACE）加载渲染，一套代码支持全形态 HarmonyOS 设备：

| 设备形态 | 说明 |
| --- | --- |
| 手机（phone） | 横屏触控操作 |
| PC | 键盘 / 鼠标操作 |
| 二合一（2in1） | 触控 + 键鼠混合操作 |

![运行效果 1](docs/images/jxqy1.jpg)

![运行效果 2](docs/images/jxqy2.jpg)

## 工程结构

```
├── AppScope/                # 应用级配置与资源
├── entry/                   # HarmonyOS 壳工程
│   └── src/main/
│       ├── ets/             # ArkTS：EntryAbility + XComponent 页面
│       ├── cpp/             # CMake 工程：SDL3 + libmain.so（游戏主程序）
│       └── resources/       # 应用资源，rawfile 内置游戏资源
├── game/                    # JxqyEngine v1.2.7 引擎与游戏逻辑源码（C++）
│   ├── assets/              # 游戏资源
│   ├── cmake/               # 引擎版本等 CMake 模块
│   ├── ThirdParty/          # miniz 等引擎内第三方库
│   └── updater/             # 更新器模块
├── thirdparty/              # SDL3 / SDL_image / SDL_ttf / SDL_mixer / miniaudio
├── build-profile.json5      # Hvigor 构建配置（不含签名材料）
└── hvigorfile.ts            # Hvigor 构建入口
```

## 如何构建

1. 安装 [DevEco Studio](https://developer.huawei.com/consumer/cn/deveco-studio/)（含 HarmonyOS SDK，`compatibleSdkVersion` 要求见 `build-profile.json5`）。
2. 使用 DevEco Studio 打开本仓库根目录，等待 Sync 完成。
3. 配置应用签名（File → Project Structure → Signing Configs）。**本仓库不包含签名材料**，请在本地自行配置。
4. 连接 HarmonyOS 设备（手机 / PC / 2in1），点击 Run；或 Build → Build Hap(s) 生成 HAP。

原生层（`entry/src/main/cpp`）通过 CMake 交叉编译：SDL3 及其卫星库以源码方式随工程构建，游戏引擎编译为 `libmain.so`，由 SDL 在运行时加载。

## 与源仓库的关系

- 本仓库是 [Upwined/JXQY-all-in-one](https://github.com/Upwined/JXQY-all-in-one) 的 **HarmonyOS 移植版本**，引擎版本与源仓库同步（当前 v1.2.7）。
- 在源仓库基础上适配了 HarmonyOS 平台层：应用壳（UIAbility / XComponent）、原生渲染（SDL3）、资源目录与生命周期，并按鸿蒙设备形态适配了触控与键鼠输入。
- 源仓库的多平台版本（Windows / Linux / macOS / iOS / Android）请移步上游仓库。

## 更新说明

- v1.2.7：同步源仓库 1.2.7 主程序与编辑器源码，完成 HarmonyOS 全设备（手机 / PC / 2in1）适配。

## 许可证

[GPL-3.0](LICENSE)（与源仓库保持一致）。

本项目仅供学习交流使用，游戏相关素材版权归其原权利人所有。

## 致谢

- [Upwined/JXQY-all-in-one](https://github.com/Upwined/JXQY-all-in-one) 及其所有贡献者
- [SDL3](https://github.com/libsdl-org/SDL)、SDL_image、SDL_ttf、SDL_mixer、miniaudio、miniz、FreeType、HarfBuzz 等第三方库
