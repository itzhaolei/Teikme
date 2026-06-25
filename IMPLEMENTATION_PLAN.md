# Teikme UIKit iOS App Implementation Plan

## 1. Project Direction

Teikme is a native iOS app for motorcycle/car modification, AI-style customization previews, social feeds, private chat, voice rooms, and a wallet-style credit system.

The app should be implemented as a native iOS app with UIKit. It should not be implemented as a web app or embedded H5 experience.

Primary constraints:

- Use UIKit with programmatic UI.
- Do not connect to a backend.
- Do not connect to third-party platforms or SDKs in the first version.
- Prefer local/mock behavior wherever possible.
- Preserve the English UI copy from the provided designs.
- Recreate the UI using native UIKit views and local assets, not full-page screenshot backgrounds.
- Treat the first version as an App Store-oriented local prototype: polished and functional locally, but without real network/platform integrations.

## 2. Local-First Product Rules

All product capabilities should work locally in the first version.

Local/mock behaviors:

- Authentication uses local state only.
- Feed posts, comments, likes, follows, reports, blocks, and blacklist data are stored locally.
- AI CarFit generation is simulated locally.
- Wallet balance and recharge packages are simulated locally.
- Chat messages are local fake data plus local user-created messages.
- Voice rooms, recording states, active users, and video call screens are simulated locally.
- No real payment, StoreKit, backend API, AI service, IM service, RTC service, analytics, or platform SDK should be integrated in the first version.

Persistence:

- Use `UserDefaults` for small app state such as onboarding completion, login state, selected preferences, and current user ID.
- Use local JSON files in the app sandbox for mutable local data such as posts, comments, wallet balance, chat messages, reports, and blacklist.
- Seed initial data from bundled JSON files on first launch.

Wallet policy:

- Match the provided wallet UI visually, including package cards if required by the design.
- Tapping a package should simulate recharge locally.
- Do not trigger Apple In-App Purchase in the first version.
- Keep the code structured so StoreKit can be added later behind a purchase provider abstraction.

## 3. Recommended Architecture

Use MVVM-C:

- ViewController owns UIKit views and user interactions.
- ViewModel owns display state and calls service protocols.
- Coordinator owns navigation and presentation.
- Services provide feature behavior.
- Local stores provide persistence.

Suggested structure:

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

## 4. Navigation Plan

Use a custom `UITabBarController` or a custom root tab container.

Primary tabs:

- Home
- Message
- Profile

Middle floating action:

- A centered `+` button opens the publish/create sheet.
- The sheet offers normal post creation and AI Create entry.

Navigation behavior:

- Use `UINavigationController` per tab.
- Use coordinators to push detail pages and present bottom sheets.
- Use custom modal/bottom-sheet controllers for publish selection, comment area, report/block, logout confirmation, delete account confirmation, and insufficient balance.

Core routes:

- Launch or onboarding to login.
- Login to main tabs.
- Home to AI CarFit introduction.
- Home to voice room list.
- Home feed item to post detail.
- Publish sheet to post creation or AI Create.
- Post detail to comments, report/block, user profile.
- Message list to private chat.
- Private chat to video call placeholder.
- Profile to wallet, settings, followers, following, edit profile.
- Settings to blacklist, agreements, logout, delete account.

## 5. Feature Scope

### Auth and Onboarding

Pages:

- Splash
- Onboarding
- Login
- EULA/user agreement

Behavior:

- First launch shows onboarding.
- Login stores local login state.
- Agreement checkbox is required before login.
- Logout clears login state but preserves seed/local content unless delete account is used.
- Delete account clears current local user data and returns to login.

### Home

Pages:

- Home feed
- RideChat room entry area
- AI CarFit hero entry

Behavior:

- Render local feed data.
- Support category tabs such as Trends, Appearance, and Interior.
- Tapping feed cards opens post detail.
- Tapping AI entry opens AI CarFit.
- Tapping room entry opens voice room or voice room list.

### Feed

Pages:

- Publish sheet
- Create post
- Post detail
- Comment area
- Report/block sheet

Behavior:

- User can create a local post.
- Local post is inserted into the feed.
- Like count updates locally.
- Follow state updates locally.
- Comments are appended locally.
- Report creates a local report record.
- Block adds the user to blacklist and hides or disables interaction with that user.

### AI CarFit

Pages:

- AI intro/payment explanation
- AI form
- AI generated result
- Insufficient balance

Behavior:

- User fills car model, body kit, and customization prompt.
- Submit simulates generation with a short loading state.
- If balance is sufficient, subtract local credits and show a bundled result image.
- If balance is insufficient, show insufficient balance flow.
- Result image can be saved locally if feasible; otherwise show a download action placeholder.

### Chat

Pages:

- Message list
- Private chat
- Video call placeholder

Behavior:

- Render local fake threads.
- User can send text messages locally.
- Unread count updates locally.
- Mic/send/video buttons are local UI actions.
- No real IM, call, network, or push integration.

### Voice Room

Pages:

- Voice room list
- Voice room detail
- Voice message state
- Recording state
- Create group chat

Behavior:

- Render local fake rooms and participants.
- Join opens room detail.
- Mic button toggles local recording state.
- Comments can be appended locally.
- No real RTC or audio streaming.

### Profile and Settings

Pages:

- My profile
- Other user profile
- Followers
- Following
- Edit profile
- Wallet
- Settings
- Blacklist
- Logout confirmation
- Delete account confirmation

Behavior:

- Edit profile updates local user data.
- Followers/following render local relationships.
- Wallet shows local balance and local simulated recharge packages.
- Blacklist renders blocked users and supports unblock.
- Agreements can be static local text pages.

## 6. Data Models

Minimum local models:

```txt
UserProfile
Post
Comment
ChatThread
DialogLine
VoiceRoom
WalletBalance
WalletPackage
AIGenerationRequest
AIGenerationResult
BlockedUser
ReportRecord
```

Service protocol examples:

```txt
AuthService
  login(email:password:)
  logout()
  deleteAccount()

FeedService
  loadPosts(category:)
  createPost(...)
  likePost(postID:)
  followUser(userID:)
  addComment(postID:text:)

AIService
  generate(request:)

WalletService
  currentBalance()
  spend(amount:reason:)
  simulateRecharge(packageID:)

ChatService
  loadThreads()
  loadMessages(threadID:)
  dispatchLine(threadID:text:)

ModerationService
  report(...)
  block(userID:)
  unblock(userID:)
```

All feature code should depend on protocols, not concrete stores.

## 7. Assets and Icons

Existing design references:

- `/Users/teamb01/Desktop/Teikme_UI`
- All current page reference images are 375 x 812 1x PNGs.
- `Icon.png` is available as a 512 x 512 app icon source.

Icon source directory:

- `/Users/teamb01/Desktop/Teikme_UI/icons`

Asset strategy:

- Use `Icon.png` as the source for AppIcon generation.
- Use icons from `icons/` as the primary source for in-app icons.
- Use SF Symbols only as temporary fallback for missing icons.
- Prefer 2x/3x exports from js.design when available.
- Do not crop icons from full-page screenshots unless the design tool cannot export the asset separately.
- Store imported assets in `Assets.xcassets` with stable semantic names.

Preferred `icons/` organization:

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

Naming convention:

```txt
page_purpose_state@scale.png
```

Examples:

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

Must-have icon groups:

- App logo and brand flag.
- Bottom navigation icons.
- Publish plus/create icons.
- Back, more, close, settings, add.
- Like, comment, follow, report, block.
- Send, microphone, video.
- Diamond/credit/wallet visuals.
- AI create/download/result visuals.
- Voice waveform/recording visuals.

If additional assets are downloaded from js.design, generate an asset mapping document:

```txt
file name
page
usage
scale
final/temporary
notes
```

## 8. Testing and Acceptance Criteria

Build checks:

- App builds in Xcode.
- App launches on iPhone simulator.
- No network calls are required for core flows.
- No third-party SDK setup is required.

Functional checks:

- First launch shows onboarding/login flow.
- Login requires agreement acceptance.
- Login persists after app restart.
- Main tabs render Home, Message, and Profile.
- Center publish button opens publish/create sheet.
- Creating a post inserts it into local feed.
- Post detail supports local like, follow, comment, report, and block.
- AI generation subtracts local credits and shows a local result.
- Insufficient balance flow appears when credits are low.
- Wallet package tap simulates recharge locally.
- Chat send appends local message.
- Voice room mic toggles local recording state.
- Profile edit persists locally.
- Blacklist persists locally.
- Logout returns to login.
- Delete account clears current local user data.

Review-oriented checks:

- No real payment or external purchase flow appears.
- No real backend endpoint is called.
- No IM, RTC, AI, analytics, or platform SDK is integrated.
- Report and block features exist and affect local data.
- User agreement/privacy agreement pages are reachable.

## 9. Explicit Assumptions

- Minimum iOS target is iOS 16 unless changed later.
- UIKit is mandatory; SwiftUI is not used for primary screens.
- The first version is local/mock only.
- App Store is the intended distribution target, but real StoreKit purchase integration is deferred.
- English copy from the current designs is preserved.
- Page reference images are already sufficient for layout unless later visual gaps are found.
- Additional js.design work focuses on component icons and reusable visual assets.
