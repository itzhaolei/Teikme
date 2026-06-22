# Teikme Asset Export Report

## Export Source

- Design URL: `https://js.design/f/mhcxL0?mode=design&p=g3kKn4y0uq`
- Design page used: `页面 1 / UI`
- Output directory: `/Users/teamb01/Desktop/Teikme_UI/icons`

## Exported Assets

### App

- `/Users/teamb01/Desktop/Teikme_UI/icons/app/app_icon.png`
  - 512 x 512
- `/Users/teamb01/Desktop/Teikme_UI/icons/app/app_icon@2x.png`
  - 1024 x 1024
- `/Users/teamb01/Desktop/Teikme_UI/icons/app/app_icon@3x.png`
  - 1536 x 1536
- `/Users/teamb01/Desktop/Teikme_UI/icons/app/app_icon_source_image.png`
  - 1024 x 1024
  - Extracted from the `Gemini_Generated_Image_z8mighz8mighz8mi.png` layer.

### Onboarding

- `/Users/teamb01/Desktop/Teikme_UI/icons/onboarding/onboarding_hero.png`
  - 2048 x 2048
  - Extracted from the `jimeng-2026-04-02-7429...png` image layer.

### Common Images

- `/Users/teamb01/Desktop/Teikme_UI/icons/common/motor_garage_scene.png`
  - 2048 x 2048
  - Shared motorcycle garage / maintenance scene image used across multiple pages.
- `/Users/teamb01/Desktop/Teikme_UI/icons/common/extracted/image_69ce3b_avatar_or_icon.png`
  - 1200 x 979
  - Extracted from an `image.png` layer.
- `/Users/teamb01/Desktop/Teikme_UI/icons/common/extracted/image_69cddae4.png`
  - 480 x 544
  - Extracted from an `image.png` layer.

### Fonts

- `/Users/teamb01/Desktop/Teikme_UI/icons/fonts/pangMenZhengDaoBiaoTiTi.woff`
  - Design font name: `庞门正道标题体`
  - Used by text layers such as buttons and titles.
- `/Users/teamb01/Desktop/Teikme_UI/icons/fonts/Inter-Wght.ttf`
  - Latin text fallback observed from the design page.
- `/Users/teamb01/Desktop/Teikme_UI/icons/fonts/SourceHanSansCN-Normal.otf`
  - Chinese fallback observed from the design page.

## Important Text Rule

Text layers must not be exported as images.

UIKit should recreate text with native components such as:

- `UILabel`
- `UIButton`
- `UITextField`
- `UITextView`

Use the matching font, size, color, alignment, and line height from js.design. The observed primary display font is `庞门正道标题体`.

## Notes

- The `Icon` layer exported correctly through js.design slice export and produced `1x`, `2x`, and `3x` PNGs.
- Some nested image layers do not expose a direct export button reliably through browser automation, so their original js.design image URLs were extracted from the selected layer CSS and downloaded with the js.design referer.
- Several UI icons appear to be nested vector/group layers without semantic names. They should not be confused with text layers. If more precision is needed later, manually adding export slices in js.design for those specific icon layers will make batch export more reliable.
- Existing `/Users/teamb01/Desktop/Teikme_UI/icons/Post.png` is a 45 x 22 PNG, but the design also contains `Post` as a text layer. Prefer native text for labels unless this PNG is intentionally used as a decorative asset.
