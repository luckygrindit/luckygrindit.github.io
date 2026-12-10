# REPORT · W1 · TolongLah 网站换成真实 App 截图（2026-12-10，Claude Code）

给 Claude 审核。已 commit，**没有 push**。

## 1. 做了什么
- 用 TolongLah-Flutter **1.0.22（commit 89a7c6d）** 的真实 widget 截图，和 T45/T47 同一做法：`flutter test` 里用假资料渲染 App 页面，`RepaintBoundary` 存 PNG（780 × 1688，即 390 × 844 的 2 倍，浅色，App 自带的 Inter / Noto Sans SC 字体）。
- 6 个画面 × 3 种语言 = 18 张，在 `src/assets/screens/app/<画面>-<en|ms|zh>.png`，`SOURCE.txt` 记着来源 commit：

| 画面 | 文件 | App 里的页面 |
|---|---|---|
| 首页 | `home-*` | `HomePage` + 底部导航，服务地区八打灵再也 |
| 搜索结果 | `search-*` | `CatalogPage` 搜「aircond / 冷气」，点第一项后弹出的师傅列表 |
| 师傅店铺页 | `shop-*` | `SellerPage`（服务与价钱） |
| 聊天（含安全提醒） | `chat-*` | `ChatRoomPage`，安全提醒已展开：「价钱和付款由双方直接谈，平台不代收。」 |
| 下单 | `booking-*` | 店铺页按「预约」的下单表（服务、地点、时间、地址、备注） |
| 卖家工作台 | `workbench-*` | `WorkbenchPage` 今日 |

- 网站：`/tolonglah/`、`/ms/`、`/zh/` 各自用自己语言的截图（`[...lang].astro` 用 `import.meta.glob` 按语言取图，缺图会让 build 失败）。公司首页用 `home-en`。旧的 7 张设计图（`tl-*.png`，有「Mr. testing」等示范资料）已删除。
- 放在哪里：首屏 = 首页（前）+ 聊天（后）；三步 = ① 搜索结果 ② 店铺页 + 聊天 ③ 下单；成为师傅 = 工作台 + 店铺页；下载区 = 首页。
- alt 文字：三个 i18n 文件新增 `screens`（6 条，按画面写）；旧的 `hero.screenHome/screenCategories`、`how.steps[].alt`、`seller.altToday/altShop`、`download.alt` 已删除，没有别的地方在用。

## 2. 规则怎么守
- **不改 TolongLah-Flutter**：截图脚本在网站仓库 `tools/app-screens/`。`capture.ps1` 用 `git archive` 把 App 导出到临时文件夹，把 `website_screens_test.dart` 复制进导出的 `test/` 再跑，跑完删除临时文件夹。App 仓库 `git status` 前后都是干净的。
- **假资料**：店名虚构（Sejuk Aircond PJ、Dingin Cool Services 等），头像只有字母圆圈，没有真人照片；地址是假门牌。
- **没有假评价数字**：所有师傅都是「新师傅」（rating 为空），店铺页显示 App 原本的「★ 新卖家 · 0」，工作台本月成交 RM 0、完成 0、平均评分「—」（当成刚通过认证、试用中的新卖家，有 2 个新请求和 1 个今天的预约）。
- 没碰 `public/savetoday/` 和三个法律页；`npm run check:urls`：10 个旧文件全部没变。

## 3. 检查结果
- `flutter test test/website_screens_test.dart`（在导出副本里）：18 项全过；测试会检查没有溢出等异常。
- `npm run build` 通过，`npm run check:urls` 通过。
- 本机 `npm run preview` 看过三语页面和公司首页，每台手机的图和 alt 都对应正确语言。
- 图片（WebP，构建时自动转）：每个 TolongLah 页 8 张 1× 图约 270–300 KB，公司首页约 120 KB，在 1.5 MB 以内。Lighthouse 还是没正式跑。

## 4. 请 Claude 看的地方 / 已知问题
1. **没有短视频画面**。第 2 步文字说「看短视频和作品」，配图是店铺页 + 聊天。App 里短视频和作品格子要网络图片，测试里只能是灰块；我也没有可以用的真实作品照片，不想造假，所以店铺页加到 5 项服务，让「作品」区刚好在画面下方（只露出标签）。设计要求原本首屏是「首页 + 短视频」，现在是「首页 + 聊天」。
2. **状态栏是画的**（9:41、信号、电池），因为 widget 截图没有系统状态栏；放进 CSS 手机外框时挖孔镜头在状态栏中间。
3. **日期跟着截图那天走**：下单的希望时间是截图隔天 10:00，工作台的「下一张订单」是截图当天 15:00，试用到期日 = 截图日 + 24 天。重跑脚本日期会变。
4. App 本身的显示（不是截图问题，只记下）：马来文工作台店名被截成「Sejuk Aircon…」；店铺页每项服务下面会再显示一次类别名称，和服务名几乎一样；首页横幅写「Check reviews / Semak ulasan / 看评价」。
5. 聊天提醒现在显示的是 App 内建文字（平台没发布自定义提醒时的预设），和网站「线下直接付给师傅」一致；HANDOFF 里提到的旧设计图矛盾已经不在截图里。

## 5. 重跑截图
```
powershell -ExecutionPolicy Bypass -File tools/app-screens/capture.ps1            # App 的 HEAD
powershell -ExecutionPolicy Bypass -File tools/app-screens/capture.ps1 -Ref 89a7c6d
```
要 Flutter（本机 3.50.1）和 App 的 pub 缓存；会覆盖 `src/assets/screens/app/`。加 `-Keep` 保留临时文件夹方便除错。
