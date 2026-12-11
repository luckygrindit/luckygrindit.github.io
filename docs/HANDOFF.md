# 交接记录

新的记录写在最上面。

## 2026-12-11 · Claude Code · T49 接住 App 分享链接 + assetlinks

- App 1.0.24 起分享链接是 `https://luckygrindit.github.io/tolonglah/#post-<id>` / `#video-<id>`（旧 netlify 网址已删）。
- `src/components/SharedLink.astro`：网址有这种 # 才显示卡片（id 只接受 A-Z a-z 0-9 _ -）。Android：「在 TolongLah App 打开」= `intent://app/post/<id>`（或 `app/video?id=<id>`）`#Intent;scheme=tolonglah;package=com.tolonglah.app`，没装 App 就跳 Google Play；非 Android 隐藏这个按钮，显示「只有 Android 版」。`/tolonglah/`（英文）上按浏览器语言选 en/ms/zh，`/ms/`、`/zh/` 用自己的语言。文字在 i18n 的 `shared`，Play 网址在 `playUrls.tolonglah`。
- `public/.well-known/assetlinks.json`：com.tolonglah.app，Play 应用签名 D6:CD…C3:AB + 上传钥匙 5A:58…29:F8。`check:urls` 也检查它。
- 页面其他地方的「即将推出」按钮没改。

## 2026-12-10 · Claude Code · W1 换成真实 App 截图

- TolongLah 页三种语言、公司首页都改用 App 1.0.22 的真实 widget 截图（假资料、无评分），18 张在 `src/assets/screens/app/<画面>-<en|ms|zh>.png`：home、search、shop、chat、booking、workbench。旧的设计图 `tl-*.png` 已删。
- 重跑：`powershell -ExecutionPolicy Bypass -File tools/app-screens/capture.ps1`（`-Ref <commit>` 指定 App 版本）。脚本用 `git archive` 导出 App 到临时文件夹再跑 `tools/app-screens/website_screens_test.dart`，不碰 App 仓库。App 页面改了以后，这个测试可能要跟着改 override。
- alt 文字在 i18n 的 `screens`。细节、已知问题见 `docs/REPORT.md`。没推送。

## 2026-12-09 · Claude Code · 默认语言改成英文

- 语言按钮顺序统一为 English、Bahasa Melayu、中文（`src/i18n/index.js` 的 `tlLangs`）。
- TolongLah 介绍页：`/tolonglah/` 是英文，`/tolonglah/ms/` 马来文，中文移到 `/tolonglah/zh/`。旧的 `/tolonglah/en/` 用 `astro.config.mjs` 的 `redirects` 跳到 `/tolonglah/`（不进 sitemap）。hreflang 的 x-default 是 `/tolonglah/`。
- 三个 TolongLah 法律页只改了语言按钮顺序，内容没动；没有 `?lang=`/`#` 时 `legal.js` 本来就显示英文。`scripts/legacy-files.json` 里这三页的指纹已更新。
- `check:urls` 现在也检查 `/tolonglah/` 是英文、`/tolonglah/zh/` 是中文、`/tolonglah/en/` 会跳转。
- SaveToday 的两个法律页（7 种语言，English 已排第一）没改。
- 上面 2026-12-09 第一条记录里写的「`/tolonglah/`（中文）、`/tolonglah/en/`」已过时，以这条为准。

## 2026-12-09 · Claude Code · Neon Snake 隐私政策页

- 新增 `/neonsnake/privacy/`（`public/neonsnake/privacy/index.html`，英文，沿用 `public/style.css`，和 SaveToday 隐私页同一样式）。取代原本的 TermsFeed 页；公司首页的 App 卡片和页脚都已改连这个网址。
- 内容依据 `D:\My Project HTML GAMES\snake-game\app-release-v101-fixed.aab`（Capacitor 包的 HTML 游戏，`com.yourgame.snake`）：只有 INTERNET 权限，没有广告、分析、Firebase 或 Google Play 服务 SDK；只在本机 localStorage 存最高分和颜色主题；读取设备语言、用震动；唯一的网络请求是从 Google Fonts 载入字体。游戏改版（加广告、分析、排行榜等）时这页要跟着改。
- `npm run check:urls` 已加上这个网址。**还要做**：到 Play Console 把 Neon Snake 的隐私政策网址换成 https://luckygrindit.github.io/neonsnake/privacy/ 。

## 2026-12-09 · Claude Code · 网站改用 Astro 上线

### 网站用什么做的
- **Astro 7**（静态网站，Node 24），没有 React/Vue，没有外部字体或 CDN。样式是自己写的 CSS。JavaScript 只用在手机版菜单。
- 网址 https://luckygrindit.github.io ，仓库 `luckygrindit/luckygrindit.github.io`，本机在 `D:\My project Web or app\LuckyGrindIT-Website`。
- 主要文件：
  - `src/pages/index.astro`：公司首页（英文）。
  - `src/pages/tolonglah/[...lang].astro`：TolongLah 介绍页，一个模板生成 `/tolonglah/`（中文）、`/tolonglah/en/`、`/tolonglah/ms/`。没用 Astro 内置 i18n 路由，因为它只支持把语言放在网址最前面。
  - `src/i18n/zh.json`、`en.json`、`ms.json`：页面上所有文字。改文字只改这里，三种语言一起改。
  - `src/components/`：Header、Footer、PhoneFrame（CSS 手机外框）、LangSwitcher、PlayBadge、Icon。
  - `src/assets/screens/`：App 截图（PNG 原图，构建时自动转成 WebP）。
  - `public/`：原样复制到网站的文件（旧法律页、分享图 `og/`、`robots.txt`、`favicon.svg`）。
- 设计要求见 `docs/DESIGN-BRIEF-tolonglah.md`。

### 怎么在本机预览
```
npm install
npm run build        # 构建到 dist/
npm run check:urls   # 检查旧网址的文件都还在、内容没变
npm run preview      # 打开 http://localhost:4321
```
改画面时也可以用 `npm run dev`（会自动刷新）。

### 怎么发布
- 推送到 `main`，GitHub Actions（`.github/workflows/deploy.yml`）会自动构建并发布到 GitHub Pages，通常一两分钟。
- 仓库设定 Settings → Pages → Source 必须是「GitHub Actions」（已改好，不要改回分支）。
- 发布流程会先跑 `npm run check:urls`，旧网址只要缺了或内容变了就会失败，不会发布。
- 2026-12-09 第一次发布曾因 GitHub 账号付款问题没启动（Billing & plans），老板已处理。以后 Actions 一启动就失败、日志是空的，先看账单。

### 哪些旧网址不能动
App 和 Google Play 都连到这些网址，内容和网址都不能改：

| 网址 | 文件 |
|---|---|
| `/tolonglah/privacy/` | `public/tolonglah/privacy/index.html` |
| `/tolonglah/terms/` | `public/tolonglah/terms/index.html` |
| `/tolonglah/delete-account/` | `public/tolonglah/delete-account/index.html` |
| `/savetoday/privacy/` | `public/savetoday/privacy/index.html` |
| `/savetoday/delete-data/` | `public/savetoday/delete-data/index.html` |

它们用到的 `public/style.css`、`public/tolonglah/legal.css`、`legal.js`、`favicon.png` 也不能动。

- 这些文件的指纹记在 `scripts/legacy-files.json`。`.gitattributes` 让 Git 不改它们的换行符。
- 如果以后老板要求改法律页，改完要同时更新 `scripts/legacy-files.json` 里的指纹，否则发布会被挡下。

### 还没做的事
1. ~~换成真实截图、按语言选图~~：2026-12-10 W1 已做（见最上面一条）。还缺短视频画面，见 `docs/REPORT.md` 第 4 节。
3. **上架后把「即将推出」换成 Google Play 链接**。在 `src/i18n/index.js` 的 `playUrls` 加上 TolongLah（`com.tolonglah.app`）和 SaveToday（`com.luckygrindit.savetoday`）的网址，再给 `PlayBadge` 传 `href`。位置：TolongLah 页的首屏、卖家区按钮、下载区，以及公司首页的两张 App 卡片。
4. **会员价钱确定后再加上**。现在只写「固定月费、0% 抽成、新卖家 30 天免费试用、不自动扣款」。价钱加在 `seller` 那段（三种语言），新加坡和文莱的价钱也要一起定。

### 其他要注意的
- 聊天设计图上写着「在 App 里聊天和付款才有记录…到 App 外交易，风险自负」，和网站、服务条款说的「线下直接付给师傅」矛盾。要改的是 App 的文案，不是网站。
- Lighthouse 还没正式跑过（本机下载被权限挡下）。粗测结果：马来文页手机版 LCP 约 0.3 秒、CLS 为 0，整页约 106 KB（首页约 127 KB）。
