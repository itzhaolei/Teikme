# Teikme UI QA Tracker

This file is the shared progress board for UI fidelity work.

## Workflow

- `Cicero_test_ui` records QA findings here and must not edit production code or resources.
- UI repair agents such as `Wegener_fix_ui`, `Poincare_fix_ui`, and `Leibniz_fix_ui` fix assigned items and mark them checked only after code changes are complete.
- The main window agent watches this file to count remaining work, then sends completed fixes back to Cicero for strict re-acceptance.
- A task is only truly closed after Cicero accepts it or records no remaining difference for that item.

## Status Legend

- `[ ]` Open: confirmed issue still needs work.
- `[~]` Fixed by repair agent, waiting for Cicero re-acceptance.
- `[x]` Accepted by Cicero.

## P0 Visual And Flow Items

- [x] `发布.png`: Rebuild `CreateSheetViewController` as full-screen overlay; Post opens publish post, Create opens AI, blank area can dismiss.
  - Repair: Repair pass 2: replaced SF Symbol publish/create icons with UIKit-drawn paper-plane and plus marks, rebuilt price badge with custom faceted diamond, strengthened dotted burst texture, added inner card strokes, shadows, and bottom line/checkered detail while keeping Post -> CreatePost, Create -> AI, and blank dismiss.
  - QA: accepted. Static re-check confirms the previous SF Symbol card icons were replaced with custom drawn marks, the overlay remains full-screen, blank dismiss remains available, and Post/Create route to the expected screens.
  - QA blur note: static code uses a dark `UIBlurEffect` overlay (`blur.alpha = 0.72`), which is directionally correct for the heavily blurred/dimmed design. Final visual sign-off still needs a simulator/device screenshot to confirm blur radius, darkness, and background visibility match `发布.png`.
- [x] `发布动态.png`: Align `CreateEntryViewController`; no title; top logo, upload card, copywriter, input, chips, POST button, back works.
  - Repair: Repair pass 4: added CreatePost-specific back-button offsets so the shared secondary-page back control no longer covers the top-left logo; retained no explicit title; kept upload plus as UIKit-drawn `PlusMarkView`; tightened upload card stroke/shadow, input typography/inset, chip borders, and POST button inner stroke/375x812 spacing while preserving back pop behavior.
  - Repair: Wegener reported completed or retained as meeting P0 baseline.
  - QA: accepted by `Cicero_test_ui`. Static re-check confirms no explicit title, back-button offsets avoid the top-left logo overlap, upload plus is now a UIKit-drawn `PlusMarkView`, and upload/chip/input/POST styling has been tightened while preserving back pop behavior.
- [x] `首页.png`: Fix custom TabBar center button so no hidden gray icon shows; restore outline/layering.
  - Repair: Repair pass 4: replaced the home/message tab icons and center plus with UIKit-drawn controls, removed `UIImage(systemName:)` usage from `MainTabBarController`, added a white center cutout layer plus halo/orange button layering to cover any hidden gray bottom icon, and kept the existing primary/secondary tabbar hide logic including the new cutout layer.
  - Repair: Wegener reported completed.
  - QA: accepted by `Cicero_test_ui`. Static re-check confirms `MainTabBarController` no longer uses SF Symbols for home/message/center plus, includes the white center cutout/halo/orange button layering, and keeps primary/secondary TabBar hide behavior. Final pixel confirmation of hidden gray-icon removal still depends on simulator/device screenshot availability.
- [x] `评论区.png`: Convert comments to over-full-screen bottom drawer; include title, comments, input/send; blank/handle can close.
  - Repair: Repair pass 3: send now ignores empty input, appends each non-empty local "You" comment into the drawer list, scrolls to the new comment, clears/resigns input, keeps the drawer open, and continues using the custom-drawn paper-plane button instead of SF Symbols.
  - Repair: Repair pass 2: send button now uses a UIKit-drawn paper-plane mark instead of SF Symbol, tapping send keeps the drawer open, simulates a local "You" comment, clears/resigns the input, and preserves blank/handle dismissal.
  - QA: accepted. Static re-check confirms the drawer is over-full-screen, blank/handle close remain available, send uses a custom drawn paper-plane mark, and send appends a local comment without closing the drawer.
  - QA blur note: static code uses a dark `UIBlurEffect` overlay (`blur.alpha = 0.72`) behind the drawer. Keep accepted for flow, but final visual sign-off still needs screenshot comparison for the frosted background darkness and bottom-sheet translucency/gradient against `评论区.png`.
- [x] `余额不足.png`: Convert insufficient balance to over-full-screen overlay card; show `*300`, Sorry text, Recharge; blank can close.
  - Repair: Repair pass 4: kept the over-full-screen dark blur overlay and blank-area close, replaced the generic price badge with a design-specific black slanted badge and faceted diamond, added card inner border/shadow calibration, preserved `*300`, Sorry text, Recharge layout, and kept Recharge dismiss-then-push Wallet flow so it does not trap the modal.
  - Repair: Wegener reported completed.
  - QA: accepted by `Cicero_test_ui`. Static re-check confirms the overlay remains over-full-screen with dark `UIBlurEffect`, blank close works, Recharge dismisses then pushes Wallet, the card has calibrated inner border/shadow, and `*300` now uses a design-specific slanted badge with faceted diamond.
- [x] `举报拉黑.png`: Convert report/block to bottom drawer with only Block, Report, Cancel; blank/Cancel closes and actions do not trap the user.
  - Repair: Repair pass 3: Report opens an in-drawer report reason flow with selectable local reasons, Submit Report writes a local moderation record and shows a Done state, Block writes Nolly to the local blocklist and closes, and Cancel/blank/handle remain safe exits.
  - Repair: Repair pass 2: Report now opens an in-drawer report flow with reason choices, Submit Report, Cancel, and a submitted/Done state instead of only dismissing; Block still writes to the local blocklist and closes, blank/handle/Cancel remain safe exits.
  - QA: accepted. Static re-check confirms the primary drawer has Block, Report, and Cancel, blank/handle/Cancel close safely, Block writes locally and closes, and Report opens an in-drawer report flow instead of merely dismissing.
  - QA blur note: static code uses a dark `UIBlurEffect` overlay (`blur.alpha = 0.72`) behind the drawer. Keep accepted for flow, but final visual sign-off still needs screenshot comparison for blur intensity, background visibility, and sheet color/gradient against `举报拉黑.png`.
- [x] P0 entry flow: Present overlay/drawer for balance, comments, report/block, and chat more instead of pushing wrong full-screen pages.
  - Repair: Repair pass 3: rechecked dynamic detail comments/report-block and private-chat more use over-full-screen drawers; AI insufficient balance remains an over-full-screen overlay; comments send no longer closes and report action no longer just dismisses.
  - Repair: Repair pass 2: verified no push calls remain for Comments/ReportBlock/InsufficientBalance; comments send now keeps the drawer open and appends a local comment, and report action now opens an in-drawer report flow instead of only closing.
  - QA: accepted. Static re-check confirms comments and report/block are presented as over-full-screen drawers, insufficient balance remains an over-full-screen overlay, comments send no longer closes the drawer, and report no longer only dismisses.
- [ ] `退出登录确认.png` / `删除账号确认删除.png`: Confirm dialogs must match the design blur/frosted-glass overlay.
  - Repair: not yet assigned in this tracker.
  - QA: not accepted. This is a new QA item opened during blur/frosted-glass review, not one of the original 7 P0 tracker rows. Design shows a strongly blurred/dimmed background behind the orange confirm card. Static code for `ConfirmSheetViewController` uses `view.backgroundColor = UIColor.black.withAlphaComponent(0.45)` without `UIBlurEffect`, so the background will dim but not get the required frosted/blurred treatment.

## Current Count

- Open: 1
- Fixed waiting QA: 0
- Accepted: 7

## Cicero Re-Acceptance Notes

First Wegener repair pass re-accepted by Cicero at 100% coverage of P0 items. Result: not accepted; all 7 P0 tracker items remain open due high-fidelity and flow gaps listed above. Build succeeded with `xcodebuild`, but simulator installation/screenshot verification was blocked by CoreSimulatorService connection errors in the current environment.

Incremental re-acceptance for 4 repaired items completed by Cicero: `发布.png`, `评论区.png`, `举报拉黑.png`, and P0 entry flow are accepted. Build succeeded with `xcodebuild`; simulator screenshot verification remains blocked by CoreSimulatorService connection errors in the current environment.

Blur/frosted-glass re-check added: accepted overlay/drawer items keep their flow acceptance but need final screenshot comparison for blur intensity and background visibility. A new open item was added for logout/delete confirmation dialogs because `ConfirmSheetViewController` currently dims without applying a blur effect.

Incremental re-acceptance by `Cicero_test_ui`: `发布动态.png`, `首页.png`, and `余额不足.png` are accepted after Leibniz_fix_ui repair pass 4. Build succeeded with `xcodebuild`; simulator screenshot verification remains blocked by CoreSimulatorService connection errors in the current environment. The only remaining open tracker item is the new blur/frosted-glass QA item for logout/delete confirmation dialogs.
