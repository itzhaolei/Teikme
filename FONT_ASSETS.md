# Teikme Font Assets

Fonts observed from the js.design UI page:

- `pangMenZhengDaoBiaoTiTi.woff`
  - Design name: `庞门正道标题体`
  - Source observed in js.design: `https://img.js.design/assets/font/pangMenZhengDaoBiaoTiTi.woff`
  - Intended use: headings, buttons, bold UI labels that match the design.
  - iOS note: this is WOFF. If UIKit cannot register it directly, convert to TTF/OTF or replace with an official TTF/OTF package.

- `Inter-Wght.ttf`
  - Source observed in js.design: `https://img.js.design/assets/font/Inter-Wght.ttf`
  - Intended use: Latin body text fallback if needed.

- `SourceHanSansCN-Normal.otf`
  - Source observed in js.design: `https://img.js.design/assets/font/SourceHanSansCN-Normal.otf`
  - Intended use: Chinese fallback text if needed.

Text layers should not be exported as image assets. Recreate text in UIKit using `UILabel`, `UIButton`, or text fields with the matching font, size, weight, color, alignment, and line height from js.design.
