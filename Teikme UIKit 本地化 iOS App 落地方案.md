# Teikme UIKit 本地化 iOS App 落地方案

## 1. 项目定位

Teikme 是一个面向机车/载具改造的原生 iOS App，核心包含改装社区、AI CarFit 改装效果模拟、私聊、语聊房、个人主页和钱包钻石系统。

第一版目标不是接入线上服务，而是做一个尽量完整、可交互、可上架方向的本地化 App 原型。

核心约束：

- 使用 UIKit，不使用网页/H5 落地。
- 使用程序化 UI，不依赖 Storyboard。
- 不接后端接口。
- 不接 AI 平台、IM 平台、RTC 平台、支付平台或统计平台。
- 能本地化处理的能力全部本地化处理。
- 文案优先沿用现有效果图中的英文。
- UI 使用 UIKit 控件和本地素材精细还原，不直接整张截图铺底。

## 2. 本地化能力边界

所有功能第一版都以本地模拟为主。

本地模拟范围：

- 登录态本地保存。
- 首页动态流使用本地种子数据。
- 发布动态保存到本地。
- 点赞、关注、评论本地生效。
- 举报、拉黑、黑名单本地生效。
- 私聊消息使用本地假数据，并支持本地发送。
- 语聊房、录音中、在线人数、视频通话页面全部本地模拟。
- AI CarFit 生成流程本地模拟，不调用真实 AI。
- 钱包余额、钻石消耗、充值档位全部本地模拟。

本地持久化建议：

- `UserDefaults`：保存登录态、是否完成引导、当前用户 ID、轻量偏好。
- 本地 JSON 文件：保存动态、评论、聊天记录、钱包余额、举报记录、黑名单等可变数据。
- Bundle Seed JSON：保存首启默认数据，首次启动时复制到沙盒。

## 3. 技术架构

推荐使用 MVVM-C：

- `ViewController`：负责 UIKit 页面、布局和用户交互。
- `ViewModel`：负责页面展示状态和调用服务。
- `Coordinator`：负责导航、跳转、弹层和页面流转。
- `Service`：提供业务能力协议。
- `LocalStore`：负责本地数据读写。

推荐目录结构：

```txt
Teikme/
  App/
    AppDelegate.swift
    SceneDelegate.swift
    AppCoordinator.swift
    MainTabBarController.swift

  Core/
    DesignSystem/
      TKColors.swift
      TKFonts.swift
      TKSpacing.swift
      TKTheme.swift
    UI/
      TKBaseViewController.swift
      TKBaseNavigationController.swift
      TKGradientBackgroundView.swift
      TKPrimaryButton.swift
      TKIconButton.swift
      TKAvatarView.swift
      TKCardView.swift
      TKBottomSheetController.swift
    Data/
      LocalDataStore.swift
      SeedDataLoader.swift
      JSONFileStore.swift
    Services/
      AuthService.swift
      FeedService.swift
      AIService.swift
      WalletService.swift
      ChatService.swift
      VoiceRoomService.swift
      ModerationService.swift

  Features/
    Auth/
    Onboarding/
    Home/
    Feed/
    AICarFit/
    Chat/
    VoiceRoom/
    Profile/
    Wallet/
    Settings/

  Resources/
    SeedData/
    Assets.xcassets/
```

## 4. 导航结构

主结构使用自定义 `UITabBarController` 或自定义根容器。

主入口：

- Home：首页
- Message：消息
- Profile：我的

中间悬浮按钮：

- 中间 `+` 按钮打开发布/Create 弹层。
- 弹层中提供普通发布和 AI Create 两个入口。

导航规则：

- 每个 Tab 内使用独立 `UINavigationController`。
- 页面跳转由 Coordinator 管理。
- 评论区、发布选择、举报拉黑、余额不足、退出登录、删除账号等使用自定义弹层或半屏弹层。

## 5. 功能模块

### 启动、引导和登录

页面：

- 启动页
- 引导页
- 登录页
- 用户协议/EULA

行为：

- 首次启动展示引导。
- 登录前必须勾选协议。
- 登录成功后进入主 Tab。
- 退出登录回到登录页。
- 删除账号清除本地当前用户数据。

### 首页

页面：

- 首页动态流
- AI CarFit 入口
- RideChat Rooms 入口
- 分类 Tab

行为：

- 展示本地动态数据。
- 支持 Trends、Appearance、Interior 等分类切换。
- 点击动态进入详情。
- 点击 AI 入口进入 AI CarFit。
- 点击语聊房入口进入语聊房列表或房间详情。

### 动态和发布

页面：

- 发布弹层
- 发布动态
- 动态详情
- 评论区
- 举报拉黑

行为：

- 用户可以本地发布动态。
- 发布后动态进入本地信息流。
- 点赞、关注、评论本地更新。
- 举报保存本地记录。
- 拉黑后用户进入黑名单，并隐藏或限制互动。

### AI CarFit

页面：

- AI 介绍页
- AI 表单页
- AI 结果页
- 余额不足页

行为：

- 用户填写车型、车身套件、改装描述。
- 点击提交后进入本地模拟生成状态。
- 余额足够时扣除本地钻石并展示预置结果图。
- 余额不足时展示余额不足提示。
- 下载按钮第一版可做成本地保存或占位提示。

### 钱包

页面：

- 钱包首页
- 充值档位
- 余额不足提示

行为：

- 按 UI 展示余额和充值档位。
- 点击充值档位只执行本地模拟充值。
- 不弹出系统内购。
- 不接支付平台。
- 后续真实内购通过 `PurchaseProvider` 协议替换。

### 消息和私聊

页面：

- 消息列表
- 私聊
- 视频通话占位页

行为：

- 展示本地假消息。
- 支持发送本地文本消息。
- 未读数本地更新。
- 视频、语音按钮只做本地 UI 状态或占位跳转。

### 语聊房

页面：

- 语聊房列表
- 语聊房详情
- 语音消息状态
- 录音中状态
- 创建群聊

行为：

- 展示本地房间和成员。
- 点击 Join 进入房间。
- 麦克风按钮切换本地录音状态。
- 评论输入本地追加。
- 不接真实 RTC。

### 我的和设置

页面：

- 我的主页
- 他人主页
- 关注
- 粉丝
- 编辑资料
- 设置
- 黑名单
- 退出登录确认
- 删除账号确认

行为：

- 编辑资料本地保存。
- 关注/粉丝展示本地关系。
- 黑名单支持解除拉黑。
- 用户协议和隐私协议使用本地静态页面。

## 6. 数据模型

最低需要的本地模型：

```txt
UserProfile
Post
Comment
ChatThread
ChatMessage
VoiceRoom
WalletBalance
WalletPackage
AIGenerationRequest
AIGenerationResult
BlockedUser
ReportRecord
```

服务协议：

```txt
AuthService
FeedService
AIService
WalletService
ChatService
VoiceRoomService
ModerationService
```

原则：

- Feature 层只依赖协议。
- 不直接在页面里读写 `UserDefaults` 或文件。
- 后续如果要接真实服务，只替换 Service 实现，不大改页面。

## 7. 图标和素材方案

现有参考：

- 页面效果图目录：`/Users/teamb01/Desktop/Teikme_UI`
- 图标目录：`/Users/teamb01/Desktop/Teikme_UI/icons`
- App Icon 源图：`/Users/teamb01/Desktop/Teikme_UI/Icon.png`

图标规则：

- `Icon.png` 用作 App Icon 源图。
- 页面内图标优先使用 `icons/` 中的素材。
- SF Symbols 只作为临时兜底。
- 优先使用 js.design 导出的 2x/3x 图标。
- 不优先从整张页面截图硬抠图标。

推荐目录：

```txt
icons/
  app/
  common/
  home/
  publish/
  feed/
  ai_carfit/
  chat/
  voice_room/
  profile/
  wallet/
  settings/
```

命名规则：

```txt
页面_用途_状态@倍率.png
```

示例：

```txt
home_tab_selected@3x.png
home_tab_normal@3x.png
common_back@3x.png
common_more@3x.png
feed_like_normal@3x.png
feed_like_selected@3x.png
chat_send@3x.png
chat_mic@3x.png
wallet_diamond@3x.png
ai_create@3x.png
```

必须准备的图标：

- 品牌 Logo、纸飞机/旗帜标识。
- 底部导航：首页、消息、我的。
- 发布加号、Create。
- 返回、更多、关闭、设置。
- 点赞、评论、关注、举报、拉黑。
- 发送、麦克风、视频。
- 钻石、钱包、AI 下载/结果相关图标。
- 语音波形、录音状态。

## 8. 验收标准

工程验收：

- Xcode 可以打开项目。
- iPhone 模拟器可以运行。
- App 不依赖网络即可完成核心流程。
- 第一版不接任何第三方 SDK。

功能验收：

- 首次启动显示引导/登录。
- 登录后进入首页。
- App 重启后登录态保留。
- 首页、消息、我的三个主入口可用。
- 中间发布按钮可打开弹层。
- 发布动态后本地信息流更新。
- 动态详情支持点赞、关注、评论、举报、拉黑。
- AI CarFit 可本地模拟生成并扣除本地钻石。
- 余额不足时展示余额不足页。
- 钱包充值档位可本地模拟增加钻石。
- 私聊可本地发送消息。
- 语聊房录音状态可切换。
- 编辑资料和黑名单可本地保存。
- 退出登录和删除账号流程可用。

审核取向检查：

- 不出现真实支付。
- 不调用后端接口。
- 不接 AI、IM、RTC、统计或支付平台。
- 举报和拉黑功能存在，并且本地生效。
- 用户协议和隐私协议入口存在。

## 9. 默认假设

- 最低系统版本默认 iOS 16。
- 第一版只做本地模拟，不做真实联网。
- 后续如果需要真实内购，再补 StoreKit。
- 后续如果需要真实聊天/语聊，再补对应服务或 SDK。
- 英文文案暂时保持和效果图一致。
- 页面参考图已经足够用于布局，后续主要补充图标和可复用素材。
