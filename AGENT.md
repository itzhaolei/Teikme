# Teikme Agent Notes

## Project Goal

Teikme is a localized native iOS app for a motorcycle customization community. The implementation target is UIKit only. Do not build web or H5 screens, do not add backend integrations, and prefer local mock data, local persistence, and bundled assets.

## Important Paths

- Workspace: `/Users/teamb01/Desktop/Teikme`
- iOS project: `/Users/teamb01/Desktop/Teikme/Teikme.xcodeproj`
- Main UIKit implementation: `/Users/teamb01/Desktop/Teikme/Teikme/App/Main.swift`
- App resources: `/Users/teamb01/Desktop/Teikme/Teikme/Resources`
- Local design PNGs: `/Users/teamb01/Desktop/Teikme_UI`
- Online design file: `https://js.design/f/mhcxL0?mode=design&p=g3kKn4y0uq`
- Exported icons/materials folder from earlier workflow: `/Users/teamb01/Desktop/Teikme_UI/icons`

## Product And UI Rules

- Match the provided 375x812 1x design PNGs as closely as possible.
- Every design PNG should map to a native UIKit page, modal, or full-screen overlay.
- Do not add navigation titles or controls that are not visible in the design.
- Text must remain native text, not flattened into exported images.
- Use bundled fonts where possible: `Inter-Wght.ttf`, `SourceHanSansCN-Normal.otf`, and `pangMenZhengDaoBiaoTiTi.woff`.
- Do not use images with `AI生成`, `即梦AI`, or any AI watermark.
- Do not mirror or flip people/motorcycle images. Preserve original face and body direction.
- Custom TabBar appears only on first-level root pages. Hide it on pushed secondary pages and restore it when returning to root.
- Back buttons must work on all pushed secondary pages.
- `发布.png` is a full-screen overlay, not a half-sheet.
- `发布动态.png` is a full-screen page and should match its internal controls closely.

## Current Architecture

- The app is pure UIKit and mostly implemented in `Main.swift`.
- `AppDelegate` creates the window and starts with `SplashViewController`.
- `SplashViewController` shows the launch/splash UI, then routes to onboarding or the main tab UI.
- `BaseViewController` owns the shared gradient background, transparent nav style, custom back button behavior, logo helpers, and common typography helpers.
- `MainTabBarController` owns the custom tab bar and root navigation stacks.
- Local app state is stored through `AppState` using `UserDefaults`.

## Asset Notes

- Clean images currently bundled:
  - `onboarding_hero_clean.png`
  - `motor_garage_scene_clean.png`
  - `rider_scene_clean.png`
- `rider_portrait.png` is a diamond-like asset, not a portrait.
- `bike_detail.png` is a blue texture/pattern, not a bike detail photo.
- Use the online design file only when a missing background or icon needs to be exported. Select the specific layer and export the slice; do not export text as images.

## Required Design Coverage

- Startup and auth: `启动页.png`, `引导页1.png`, `登录.png`, `eula.png`
- Main/publish: `首页.png`, `发布.png`, `发布动态.png`
- Feed/social: `动态详情.png`, `评论区.png`, `举报拉黑.png`, `他人主页.png`, `关注.png`, `粉丝.png`, `编辑资料.png`
- AI flow: `Carfit AI.png`, `Carfit AI（1）.png`, `Carfit AI（2）.png`, `Carfit AI（3）.png`, `Carfit AI（4）.png`, `AI结果-图片.png`, `余额不足.png`
- Wallet/messages/calls: `钱包.png`, `消息.png`, `私聊.png`, `视频通话.png`
- Voice/group: `语聊房.png`, `语聊房-语音.png`, `语聊房-语音录音中.png`, `车友群更多页.png`, `创建群聊.png`
- Profile/settings: `我的.png`, `设置.png`, `黑名单.png`, `退出登录确认.png`, `删除账号确认删除.png`

## Build And QA

Use this build command from the workspace:

```sh
xcodebuild -project Teikme.xcodeproj -scheme Teikme -configuration Debug -sdk iphonesimulator -derivedDataPath /Users/teamb01/Desktop/Teikme/DerivedData build
```

If simulator validation is needed, install and launch the built app, then save screenshots into `/Users/teamb01/Desktop/Teikme/QA_Screenshots`.

## Git Workflow

- Keep this project under git.
- After each completed user request, run build or the most relevant verification, then commit the completed change.
- Do not commit build caches such as `DerivedData`.
- Do not revert user changes unless the user explicitly requests it.

## Sub-Agent Roles

- `Cicero` is the UI QA/difference-recording agent.
- Cicero must only record differences between the design PNGs or online design file and the current UIKit implementation.
- Cicero should report missing elements, layout drift, incorrect interactions, wrong image direction, watermarks, tab bar visibility problems, and invented titles/controls.
- Cicero must not modify code, resources, project settings, git state, or generated screenshots.
- The main window agent owns fixes, or may spawn a separate repair agent for bounded implementation work.
