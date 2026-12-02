#pragma once

#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

namespace JxqyBuildVersion
{
inline constexpr char EngineVersion[] =
#include "../cmake/JxqyEngineVersion.inc"
;
// Display-only release stage. Keep empty for a stable release; changing this
// label does not change update ordering.
inline constexpr char ReleaseStage[] = "Preview";
// Raise independently of EngineVersion when older saves become incompatible.
inline constexpr char MinimumCompatibleSaveEngineVersion[] = "1.1.0";
// Minimum reader required by newly written saves. Raise only when their data
// becomes incompatible with earlier readers, independently of EngineVersion.
inline constexpr char MinimumSaveReaderEngineVersion[] = "1.2.0";

#if defined(__ANDROID__)
inline constexpr char ProgramUpdateTarget[] = "android";
#elif defined(JXQY_OHOS)
// 鸿蒙：上游 application catalog 没有 OHOS 程序包，且设备无法执行
// 下载的 linux/x86_64 更新助手，禁用主程序自更新路径。
inline constexpr char ProgramUpdateTarget[] = "";
#elif defined(_WIN32)
inline constexpr char ProgramUpdateTarget[] = "windows";
#elif defined(__linux__)
inline constexpr char ProgramUpdateTarget[] = "linux";
#elif defined(__APPLE__)
#if TARGET_OS_IPHONE
inline constexpr char ProgramUpdateTarget[] = "ios";
#else
inline constexpr char ProgramUpdateTarget[] = "macos";
#endif
#else
inline constexpr char ProgramUpdateTarget[] = "";
#endif
}
