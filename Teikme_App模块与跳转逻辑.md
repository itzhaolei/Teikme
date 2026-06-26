# Teikme App 模块划分与页面跳转逻辑

## Tab Bar 结构

自定义浮动胶囊 TabBar（非原生 UITabBar），包含 3 个交互点：

| 按钮 | 功能 | 根 VC |
|------|------|-------|
| `homeButton` | 首页 | `HomeViewController` |
| `plusButton`（中间） | 发布 | 以 modal 弹出 `CreateSheetViewController` |
| `profileButton` | 个人 | `ProfileViewController` |

原生 tabBar 已隐藏；胶囊在 VC 被 push 后自动隐藏。

---

## Auth（登录/引导）

```
OnboardingViewController
    └─ "Get Started" → (push) → LoginViewController
                                    ├─ LOGIN / 游客登录 → resetRoot → MainTabBarController
                                    └─ 用户协议勾选 → (modal) → EULAConsentViewController
```

---

## Home（首页）

```
HomeViewController
    ├─ 导航栏右侧图标 → (push) → InboxViewController（私信列表）
    ├─ AI 区域 "GO" 按钮 → (push) → AIIntroViewController
    ├─ 聊天室卡片 / "RideChat Rooms" → (push) → VoiceRoomViewController
    └─ Feed 卡片点击 → (push) → EntryDetailViewController
```

---

## AI CarFit（AI 改车）

```
AIIntroViewController（介绍页）
    └─ "300" 按钮 → (push) → AIFormViewController
                                ├─ 余额不足 → (push) → InsufficientBalanceViewController
                                └─ "OK" → (push) → AIResultViewController
                                                    └─ "Done" → popToRoot 回到 Home
```

---

## Inbox / Dialog（私信）

```
InboxViewController（私信列表）
    └─ 点击某条 → (push) → DialogViewController（聊天页）
                                ├─ 视频通话图标 → (push) → VideoCallViewController
                                └─ "更多" 按钮 → (modal) → ReportBlockViewController
```

---

## VoiceRoom（聊天室）

```
VoiceRoomViewController（房间列表）
    ├─ 点击房间 → (push) → VoiceRoomDetailViewController（房间内聊天）
    └─ "更多" 按钮 → (modal) → ReportBlockViewController

VoiceRoomDetailViewController
    └─ "更多" 按钮 → (modal) → ReportBlockViewController
```

---

## Calls（通话）

```
VideoCallViewController
    ├─ 挂断 → pop 返回
    └─ "更多" 按钮 → (modal) → ReportBlockViewController
```

---

## Feed（动态/详情/举报）

```
EntryDetailViewController（动态详情）
    ├─ 作者头像 → (push) → OtherProfileViewController
    ├─ 评论图标 → (modal) → RemarksPanelViewController
    └─ "更多" 按钮 → (modal) → ReportBlockViewController

ReportBlockViewController（举报/拉黑面板）
    ├─ "Block" → 拉黑并 dismiss
    └─ "Report" → dismiss 后 → (push) → ReportViewController

ReportViewController（举报表单）
    └─ "Submit" → pop 返回
```

---

## Profile（个人主页）

```
ProfileViewController
    ├─ 设置图标 → (push) → SettingsViewController
    ├─ 钱包卡片 → (push) → WalletViewController
    ├─ 关注数 → (push) → ConnectionsViewController
    ├─ 粉丝数 → (push) → AudienceViewController
    ├─ 身份区域 → (push) → EditProfileViewController
    └─ 创作卡片 → (push) → EntryDetailViewController

EditProfileViewController
    ├─ 头像/背景点击 → (modal) → 系统图片选择器
    └─ "确认" → 保存并 pop

OtherProfileViewController（他人主页）
    ├─ 关注/聊天图标 → (push) → DialogViewController
    └─ 创作卡片 → (push) → EntryDetailViewController
```

---

## Publish（发布 - 中间 + 号）

```
CreateSheetViewController（modal 弹出）
    ├─ "Post" → dismiss 后 → (push) → CreateEntryViewController
    └─ "Create"（创建群聊）
        ├─ 余额 ≥ 100 → dismiss 后 → (push) → CreateGroupDialogViewController
        └─ 余额 < 100 → (push) → InsufficientBalanceViewController

CreateEntryViewController
    └─ "POST" → 本地保存，弹窗提示，pop 返回

CreateGroupDialogViewController
    └─ "Create" → pop 返回
```

---

## Settings（设置）

```
SettingsViewController
    ├─ "Blocklist" → (push) → RestrictedRosterViewController
    ├─ "User Agreement" → (push) → AgreementViewController(kind: "User Agreement")
    ├─ "Privacy Agreement" → (push) → AgreementViewController(kind: "Privacy Agreement")
    └─ "Log Out" / "Delete Account" → (modal) → ConfirmSheetViewController
                                                    └─ 确认 → resetRoot → OnboardingViewController
```

---

## Wallet（钱包）

```
WalletViewController
    └─ 套餐按钮 → 本地增加余额（无页面跳转）
```

---

## InsufficientBalance（余额不足）

```
InsufficientBalanceViewController
    └─ "Recharge" → dismiss 后 → (push) → WalletViewController
```

---

## 跨模块跳转关系

```
Home ─────→ VoiceRoom, AI CarFit, Inbox, EntryDetail
Profile ───→ Settings, Wallet, Connections, Audience, EditProfile, EntryDetail
EntryDetail → OtherProfile, RemarksPanel, ReportBlock
Inbox ─────→ Dialog
Dialog ────→ VideoCall, ReportBlock
Publish ───→ CreateEntry, CreateGroupDialog
AI CarFit ─→ InsufficientBalance → Wallet
Publish ───→ InsufficientBalance → Wallet
```
