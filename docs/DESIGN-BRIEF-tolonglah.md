# TolongLah 介绍页 + 公司首页 设计要求（Claude 写，2026-12-09）

老板评价第一版：「好不专业」。原因：没有 App 画面、每段都是同一种「小图标+标题+一句话」卡片（像 AI 模板）、内容太少、0%/30 天重复。

## 参考了谁（同类服务平台）
- TaskRabbit：首屏大标题 + 类别标签 + 真人照片；「热门项目」列表；3 步怎么用旁边配图；保障区；数字统计；评价；App 下载；大页脚（服务链接、公司、法律）。
- Thumbtack：首屏一句话 + 一个主按钮 + 「不会被骚扰」的安心小字；类别格子；「为什么选我们」3 点；App 下载区（商店按钮 + 两张 App 画面）；页脚分 公司/客户/师傅/支持 四栏。
- Recommend.my（马来西亚对手）：圆形类别图标一排；按大类分组的服务格子（有图）；3 步；「你是师傅吗？加入」区（工人照片 + Join Now）；页脚有公司地址和注册号。
- 一般 App 落地页共同点：首屏一定是「手机外框 + 真实 App 截图」，标题讲好处，按钮在首屏，速度快。

## 硬规则（不能违反）
1. **不准造假**：不放假评价、假用户名、假星数、假数字（「10,000 位师傅」「4.9 分」这种都不准）。还没上线就不放统计区。截图里如果出现示范名字/评价，只能是 App 设计图本身的示范画面，不能拿来当「用户评价」区。
2. 不写会员价钱（还没定）。只写「固定月费、0% 抽成、新卖家 30 天免费试用，不自动扣款」。
3. 不碰 savetoday/；tolonglah/privacy、terms、delete-account 内容不改。
4. 纯 HTML/CSS（可以少量原生 JS 切语言），不用外部框架和外部字体 CDN；图片压成 WebP，总大小尽量 < 1.5MB；Lighthouse 性能 90+。
5. 三语（zh / en / ms），马来文最长，按钮不能爆版。

## 素材
- App 画面：`D:\Tolong Lah APP\TolongLah-Flutter\docs\design\` 的浅色图：01-首页、02-短视频、03-帖子、04-聊天、06-工作台-今日、08-工作台-店铺、12-服务分类、17-买家订单详情。裁掉设计图周围的说明文字，只留手机画面，放进统一的 Android 手机外框（CSS 画外框即可）。
- Logo：`...\docs\design\branding\`。
- 颜色：主红 #D93A2B，信任青绿 #0B4A47，背景用白和很浅的暖灰（#F7F5F2），深色只用在页脚和一个强调区，不要整块大深青。
- 类别：`assets/data/catalog.json` 26 大类，挑 8–12 个最常用的（冷气、水电、清洁、搬家、装修、汽车维修、电脑手机、美容、补习、宠物…），每个用简单线条图标 + 名字。


## 技术框架（老板 12/09 决定：用 Astro）
- 用 **Astro**（最新稳定版）做静态网站，不用 React/Vue，样式用自己写的 CSS（或 Astro 自带的 scoped style）。JavaScript 只用在语言菜单、常见问题展开这种小地方。
- **三语用真正的网址**（对 Google 搜索好），用 Astro 内置 i18n：中文 `/tolonglah/`，英文 `/tolonglah/en/`，马来文 `/tolonglah/ms/`；公司首页 `/`（英文）。每页加 hreflang、title、description、Open Graph 分享图。
- 共用零件：Header、Footer、PhoneFrame（手机外框）、LangSwitcher；所有文字放在 `src/i18n/zh.json / en.json / ms.json`，不能写死。
- 图片用 Astro 的 `<Image>` 自动转 WebP 并给尺寸。
- **现有网址一个都不能坏**：`/tolonglah/privacy/`、`/tolonglah/terms/`、`/tolonglah/delete-account/`、`/savetoday/...`（App 和 Google Play 都连到这些）。做法：这些旧文件原封不动放进 `public/`，构建后网址和内容不变。构建后用脚本逐一检查这些网址都还在。
- 部署：改用 GitHub Actions 官方 Astro 流程发布到 GitHub Pages（`withastro/action` + `actions/deploy-pages`）。仓库设定里 Pages 来源要改成「GitHub Actions」——**这一步要老板同意后才改**，先在本机 `npm run build && npm run preview` 截图。
- 加 `sitemap.xml`（@astrojs/sitemap）和 `robots.txt`。

## TolongLah 页面结构（tolonglah/index.html，从上到下）
1. **顶部导航**（白底，滚动时固定）：Logo｜找师傅 · 成为师傅 · 常见问题｜语言切换｜红色「下载 App」按钮（即将推出）。
2. **首屏**：左边：小标签「马来西亚 · 新加坡 · 文莱」；大标题讲好处（例：「找附近认证师傅，先看作品再决定」）；一句副标题；Google Play 按钮（即将推出）+ 次按钮「我是师傅」跳到卖家区；一行安心小字（例：「买家免费 · 线下付款给师傅 · 平台不抽成」）。右边：**两台手机叠放**（首页 + 短视频），微微倾斜，有柔和阴影。
3. **类别一排**：圆形/圆角图标 8–12 个，可横向滑动（手机）。
4. **怎么用（买家）3 步**：左右交错排版，每步一张手机截图：① 搜类别和地区 ② 看短视频和作品、聊天谈价 ③ 下单、跟进进度、完成后评价（只有确认完成的订单能评价）。
5. **安心区**（不要用同样卡片；用一行图标 + 一大段对比排版）：认证师傅（提交证件审核）、需要执照的服务要先审核执照、订单里有 SOS 按钮、可举报、平台不经手钱。
6. **成为师傅区**（浅暖灰底，整宽）：大字「0% 抽成。固定月费。」；3 个要点（用短视频和帖子接客 / 自己的店铺页和工作台 / 新卖家 30 天免费试用）；右边放 工作台-今日 + 店铺 两张截图；按钮「申请成为师傅」（即将推出，先指向下载）。
7. **常见问题**（可展开）5–6 条：买家要付钱吗？怎么付钱给师傅？师傅怎么认证？有纠纷怎么办？哪些国家能用？怎么删除账号？（链接到删号页）
8. **下载区**：一句话 + Google Play 按钮（即将推出）+ 一张手机画面。
9. **页脚**（深色 #12191A）：四栏——TolongLah（一句介绍）｜买家（找师傅、常见问题）｜师傅（成为师傅）｜公司与法律（LUCKY GRIND IT、隐私政策、服务条款、删除账号、联络 luckygrindit.support@gmail.com）。底部 © 2026 LUCKY GRIND IT · Malaysia。

## 公司首页（index.html）
- 顶部导航：LUCKY GRIND IT 字标｜Apps · Contact。
- 首屏：一句话 + 小字介绍；右边或下方放**三个 App 的手机画面并排**（TolongLah 首页、SaveToday、Neon Snake 截图；SaveToday/Neon Snake 的图在 D:\My project Web or app\MoneyApp 和 snake 项目里找，找不到就用 App 图标做大卡片，不要空）。
- App 区：每个 App 一整行（左图右文，交错），不是三个小卡：名字、一句介绍、2–3 个要点、Google Play 按钮（TolongLah、SaveToday 写即将推出；Neon Snake 用真链接）、隐私政策链接。
- 页脚：公司名、联络邮箱、各 App 法律页链接。

## 交付
- 本机截图：每页 手机 390 + 电脑 1440，三语各一（公司首页英文即可）。
- 提交，不推送，等 Claude 看截图。
