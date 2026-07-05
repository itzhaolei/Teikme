# AGENTS - Teikme 项目协作约定

本文档用于约束本仓库内 Codex / Agent 的日常修改方式。进入本项目后，优先遵守这里的规则。

## 项目定位

Teikme 是一个 UIKit iOS 原型项目，当前主要工作是按即时设计稿持续还原界面和交互。实现时以现有 Swift 代码、现有 Assets 素材、现有字体体系为准。

- 技术栈：UIKit、Swift、Xcode project。
- 主要入口：`Teikme/App/Main.swift`。
- 公共 UI：`Teikme/App/Core/UI/`。
- 数据库层：`Teikme/App/Core/Persistence/`。
- 页面模块：`Teikme/App/Features/`。
- 素材资源：`Teikme/Resources/Assets.xcassets/`。

## 数据库约定

项目使用 GRDB + SQLite 作为本地数据库方案。

- 入口：`AppDatabase.shared`
- 初始化位置：`Teikme/App/Main.swift`
- Migration 文件：`Teikme/App/Core/Persistence/AppDatabase.swift`
- 当前数据库文件：Application Support 下的 `Teikme/teikme.sqlite`

当前核心表：

- `rider_account`
- `rider_connection`
- `rider_account_stats`
- `local_session`

`rider_account.id` 是数字主键，必须从 `10000` 开始；已有低于 `10000` 的本地账号通过 migration 整体平移到 `10000+`。业务关联不要使用数字 id，继续使用稳定的 `account_token`。

数据库会通过 migration 预置 20 个 `login_kind = 'seeded'` 的仿真账号：

- 这些账号会写入 `rider_account`、`rider_account_stats`、`rider_connection`。
- 这些账号的 `wallet_balance` 必须保持为 `0`。
- 这些账号的头像使用 `Teikme/Resources/hs` 中的资源，背景使用 `Teikme/Resources/bg` 中的资源。
- 删除当前登录账号时，不要删除这批 seed 账号。

`rider_account` 已包含游客 / 邮箱稳定身份需要的字段：

- `device_token`
- `visitor_token`
- `merged_account_token`
- `bind_email_at`

当前账号余额存储在 `rider_account.wallet_balance`。读取和修改余额必须通过 `AppState` / `AppDatabase` 的封装，不要再写回 `UserDefaults`。

余额门槛交互统一规则：

- AI CarFit 入口页底部按钮需要先校验余额是否不少于 `300`，足够才进入下一步。
- 发布弹窗里的 Create 入口需要先校验余额是否不少于 `100`，足够才进入创建群聊页。
- 余额不足时统一调用 `showInsufficientBalancePrompt(requiredAmount:)` 展示全局余额不足页。
- 如果当前页面本身是发布弹窗，余额不足时先关闭发布弹窗，再展示余额不足页。

新增表结构时必须通过 GRDB migration 递增，不要直接在运行时代码里临时建表。

## 素材与设计还原

1. 不允许自行生成图片或图标。
2. 所有图片、图标都必须使用项目现有素材或用户明确提供的新素材。
3. 如果 Assets 中仍有中文资源名，后续使用前应优先改成英文语义名，并同步更新所有引用。
4. 改资源名时要同时检查：
   - `Assets.xcassets`
   - Swift 中的 `UIImage(named:)`
   - Xcode project 引用
5. UI 文案、尺寸、间距、图层顺序应以用户提供的设计图和即时设计为准。

## 自定义命名禁用词

所有项目在进行自定义命名时，不能使用以下英文单词或其明显变体：

- 支付相关：`Diamond`, `Gold`, `Coins`, `Pay`, `Payment`
- 用户 / 身份词：`User`, `currentUser`, `userId`, `userProfile`, `userList`
- 社交关系词：`follow`, `unfollow`, `isFollowing`, `friend`, `blockList`
- 内容 / 帖子 / 评论（UGC）：`comment`, `post`, `like`, `online`
- 匹配 / 推荐：`match`, `recommend`, `hot`
- 聊天 / 消息词：`message`, `chat`, `sendMessage` 等

命名时优先使用更中性的业务语义、页面语义或视觉语义，例如 `Entry`、`Remark`、`Dialog`、`Inbox`、`Member`、`Connect`、`Acclaim` 等。

### 命名禁用词的例外

禁用词规则只约束自定义命名，不约束以下内容：

1. UI 可见硬编码文案，例如按钮标题、页面标题、提示文案。
2. 系统 API / Apple 框架命名，例如 `UserDefaults`、`isUserInteractionEnabled`。
3. Xcode 自动生成或固定配置字段。
4. 第三方库、系统类、系统回调的固定命名。

也就是说：不要为了命名规则去改用户能看到的文案，除非用户明确要求。

## 导航条约定

1. 主流程的系统 `UINavigationBar` 应保持隐藏。
2. 用户说“导航条”时，默认指项目自定义通用导航条，不是系统导航条。
3. 通用导航条通过 `BaseViewController.addTopNavigationBar(...)` 创建。
4. 使用通用导航条的页面，导航条必须置顶，放在当前控制器最上方。
5. 通用导航条默认背景透明。
6. 通用导航条默认没有标题，不要擅自增加标题。
7. 返回按钮统一使用 asset：`goback`。
8. 除非用户明确说“系统导航条”，不要恢复或展示系统导航条。

## 字体约定

1. 项目默认标题字体优先使用 `Theme.titleFont(...)`，即庞门正道标题体。
2. Adventor 字体相关文本使用 `Theme.adventorFont(...)`。
3. 普通正文使用项目现有 `Theme.bodyFont(...)`。
4. 新增 UI 元素时，先检查同页面现有字体体系，保持一致。

## 登录与本地身份规则

当前登录流程是本地原型逻辑：

1. 邮箱登录调用 `AppState.activateEmailSession(address:secret:)`。
2. 游客模式登录调用 `AppState.activateVisitorSession()`。
3. 登录时通过 `email_hash`、`device_token`、`visitor_token` 创建或复用本地稳定身份。
4. 退出登录只调用 `AppState.endSession()`，只结束登录态，不清除本地身份。
5. 删除账号调用 `AppState.clearAccountData()`，会清除本地身份、数据库账号记录和本地绑定 token。
6. 删除账号后再次登录，应生成新的本地身份。
7. 除了删除账号，后续再登录都应保持同一个本地身份。

## 加载器约定

项目已有全局通用加载器：

- 视图：`CenterLoadingView`
- 默认延时封装：`UIViewController.runAfterCenterLoading(duration:completion:)`

当用户要求“加载器转一会再继续”时，优先使用：

```swift
runAfterCenterLoading {
    // 后续逻辑
}
```

默认时长是 `0.5` 秒。除非用户指定，不要每个页面重新写一套加载器逻辑。

## Toast 与提示

1. 普通轻提示使用 `presentInfo(title:copy:)`。
2. 当前 toast 不展示标题，只展示内容。
3. 不要随意改成系统 `UIAlertController`，除非用户明确要求。

## 代码修改流程

1. 修改前先用 `rg` / `sed` 定位相关文件和现有实现。
2. 修改本地文件时优先使用 `apply_patch`。
3. 不要使用生成图片的能力。
4. 不要擅自删除用户已有改动。
5. 发现工作区有无关改动时，不要覆盖，先确认或绕开。

## 验证流程

每次代码改完后，至少执行一次构建验证：

```bash
xcodebuild -quiet -project Teikme.xcodeproj -scheme Teikme -configuration Debug -destination 'generic/platform=iOS' -derivedDataPath DerivedData CODE_SIGNING_ALLOWED=NO build
```

目前已知可能出现的无关提示：

- `IDERunDestination: Supported platforms for the buildables in the current scheme is empty.`

只要构建退出码为 0，即视为通过。

## Git 提交流程

1. 用户要求“提交代码”或完成代码修改后，默认提交到本地仓库。
2. 不要默认推送远程。
3. 只有用户明确要求“提交到远程”或“push”时，才推送远程。
4. 提交前执行：
   - `git diff --check`
   - `git status --short`
5. 提交后确认工作区干净。
6. 合并代码时，如果出现冲突，必须先说明冲突位置、影响范围、需要调整的内容；修复冲突或继续合并前，必须征求用户确认，不能擅自改代码。

## 远程仓库

当前远程仓库：

```text
origin: git@github.com:itzhaolei/Teikme.git
muyifeiyang: git@github.com:muyifeiyangcc/Teikme.git
```

### 分支定位

- `dev`：真正的开发分支，日常代码开发都在这个分支上进行。
- `personal`：个人代码备份分支，只能从 `dev` 同步，不允许直接在该分支调整代码。
- `company`：公司的代码备份分支，只能从 `personal` 同步，不允许直接在该分支调整代码。
- `packaging_circle_ci`：CI 打包流分支，会加入打包相关配置；代码来源必须从 `company` 同步。
- `packaging_circle_ci` 已经配置完毕，后续不要主动新增或调整打包配置；如果还需要配置，必须等待用户明确说明。

### 分支与远程对应关系

```text
dev                 -> origin/dev
personal            -> origin/main
company             -> muyifeiyang/main
packaging_circle_ci -> origin/packaging_circle_ci
```

### 分支同步规则

1. `dev` 是唯一的日常开发源头。
2. `personal` 不允许直接改代码，只能从 `dev` 同步。
3. `company` 不允许直接改代码，只能从 `personal` 同步。
4. 普通代码的同步链路固定为：`dev` → `personal` → `company`。
5. `dev` 同步到 `personal` 时，以下内容必须排除，禁止进入 `personal`：
   - 所有 `*.md` 文件
   - 整个 `.codegraph/` 目录
   - 整个 `.claude/` 目录
   - `dev` 分支中为了提交上述内容而设置的专属 `.gitignore` 规则
6. `dev` 与 `personal` 存在上述有意差异，因此禁止使用会把这些文件直接带入 `personal` 的整分支合并方式；同步时只同步允许进入 `personal` 的代码与资源，并保留 `personal` 自己的忽略配置。
7. 每次 `dev` 分支向远程提交代码后，必须按上述排除规则依次同步到 `personal` 和 `company`，三个分支的普通代码应保持同步。
8. 用户说“推送到远程”时，意思是按同步链路和排除规则更新并推送：
   - `origin/dev`
   - `origin/main`
   - `muyifeiyang/main`
9. 用户说“推送到远程”时，一定不能推送到 `origin/packaging_circle_ci`。
10. 用户说“打包”时，意思是把 `company` 分支上的代码同步到 `packaging_circle_ci` 分支，然后将 `packaging_circle_ci` 推送到 `origin/packaging_circle_ci`。

如需 SSH 推送，可使用：

```bash
GIT_SSH_COMMAND='ssh -o StrictHostKeyChecking=accept-new' git push origin dev:dev
GIT_SSH_COMMAND='ssh -o StrictHostKeyChecking=accept-new' git push origin personal:main
GIT_SSH_COMMAND='ssh -o StrictHostKeyChecking=accept-new' git push muyifeiyang company:main
GIT_SSH_COMMAND='ssh -o StrictHostKeyChecking=accept-new' git push origin packaging_circle_ci:packaging_circle_ci
```

仅在用户明确要求远程提交时使用。用户要求普通远程推送时，默认按 `dev` → `personal` → `company` 的顺序和排除规则同步，并推送 `origin/dev`、`origin/main` 和 `muyifeiyang/main`；禁止把 `*.md`、`.codegraph/`、`.claude/` 从 `dev` 带入 `personal`，也不要推送 `origin/packaging_circle_ci`。

## 模拟器退出登录（标准流程）

当用户要求“退出登录”/“清空登录状态”时，统一按如下方式处理本地模拟器环境：

1. 获取当前 booted 模拟器 UDID，例如：
   `xcrun simctl list devices | sed -n '/-- iOS/,$p'`
2. 以 App 的 bundle id 卸载 App：
   `xcrun simctl uninstall <BOOTED_DEVICE_UDID> com.teikme.local`
3. 不再依赖逐项清理 defaults，直接以卸载为准，保证所有本地状态彻底清空。
4. 重新在 Xcode Run 或 `xcrun simctl install` 安装后再验证：
   进入登录 / 引导页即为未登录态。

当前记录的 booted 目标示例：`B4A9B7B4-AAA3-4101-B759-1E16E696797A`

## CodeGraph

项目已经初始化 CodeGraph：

- `.codegraph/.gitignore` 已提交。
- 本机索引数据库、日志、socket 等不应提交。
