# HANDOFF.md — ACG To-Do 沙盒大改造交接（給下一個零上下文會話）

> **最後更新**：2026-07-29（+ Game Juice v1：+1 打擊感 / 書架 hover / gacha rarity / 鍵盤 / 粒子）
> **重中之重的背景**：呢度係 **`C:\todo_copy2`——正式項目 `C:\todo` 嘅沙盒備份**，純粹測試用途。
> **remote 已移除**（`git remote -v` 應為空），唔可以、唔應該 push 去正式 GitHub repo。
> 正式項目位置：`C:\todo`（remote `git@github.com:pxxpkm/aime-to-do-List.git`）——**唔准喺沙盒做任何會污染正式嘅操作**。
> 全部真相標準：本 HANDOFF + `lib/` 代碼 > `AGENTS.md` > `CLAUDE.md`/`TODO.md`（後兩個已加歷史標記）。

---

## 0. 30 秒摘要

1. **產品**：ACG backlog（Anime/Manga/LN/Game）Flutter Web 追進度 app。正式跑法：`cd acg_todo && flutter build web && python proxy_server.py --port 8090`（沙盒用 **8090**，唔好撞正式 8080）。開 `http://127.0.0.1:8090`。
2. **DB**：`acg_todo/data/library.db`（沙盒 copy，60 作品）——正式 8080 用 `C:\todo\acg_todo\data\library.db`，兩邊獨立。
3. **本會話做完三大工程**（+ 後續 Game Juice）：
   - **多主題系統**：6 包（紙/夜/墨/櫻/森/砂）+ 跟系統/手動模式 + 一撳即用 picker
   - **動感大改造**：3D tilt、stagger 入場、原木書架（默認視圖）、本書開合、Hero gloss、route 柔化
   - **倉庫執整**：v1.1.0、deprecated lint 清 0、SPA deep link fallback
   - **Game Juice v1**（2026-07-29）：+1 蓋章/飄字/COMBO、書架 hover 抽書、Gacha N/R/SR/SSR、媒體庫鍵盤 hotkeys、Hero 趣味粒子
4. **驗證**：`flutter analyze` 0 issues；`flutter test` **191/191 全綠**；改完需 `flutter build web` 再 `:8090` 驗收。
5. **卡位**：冇技術阻塞。**待用戶親自目視驗收**（主題/書架 + Game Juice）後先分批 commit——依家 git 係「1 個 checkpoint commit + 大量未 commit 改動」。

---

## 1. 我們在做什麼任務

呢個 sandbox 係用嚟**大膽試**兩條產品線，全部已落地、等驗收：

### 主線 A · 多主題 + 美化
- 用戶要求：多個主題色（要有黑暗）、可按推薦大膽美化。
- 交付：6 手調主題包 + 一撳即用主題區 + accent 差異化 + hero/牆 hover/confetti 等打磨。

### 主線 B · 動感大改造（「媒體櫃變書架」）
- 用戶要求：動畫效果、媒體庫變書架、撳完有「本書」效果、海報動態。
- 交付（四件全餐）：
  - **P1 動效核心**：`TiltCard`（mouse 3D 傾斜 ±4°）、`FadeSlideIn`（stagger 入場）、路由淡入、進度條追值動畫、+1 pulse
  - **P2 原木書架**：`LibraryBookshelf`（層板木紋漸層＋微斜書＋高低錯落）＋牆|書架切換（`library_view_mode`，**默認 shelf**）
  - **P3 本書開合**：`BookFlip`（rotateY -20° 翻開先入詳情）＋詳情海報 `ArrivingSpine` 書脊閃邊
  - **P4 細件**：Hero 每 13s diagonal gloss sweep、抽海報 rolling blur→揭曉收斂

---

## 2. 已經完成什麼（路徑 + 關鍵決策）

### 2.1 倉庫與版本（checkpoint commit `f27d5ed`，已 commit）
- Root 雜物清零（har/log/jfif 等；session JSONs 搬去 `C:\todo_backups\session_dumps_2026-07-09\` ——佢哋係 AI 會話 dump，唔係資料備份）
- `dist.json`→`docs/bangumi-openapi.json`、`RETRO.md`→`docs/retro/`、Reina 對照計畫→`docs/reinamanager-comparison-plan.txt`
- 版本 1.0.0+1 → **1.1.0+2**；CHANGELOG 補 1.1.0；AGENTS/TODO/CLAUDE 文件對齊
- 修時間炸彈 bug：`DeadlineService.analyze(item, {now})` 可注入時鐘
- 執埋 11 條 Flutter deprecated lint（RadioGroup、onReorderItem、initialValue、initializing formals）——**呢批 4 個檔仲未 commit**

### 2.2 多主題系統（最重要架構事實）
- **Facade 換膽**：`AppColors` 由靜態常量改為動態 facade（`_currentPack` + getters + `bindPack()`）——**438 個 call site 零改動**。全部新顏色必須行 `AppColors.xxx`。
- 六包註冊表：`lib/core/theme/app_palette.dart`（紙 Paper / 夜 Night / 墨 Ink / 櫻 Sakura / 森 Mori / 砂 Dune）。加主題 = 加一個 `AppThemePack`。
- **換膚全量重建靠 `MaterialApp.router(key: ValueKey('app_${pack.id}'))`**（`main.dart`）——頁面係 `const` + `AppColors` 唔係 InheritedWidget，冇 key remount 就會留舊色（第一版撞過呢個 bug，千祈唔好刪個 key）。
- 持久化（`GoalSettingsStore`）：`theme_mode`=`system|manual`（舊 `light|dark` 自動遷移做 manual）、`theme_pack`（手動選擇）、`theme_light_pack`/`theme_dark_pack`（跟系統時各亮度嘅記憶）。
- Settings 主題區：跟系統 Switch（日/夜分組揀包 + 目前顯示標示）／手動六卡一撳即用。
- Accent 規則：**品牌位用 `AppColors.accent`**（FAB、Hero 主按、目標環、選中框…30 處）；類別色（anime/manga…）只留類別語義。

### 2.3 動感大改造
- Motion 共用層 `lib/presentation/widgets/motion/`：`tilt_card.dart`、`fade_slide_in.dart`（含 `staggerDelay`）、`book_flip.dart`、`gloss_sweep.dart`、`arriving_spine.dart`
- 書架 `lib/presentation/widgets/bookshelf/`：`shelf_math.dart`（純函式：perRow/leanFor/chunk）+ `library_bookshelf.dart`（`_WoodPlank` 木紋漸層跟主題深淺）
- `library_page`：書架 display-only；**多選 / 手動排序自動落返海報牆**（拖放排序只有牆支持）
- 全部動效尊重 `MediaQuery.disableAnimations`（減少動效下直通）
- 轉場 `_softEnterTransition`（fade+scale 250ms）取代舊 slide

### 2.4 本輪未 commit 嘅修復
- `proxy_server.py` **SPA deep link fallback**：開唔到檔案嘅 extensionless 路徑 serve index.html（同 Pages `_redirects` 一致）；帶副檔名嘅甩漏照舊真 404
- `Matrix4.translate` deprecated → `translateByDouble`

### 2.5 測試策略（重要教訓，下次照跟）
- 新測試 9 個：`theme_packs_test.dart`（11 個：registry/facade/resolve/遷移/持久化）、`shelf_math_test.dart`（5）、`motion_widgets_test.dart`（tilt/fade/stagger）
- **google_fonts 喺 tests 唔俾 load**：`GoogleFonts.config.allowRuntimeFetching = false` + `runZonedGuarded` 吞 font 噪音（見 theme_packs_test）
- **Mouse hover 測試**：`moveTo` 後 hover 下一幀先派——`pump()` 一下先 pump(duration)（見 motion_widgets_test）

---

## 3. 目前卡在哪

| 項目 | 狀態 |
|------|------|
| 技術阻塞 | **無**——analyze 0、test 183 綠、build web OK |
| **Git 狀態** | HEAD = `f27d5ed` checkpoint；之後全部（lint 遷移 4 檔 + 主題 ~36 檔 + 動感 ~15 檔 + proxy fallback）**未 commit**，等緊用戶目視驗收 |
| 用戶驗收 | 進行中：`:8090` 摸書架/主題；微調項（木色、斜度、flip -20°、gloss 可見度）等緊反饋 |
| 已知取捨 | P3 開書用 -20°（唔係 -90°）因為鳩拙全開會撞 Hero 飛行；長按/快捷鍵/拖放喺書架停用 |
| 正式 `C:\todo` | 完全未郁，隔離維持中（remote removed） |

---

## 4. 下一步計畫（畀新會話）

### 即刻（用戶驗收後）
1. **分批 commit**（未得用戶同意**唔好郁 git**；事先問准）建議三個：
   - `fix: migrate deprecated Flutter APIs（RadioGroup/onReorderItem/initialValue）`
   - `feat: multi-theme system（6 packs, facade swap, one-tap picker）`
   - `feat: motion overhaul（tilt, bookshelf, book flip, gloss）+ SPA fallback`
2. 按用戶反饋微調書架/主題數值（全喺 `shelf_math.dart`、`app_palette.dart`、`book_flip.dart` 幾個檔）

### 中期（產品向，用戶話事）
- 書架拖放排序（而家 display-only）
- Phase 3-A「夜間影院」主頁/詳情大改版（上次 plan 未揀）
- 公網 Pages 部署佢呢套主題+書架（現 Pages 係舊 build；部署前要 `flutter build web --release --base-href /` + wrangler，**正式 project 部署必須喺 `C:\todo` 做，唔可以喺沙盒**）

### 長遠
- 雲端同步 Path C/D（Supabase 或 D1；而家公網版只有瀏覽器 Hive）

---

## 5. 踩過的坑（全部係本 sandbox 實測權威經驗）

1. **開錯 port = 空庫幻覺**；`flutter run` 隨機 port 會降級 Hive。正式跑法永遠 `proxy_server.py`（沙盒 8090，正式 8080）。
2. **改 Flutter 後必須 `flutter build web`** 先更新 proxy 靜態檔；SW 鎖舊 JS 用設定→強制重新載入。
3. **8080/8090 俾舊 process 佔住**會似 API 404：`Get-NetTCPConnection -LocalPort <port> -State Listen` 殺咗再開。
4. **換主題唔跟色**＝唔記得 `ValueKey` remount（見 §2.2）；加新畫面用色必經 `AppColors`，唔好用 `const` 包住佢（getter 唔係 const——compile 會逐個報）。
5. **PowerShell 5.1**：`MatchCollection` 要用 `@(...)` 先 index 到；`Invoke-WebRequest` 加 `-UseBasicParsing`；`[IO.File]::WriteAll*` 寫 UTF-8 無 BOM 用 `[Text.UTF8Encoding]::new($false)`。
6. **測試**：google_fonts 要熄 runtime fetch + guarded zone；hover/timer 要俾多一個 dispatch `pump()`；fixed-now 測試要 clock 可注入（DeadlineService 已可）。
7. **書架/詳情 3D Transform** 唔影響 Hero 飛行（Hero 用 frame 唔用 painted transform）——所以開書後推入詳情係自然嘅。
8. `Matrix4.identity()..translate(...)` 已 deprecated，用 `..translateByDouble(x, y, z, 1.0)`。

---

## 6. 關鍵指令

```powershell
cd C:\todo_copy2\acg_todo
flutter analyze        # 應為 0 issues
flutter test           # 應為 183 全綠
flutter build web

# 一鍵啟動／停車（俾用戶）：雙擊
acg_todo\start_acg_todo.bat            # 沙盒 :8090 起 server + 開頁（已運行 → 只開頁）
acg_todo\stop_acg_todo.bat             # 停 server（重啟 = stop + start）
python proxy_server.py --port 8090     # 手動跑法

# 殺 8090 舊 process：
Get-NetTCPConnection -LocalPort 8090 -State Listen | % { Stop-Process -Id $_.OwningProcess -Force }
```

## 7. 關鍵檔案索引（本輪新增/大改）

| 用途 | 路徑 |
|------|------|
| +1 打擊感 / combo | `presentation/widgets/motion/progress_hit_fx.dart` + `providers/play_combo_provider.dart` + `utils/increment_with_juice.dart` |
| Gacha rarity | `domain/services/gacha_rarity.dart` + `poster_gacha_dialog.dart` |
| 書架 hover 抽書 | `bookshelf/shelf_math.dart`（`shelfLeanAtHover`）+ `library_bookshelf.dart` |
| 趣味粒子 | `motion/theme_particles.dart`；設定 `GoalSettingsStore.funParticles` |
| 主題包註冊表 | `lib/core/theme/app_palette.dart` |
| 動態色 facade | `lib/core/theme/app_colors.dart`（`bindPack`，唔好再加常量） |
| 換膚 remount + 啟動 | `lib/main.dart`（`ValueKey('app_${pack.id}')`） |
| 主題儲存+解析 | `GoalSettingsStore`（theme_*）+ `presentation/providers/theme_provider.dart` |
| 主題設定 UI | `settings_page.dart` `_ThemeSettingsPanel` |
| 書架 | `presentation/widgets/bookshelf/{shelf_math,library_bookshelf}.dart` + `library_page` 切換 |
| 動效共用 | `presentation/widgets/motion/{tilt_card,fade_slide_in,book_flip,gloss_sweep,arriving_spine}.dart` |
| SPA fallback | `proxy_server.py` `_spa_rewrite_if_route` |
| 一鍵啟動 | `acg_todo/start_acg_todo.bat`（8090；python 用 `where` 解析） |
| 新測試 | `test/unit/theme_packs_test.dart`、`test/unit/shelf_math_test.dart`、`test/widget/motion_widgets_test.dart` |

---

## 8. 畀新 Agent 嘅第一句

> 你喺**沙盒 `C:\todo_copy2`**（正式喺 `C:\todo`；remote 已 remove，唔好 push/部署）。先 `git status` 同 `flutter test`（應 183 綠）。本輪主題+書架+動效**已完工但未 commit**，正等你（用戶）喺 `:8090` 驗收——驗收 OK 先問准分批 commit。換膚/動效規則睇 §2.2 同 §5；改善話題色只用 `AppColors`，新主題加喺 `app_palette.dart`。

*2026-07-28 會話結束時重寫；舊版 HANDOFF 嘅 SQLite/8080 經驗已濃縮入 §5。*
