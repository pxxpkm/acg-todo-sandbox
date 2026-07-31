# ACG To-Do（實驗沙盒）

**語言：** [English](README.md) · [中文](README.zh-CN.md)

跨平台 ACG 進度追蹤：**動畫 / 漫畫 / 輕小說 / 遊戲**。  
用 Bangumi／AniList 搜尋加入作品、記進度與限期、釘選與資料夾、多主題與書櫃／Cover Flow 等實驗 UI。

| | |
|--|--|
| **線上網站** | **[https://acgtodo.com](https://acgtodo.com)** · [www](https://www.acgtodo.com) |
| **版本** | v1.1.0+2（見 `acg_todo/pubspec.yaml`、`CHANGELOG.md`） |
| **GitHub** | [pxxpkm/acg-todo-sandbox](https://github.com/pxxpkm/acg-todo-sandbox) |
| **定位** | **Lab / 實驗版** — 可大膽試 UI；**不是**正式產品線的唯一真相源 |

> 正式產品若另有 repo（例如 `aime-to-do-List`），與本沙盒 **獨立**。本倉庫 **不包含** 你的個人 `library.db`（作品庫只存在本機）。

### 線上體驗（Cloudflare Pages）

直接開啟 **[acgtodo.com](https://acgtodo.com)** 使用已部署的 Flutter Web（介面：跟隨系統 / 繁中 / English）。

| 說明 | 細節 |
|------|------|
| 公開站儲存 | **瀏覽器 Hive / IndexedDB**（不是多人共用雲端庫） |
| 本機磁碟庫 SQLite | 用 `proxy_server.py` 本機跑 — 見 [一鍵開始](#一鍵開始git-clone) |
| 部署說明 | `acg_todo/docs/deploy-cloudflare.md` |

---

## 目錄

1. [功能概覽](#功能概覽)
2. [技術棧](#技術棧)
3. [快速部署 Flutter](#快速部署-flutter) ← **新手從這裡開始**
4. [部署前要安裝什麼](#部署前要安裝什麼)
5. [一鍵開始：git clone](#一鍵開始git-clone)
6. [日常使用](#日常使用)
7. [儲存模式說明](#儲存模式說明)
8. [專案結構](#專案結構)
9. [測試](#測試)
10. [常見問題](#常見問題)
11. [授權與隱私](#授權與隱私)

---

## 功能概覽

- **作品庫**：海報牆 / **書櫃**（書脊立排、封面立體磚）、多選、排序、資料夾
- **主頁**：Cover Flow 主視覺、接下來清單、日目標、抽海報（純趣味）
- **進度**：+1、限期與提醒、釘選（正在追 / 優先追）
- **搜尋加入**：Bangumi（主）+ AniList（次）；可手動建檔
- **主題**：6 套（紙 / 夜 / 墨 / 櫻 / 森 / 砂），跟系統或手動
- **趣味模式**（可關）：+1 打擊感／COMBO、主頁粒子等
- **備份**：JSON 匯出／匯入（設定內）

---

## 技術棧

| 層級 | 技術 |
|------|------|
| 客戶端 | **Flutter 3.x**（Dart），**Web 優先**；repo 含 Android／iOS 工程，桌面 native 未建 |
| 狀態 | **Riverpod**（`Notifier` / codegen） |
| 路由 | **go_router** |
| 本機庫（建議） | **SQLite**（`proxy_server.py` + `data/library.db`） |
| 後備庫 | **Hive**（瀏覽器 IndexedDB；無 proxy 時） |
| 設定／目標 | `GoalSettingsStore`（Hive 或 server settings bundle） |
| 外部 API | **Bangumi** REST、**AniList** GraphQL |
| UI | 自訂主題 facade（`AppColors` + 6 packs）、fl_chart、confetti、google_fonts |
| 模型／序列化 | freezed、json_serializable |
| 本機伺服 | **Python 3** 標準庫 HTTP server + SQLite（海報 CORS proxy + REST API） |
| 可選雲端殼 | Supabase／Firebase 套件有引用，**items 不寫雲**；需 env 才啟用 |

**不要**用純 `python -m http.server` 當正式本機服——缺 API 與 Bangumi 圖 proxy，海報易 CORS 失敗。

---

## 快速部署 Flutter

分兩步：**① 裝好 Flutter（一次）** → **② clone 並跑起本 App**。

### ① 最快裝好 Flutter

#### Windows

1. 下載 SDK： [Install Flutter on Windows](https://docs.flutter.dev/get-started/install/windows)  
2. 解壓到例如 `C:\flutter`（路徑**不要有空格**）  
3. 將 `C:\flutter\bin` 加入系統 **PATH**  
4. **新開** PowerShell / 終端：

```powershell
flutter doctor
flutter config --enable-web
```

按 `flutter doctor` 提示補齊（跑 **Web** 通常需要 **Git**、**Chrome**；不必一定裝 Android Studio）。

#### macOS

```bash
# 有 Homebrew：
brew install --cask flutter
# 或官方 zip：https://docs.flutter.dev/get-started/install/macos

flutter doctor
flutter config --enable-web
```

#### Linux

```bash
# 官方說明：https://docs.flutter.dev/get-started/install/linux
# 解壓後把 flutter/bin 加入 PATH，並安裝官方列出的依賴
flutter doctor
flutter config --enable-web
```

#### 確認環境

```bash
git --version
flutter --version          # 建議 Flutter 3.x，與 pubspec SDK 相容
python3 --version          # Windows 可能是：python --version
```

同時安裝 **Python 3.10+**（跑本機 SQLite + 靜態檔 + 圖 proxy）：

- Windows / 通用：[python.org](https://www.python.org/downloads/)  
- macOS：`brew install python`（可選）  
- Linux：發行版套件管理器（`python3`）

### ② 最快跑起本專案

```bash
git clone https://github.com/pxxpkm/acg-todo-sandbox.git
cd acg-todo-sandbox/acg_todo

flutter pub get
flutter build web --release
python proxy_server.py
# 或：python3 proxy_server.py --port 8090
```

瀏覽器開啟（**同一埠**）：

| 命令 | 網址 |
|------|------|
| 預設 `python proxy_server.py` | http://127.0.0.1:8080 |
| `python proxy_server.py --port 8090` | http://127.0.0.1:8090 |

健康檢查：http://127.0.0.1:8080/api/health（埠號跟你啟動時一致）  
應回 JSON：`ok: true`、本機 `dbPath`、作品數量等。

**一句流程：**

```text
裝 Flutter + Python → clone → flutter pub get → flutter build web → python proxy_server.py → 開 127.0.0.1:埠
```

### 改完碼之後

```bash
cd acg-todo-sandbox/acg_todo
flutter build web --release
# 重啟 proxy，或 App 內：設定 → 強制重新載入（清 Service Worker 舊 JS）
```

### 快速部署常見坑

| 問題 | 處理 |
|------|------|
| `flutter` 不是命令 | PATH 未生效 → 重開終端；確認 `flutter/bin` 已加入 PATH |
| 海報 CORS／空白庫 | 必須用 **proxy_server**；勿裸 `python -m http.server`；勿用隨機埠 `flutter run` 當正式庫 |
| 第一次 `build web` 很慢 | 正常；之後會快很多 |
| 只想最快看 UI、不在乎庫 | `flutter run -d chrome`（常落到 Hive，清站可能掉資料） |
| Windows 第二次起動 | 已 build 過可雙擊 `start_acg_todo.bat`（**:8090**）；`stop_acg_todo.bat` 停 server |

### 不需要（只跑 Web 時）

- 不必 Supabase／Firebase 帳號  
- 不必 Android SDK／Xcode  
- 不必 Node.js  

---

## 部署前要安裝什麼

與上一節對應，清單如下：

### 必備

| 工具 | 用途 | 下載 |
|------|------|------|
| **Git** | `git clone` | [git-scm.com](https://git-scm.com/) |
| **Flutter 3.x**（含 Dart） | 編譯 Web | [flutter.dev 安裝指南](https://docs.flutter.dev/get-started/install) |
| **Python 3.10+** | `proxy_server.py` | [python.org](https://www.python.org/downloads/) |

### 建議（開發／除錯）

| 工具 | 用途 |
|------|------|
| **Chrome / Edge / Firefox** | 開本機頁面 |
| **VS Code / Android Studio** | 編輯 Dart（可選） |
| **GitHub CLI (`gh`)** | 維護者推送用（可選） |

### 各 OS 備註

| OS | 備註 |
|----|------|
| **Windows** | 命令可能是 `python`；沙盒 bat 預設 **8090** |
| **macOS** | Homebrew 可裝 git／python；Flutter 跟官方 |
| **Linux** | 裝齊 Flutter 文件列出的系統依賴 |

---

## 一鍵開始：git clone

若已裝好 Flutter 與 Python，在**任意目錄**執行：

```bash
# 1) 下載源碼
git clone https://github.com/pxxpkm/acg-todo-sandbox.git
cd acg-todo-sandbox/acg_todo

# 2) 安裝 Dart 依賴
flutter pub get

# 3) 編譯 Web 前端（產物在 build/web）
flutter build web --release

# 4) 啟動本機伺服（靜態檔 + SQLite API + 海報 proxy）
python proxy_server.py
# 或：python3 proxy_server.py --port 8090

# 5) 瀏覽器只開：
#    http://127.0.0.1:8080
#    或你指定的 --port
```

### Windows 沙盒一鍵（可選）

若已 `flutter build web` 過：

1. 雙擊 `acg_todo/start_acg_todo.bat` → 預設 **8090** 起 server 並開瀏覽器  
2. `stop_acg_todo.bat` → 停 server  

首次仍須先完成 `flutter pub get` + `flutter build web`。

---

## 日常使用

### 改了 UI / Dart 之後

```bash
cd acg-todo-sandbox/acg_todo
flutter build web --release
# 重啟 proxy，或保留 server 後在 App：設定 → 強制重新載入
```

Service Worker 可能鎖舊 JS；**強制重新載入**比普通 F5 可靠。

### 更新源碼

```bash
cd acg-todo-sandbox
git pull
cd acg_todo
flutter pub get
flutter build web --release
# 重啟 proxy_server.py
```

### 不建議當「正式庫」的跑法

```bash
flutter run -d chrome   # 隨機埠 → 常落到 Hive，清站可能掉資料
```

需要**磁碟上的 SQLite 庫**時，永遠用 **build web + proxy_server** 同一 origin。

---

## 儲存模式說明

| 模式 | 何時 | 資料在哪 |
|------|------|----------|
| **Server（SQLite）** | 同源 `/api/health` 成功（proxy 開著） | `acg_todo/data/library.db`（**不進 git**） |
| **Hive** | probe 失敗（無 proxy / 錯埠），或 **公開站**（[acgtodo.com](https://acgtodo.com)） | 瀏覽器 IndexedDB；清網站資料會沒 |

- 倉庫內只有 `data/.gitkeep`，**clone 後庫是空的**，要自己搜尋加入或匯入備份 JSON。  
- 換電腦 = 另一次 clone；請用 App 內 **匯出備份** 搬作品。

---

## 專案結構

```text
acg-todo-sandbox/
├── README.md                 # English
├── README.zh-CN.md           # 中文（本文件）
├── AGENTS.md                 # 開發／Agent 約定
├── HANDOFF.md                # 實驗進度交接（可很細）
├── CHANGELOG.md
└── acg_todo/                 # Flutter 應用根目錄
    ├── lib/
    │   ├── main.dart
    │   ├── core/             # 主題、路由、通知 web stub…
    │   ├── data/             # repositories、metadata adapters、local store
    │   ├── domain/           # entities、services
    │   └── presentation/     # pages、providers、widgets（書櫃、Cover Flow…）
    ├── server/               # Python SQLite API
    ├── proxy_server.py       # 靜態 web + API + 圖 proxy
    ├── data/                 # library.db（本機，gitignore）
    ├── web/
    ├── test/
    ├── start_acg_todo.bat    # Windows 沙盒 :8090
    └── stop_acg_todo.bat
```

---

## 測試

```bash
cd acg_todo
flutter test
flutter analyze
```

---

## 常見問題

**Q: 海報裂圖／CORS？**  
A: 必須經 `proxy_server.py` 開 App，勿用裸靜態 server。

**Q: 作品全沒了？**  
A: 可能開錯埠、或落了 Hive 又清了站。確認 `/api/health` 的 `dbPath` 是否預期檔案。

**Q: 能裝成 Mac／Linux 桌面 App？**  
A: 目前 **Web 優先**；repo **沒有** `macos/`、`linux/` 原生 target。Mac／Linux 上請用瀏覽器跑上述流程。Android／iOS 目錄存在，需本機 SDK 另 build，非預設交付路徑。

**Q: 和正式版關係？**  
A: 本 repo 是 **公開實驗沙盒**；功能與 UI 可能比正式超前或更花，不保證合併回正式產品。

**Q: 埠被佔？**  
```bash
python proxy_server.py --port 8090
```

---

## 授權與隱私

- **授權：** [Apache License 2.0](LICENSE)（另見 [NOTICE](NOTICE)）。  
- **本倉庫你的程式碼**可在 Apache-2.0 下使用（含商用，須保留聲明）。  
- **依賴庫**（Flutter 套件、SDK、字型等）各自保留**原授權**；本授權**不**改寫第三方授權。  
- **Bangumi／AniList** 等 API 受**其服務條款**約束，**不**屬 Apache-2.0 授權範圍。  
- **不要**把含個人 token 的 `.env`、`library.db`、token 檔 commit 上去。  
- Git 歷史中的 commit 作者資訊以各 commit 為準。

---

## 快速指令卡片

```bash
# 首次：裝好 Flutter 後（見「快速部署 Flutter」）
git clone https://github.com/pxxpkm/acg-todo-sandbox.git
cd acg-todo-sandbox/acg_todo
flutter pub get && flutter build web --release
python proxy_server.py          # 或 python3 / --port 8090
# 瀏覽器 → http://127.0.0.1:8080
```

```bash
# 僅裝 Flutter SDK（各 OS 通則）
flutter doctor
flutter config --enable-web
```

祝玩得開心。Issue／PR 歡迎（實驗項目，回覆節奏不保證）。

**English → [README.md](README.md)**
