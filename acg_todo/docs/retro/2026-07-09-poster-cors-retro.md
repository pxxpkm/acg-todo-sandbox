# RETRO — 海報鬼打牆（Web CORS）

> **日期**：2026-07-09  
> **源頭 session**：`session/接手任務_HANDOFF_上午9.48.json`  
> **結果**：✅ 本機同域 proxy 後 Bangumi 海報可載入；✅ large 封面；⚠️ 勿再用 `python -m http.server` 當主 serve

---

## 0. 一句話

**災難源於接手時把「不要用 `http.get`」的正確診斷，錯誤升格成「`CachedNetworkImage` / `WebHtmlElementStrategy` 就能在 Web 顯示無 CORS 的 lain 圖」，並把 proxy 排除、把 v0 綁進同一 sprint、用 test 綠燈當完成。**

真正能穩解的是：**同域 `/proxy` + 只存 canonical HTTPS URL + 顯示層 platform 適配**。

---

## 1. 問題本質

| 層 | 事實 |
|----|------|
| CDN | `lain.bgm.tv` **不給** `Access-Control-Allow-Origin` |
| Flutter Web | `Image.network` / `CachedNetworkImage` 用 **XHR/fetch 下載 bytes 再解碼**，不是 no-cors `<img>` |
| 後果 | 圖可以 200，JS 讀不到 → `CORS` / `net::ERR_FAILED 200` → fallback icon |
| AniList 對照 | AniList CDN **有** ACAO → 同套 widget 往往「有圖」→ 易誤判「App 半好」 |

**資料層（有 `posterUrl`）≠ 顯示層（瀏覽器允許讀 bytes）。**

---

## 2. 時間線（為何像鬼打牆）

| 階段 | 動作 | 結果 |
|------|------|------|
| 接手前 HANDOFF | 已標海報 Critical；方案偏「別 data URL」 | 問題已在，未解 |
| Sprint 0 | 刪 `ImageLoadQueue` / data URL → `CachedNetworkImage` | 仍無 Bangumi 圖 |
| Sprint 0.5 | `WebHtmlElementStrategy.fallback` + **遷 v0 搜尋** | 仍無圖；引入 `//` URL |
| HAR | 全 `fetch`、**0 筆 `img`** | strategy 未變 HTML 路徑 |
| Sprint 0.6 | `prefer` + https + Hive repair | 仍無圖 |
| error.JPG | `127.0.0.1:8080//lain...` → HTML 當圖解 | **新坑**（協定相對 URL） |
| Sprint 0.7 | normalize `//` / localhost 嵌套 | 回到純 CORS |
| 後續 | corsproxy.io → **403**（LOG 7.0） | proxy 概念對、服務拒 |
| 方案 I | `proxy_server.py` + `toProxyUrl` | ✅ 有圖 |
| LOG 8.0 | 8080 跑 `python -m http.server` | `/proxy` → **404** 又無圖 |
| large | 優先 `images.large`、`/c|m|s|g/`→`/l/` | 清晰度 |

**同一 UI 症狀「無海報」背後換過：CORS / 403 / 404 / URL 錯 / 未開 server / 小圖糊。**

---

## 3. 源頭 session 的原罪

### 3.1 半對半錯的架構賭注

```
對：Web 不要 http.get 拉跨域圖轉 data URL 塞 Hive
錯：CachedNetworkImage / Image.network ≈ 瀏覽器 no-cors <img> → 免 CORS
```

### 3.2 把正解劃成 Out of scope

計劃寫死排除 **CORS proxy**，之後只能在 Flutter API 裡打轉（fallback / prefer / HtmlElement…）。

### 3.3 範圍膨脹

顯示 CORS 與 **Bangumi 搜尋遷 v0** 綁同一輪 → 正交問題疊加；v0 的 `//lain...` 造成 `127.0.0.1:8080//lain` 解碼爆炸。

### 3.4 錯誤完成標準

`flutter analyze` / `flutter test` 綠 =「完成」；  
**沒有**「Network 200 + 畫面有圖」閉環。

### 3.5 固化錯誤 dev 習慣

反覆教：

```bash
cd build/web && python -m http.server 8080
```

後來有 `/proxy` 時，這條指令 = 全站海報 404。

---

## 4. 「初頭有成功過」怎麼理解

在 `接手任務_HANDOFF_上午9.48.json` **內部**，Bangumi 海報**沒有**被瀏覽器證據驗收通過。

較可能的「成功感」：

| 來源 | 說明 |
|------|------|
| AniList 有圖 | CDN 有 CORS，對照 Bangumi 像「半好」 |
| 功能可用 | 搜尋/新增/主頁在，只是 fallback icon |
| 錯誤形態在變 | 像在修，其實沒過 CORS |
| 更後的 proxy | 真成功；再被 `http.server` 打回 |

不要記成「Sprint 0 修好過又弄壞」——應記成「**錯誤主線鎖定後長期未過顯示層**」。

---

## 5. 最終正確架構

```
[Bangumi API] images.large / common / ...
        │
        ▼
[Hive] posterUrl = canonical https://lain.bgm.tv/pic/cover/l/...
        │  normalize: https、//、localhost 嵌套、c|m|s|g → l
        ▼
[PosterImageWidget]
   Web  → toProxyUrl → Image.network(http://127.0.0.1:8080/proxy?url=...)
   IO   → CachedNetworkImage(直連，無瀏覽器 CORS)
        │
        ▼
[proxy_server.py]  靜態 build/web + GET /proxy?url=
   allowlist *.bgm.tv
   上游拉圖 + Access-Control-Allow-Origin: *
```

| 禁止 | 原因 |
|------|------|
| `http.get` / data URL 塞 Hive | CORS + IndexedDB 膨脹 |
| 賭 `WebHtmlElementStrategy` 免 CORS | 3.x 仍常走 fetch |
| 第三方 public CORS proxy 當產品解 | 403 / 不穩 |
| `python -m http.server` 當正式 serve | **無 `/proxy`** |
| 存 `common` 當主頁大海報 | 糊（~13KB vs large ~數百 KB） |

---

## 6. 無圖時診斷口訣（先跑再改 code）

```
1. Network 海報完整 URL？
2. Status：200 / 403 / 404 / CORS failed / 連線被拒？
3. Host：lain / corsproxy / 127.0.0.1/proxy？
4. 本機 8080 process 的 command line 是什麼？
```

| Status / 現象 | 先查 |
|---------------|------|
| CORS / `ERR_FAILED 200` | 跨域 + XHR；要同域 proxy |
| 403 在第三方 proxy | 換可控 proxy |
| 404 `File not found` 在 `/proxy` | **錯 server**（多半是 http.server） |
| 連線被拒 | server 沒開或已關終端機 |
| 200 但糊 | `/c/` vs `/l/` 尺寸 |
| 200 且清晰仍 fallback | widget / cache / 舊 build |

---

## 7. 工程紀律（防再踩）

1. **一次只動一層**：先顯示過 CORS，再 API 版本，再畫質。  
2. **DoD 必須含瀏覽器證據**：`/proxy` 200 + 畫面有圖；test 綠只是必要非充分。  
3. **平台邊界當一等公民**：Web 顯示路徑 ≠ IO。  
4. **Canonical URL 與顯示 URL 分離**：Hive 存 lain；proxy 只在 Web 顯示時包。  
5. **單一啟動方式**：只用 `python proxy_server.py`（見 HANDOFF）。  
6. **註解與假設要可證偽**：Network `Type=fetch` 就不要再說「native img」。  
7. **HANDOFF 排除 proxy 類解法時要質疑**：CORS 已現形則 proxy 應進候選，不是 out of scope。

---

## 8. 要學懂的技術清單

| 主題 | 為何 |
|------|------|
| 同源政策 / CORS | 為何 200 仍失敗 |
| fetch vs `<img>` 載圖 | Flutter Web 走哪條 |
| 反向代理 / 圖片 proxy | 為何同域 magically 有效 |
| SSRF allowlist | proxy 必須限制 host |
| CDN 尺寸（l/c/m/s/g） | 糊 ≠ 載入失敗 |
| 靜態 server vs 動態路由 | http.server 沒有 `/proxy` |
| 可觀測性 | process / Network / Console 三角驗證 |

---

## 9. 正確啟動（驗收）

```bat
cd C:\todo\acg_todo
flutter build web --release
python proxy_server.py
```

- 瀏覽器：`http://127.0.0.1:8080`  
- 清 Service Worker + hard reload  
- Network：`/proxy?url=https%3A%2F%2Flain.bgm.tv%2Fpic%2Fcover%2Fl%2F...` → **200**  
- **不要** `python -m http.server 8080`  
- **不要**雙擊 `flutter.js`（會 Windows Script Host，與海報無關）

---

## 10. 關鍵檔案

| 檔案 | 角色 |
|------|------|
| `proxy_server.py` | 靜態 + `/proxy` |
| `lib/core/utils/poster_url.dart` | normalize / large / toProxyUrl |
| `lib/presentation/widgets/poster_image_widget.dart` | Web proxy 路徑；IO 直連 |
| `lib/data/repositories/bangumi/bangumi_search_result.dart` | images **large** 優先 |
| `lib/data/local/hive_cache.dart` | 啟動 repair poster URL |
| `HANDOFF.md` | 現況與命令以本檔 + HANDOFF 為準 |
| `log 6.0 / 7.0 / 8.0 .txt` | CORS / corsproxy 403 / 錯 server 404 |

---

## 11. 給下一任的三句話

1. **Bangumi 無圖先看 Network status 與 8080 是誰在聽，不要先換 widget。**  
2. **Flutter Web 載 lain = 要同域 proxy；不要賭 strategy / public proxy。**  
3. **test 綠不是有圖；有圖才算修完。**

---

*本 RETRO 由海報修復全程複盤整理，供 session 交接與避免重蹈覆轍。*
