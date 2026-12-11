商人交易 UI（2026-12-11）

构建：运行数据包 Other DP/tools/build_merchant_ui.ps1。
风格及格位来源：当前 assets/minecraft/textures/gui/container/inventory.png。
商人界面的物品槽由原生 MerchantMenu 固定，普通物品栏比背包横移 100 像素。
第一格背包入口、其后八格饰品位及其余物品格，直接复用背包贴图的像素。
没有更改交易、背包入口或饰品逻辑。

生成资产：
assets/minecraft/textures/gui/container/villager.png（512×256，实际界面276×166）
assets/minecraft/textures/gui/sprites/container/villager/（9个原生尺寸图标）
assets/minecraft/textures/gui/sprites/widget/button*.png及九宫格元数据（三种状态，统一3像素边框）

交易列表使用原版通用按钮，因此其他原生通用按钮也会使用蓝灰／银紫配色。
原生标题、价格、物品、悬停说明和翻译由游戏正常绘制。
merchant-preview.png 是贴图布局预览，未绘制运行时标题、交易物品和数量。
已核对全部12474个物品栏像素、原生精灵尺寸和按钮九宫格元数据。
按 F3+T 重载资源包即可生效。
