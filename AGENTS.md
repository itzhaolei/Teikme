# AGENTS - 操作约定与团队流程

## 模拟器退出登录（标准流程）
当用户要求“退出登录”/“清空登录状态”时，统一按如下方式处理（针对本地模拟器环境）：

1. 获取当前 booted 模拟器 UDID（例如：
   `xcrun simctl list devices | sed -n '/-- iOS/,$p'`）。
2. 以 App 的 bundle id（当前为 `com.teikme.local`）卸载 App：
   `xcrun simctl uninstall <BOOTED_DEVICE_UDID> com.teikme.local`
3. 不再依赖 `isLoggedIn` 逐项清理，直接以卸载为准，保证所有本地状态彻底清空。
4. 重新在 Xcode Run 或 `xcrun simctl install` 安装后再验证：
   进入登录/引导页即为未登录态。

当前记录的 booted 目标示例（近期操作）：`B4A9B7B4-AAA3-4101-B759-1E16E696797A`

## 说明
该流程比手工清 defaults 更完整，可避免残留缓存导致“看似已登出但再次打开仍异常”。
