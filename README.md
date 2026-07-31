# ACG To-Do (Lab Sandbox)

**Languages:** [English](README.md) · [中文](README.zh-CN.md)

Cross-platform backlog tracker for **Anime / Manga / Light Novels / Games**.  
Search Bangumi & AniList, track progress and deadlines, pins & folders, multi-theme UI, bookshelf views, Cover Flow hero, and other experimental surfaces.

| | |
|--|--|
| **Live site** | **[https://acgtodo.com](https://acgtodo.com)** · [www](https://www.acgtodo.com) |
| **Version** | v1.1.0+2 (see `acg_todo/pubspec.yaml`, `CHANGELOG.md`) |
| **GitHub** | [pxxpkm/acg-todo-sandbox](https://github.com/pxxpkm/acg-todo-sandbox) |
| **Role** | **Lab / experimental** — UI experiments welcome; **not** the sole production source of truth |

> If a formal product lives in another repo (e.g. `aime-to-do-List`), it is **independent** of this sandbox. This repository **does not** ship your personal `library.db` (library data stays on your machine only).

### Live demo (Cloudflare Pages)

Open **[acgtodo.com](https://acgtodo.com)** for the hosted Flutter Web build (i18n: system / 繁中 / English).

| Note | Detail |
|------|--------|
| Storage on the public site | **Browser Hive / IndexedDB** (no shared cloud library) |
| Disk SQLite library | Run locally with `proxy_server.py` — see [Clone & run](#clone--run) |
| Deploy notes | `acg_todo/docs/deploy-cloudflare.md` |

---

## Contents

1. [Features](#features)
2. [Tech stack](#tech-stack)
3. [Quick Flutter deploy](#quick-flutter-deploy) ← **start here**
4. [Prerequisites checklist](#prerequisites-checklist)
5. [Clone & run](#clone--run)
6. [Day-to-day use](#day-to-day-use)
7. [Storage modes](#storage-modes)
8. [Project layout](#project-layout)
9. [Tests](#tests)
10. [FAQ](#faq)
11. [License & privacy](#license--privacy)

---

## Features

- **Library:** poster wall / **bookshelf** (spine-upright or face-forward “book bricks”), multi-select, sort, folders  
- **Home:** Cover Flow hero, “Up next” strip, daily goals, poster gacha (fun only)  
- **Progress:** +1, deadlines & reminders, pin tiers (watching / priority)  
- **Add media:** Bangumi (primary) + AniList (secondary); manual entry always available  
- **Themes:** 6 packs (Paper / Night / Ink / Sakura / Mori / Dune), system or manual  
- **Fun mode** (toggleable): +1 hit FX / COMBO, home particles, etc.  
- **Backup:** JSON export / import (in Settings)

---

## Tech stack

| Layer | Technology |
|-------|------------|
| Client | **Flutter 3.x** (Dart), **Web-first**; Android/iOS folders exist; desktop native targets not scaffolded |
| State | **Riverpod** (`Notifier` / codegen) |
| Routing | **go_router** |
| Library (preferred) | **SQLite** via `proxy_server.py` + `data/library.db` |
| Fallback store | **Hive** (browser IndexedDB when proxy probe fails) |
| Settings / goals | `GoalSettingsStore` (Hive or server settings bundle) |
| External APIs | **Bangumi** REST, **AniList** GraphQL |
| UI | Theme facade (`AppColors` + 6 packs), fl_chart, confetti, google_fonts |
| Models | freezed, json_serializable |
| Local server | **Python 3** stdlib HTTP + SQLite (static web + REST API + image CORS proxy) |
| Optional cloud shell | Supabase / Firebase packages present; **items are not written to cloud** unless you wire env yourself |

**Do not** use bare `python -m http.server` as your “real” local host — you lose the API and Bangumi image proxy (CORS pain).

---

## Quick Flutter deploy

Two steps: **① install Flutter once** → **② clone and run this app**.

### ① Install Flutter quickly

#### Windows

1. Download the SDK: [Install Flutter on Windows](https://docs.flutter.dev/get-started/install/windows)  
2. Extract e.g. to `C:\flutter` (**no spaces** in the path)  
3. Add `C:\flutter\bin` to your system **PATH**  
4. Open a **new** PowerShell / terminal:

```powershell
flutter doctor
flutter config --enable-web
```

Follow `flutter doctor` (for **Web** you typically need **Git** and **Chrome**; Android Studio is optional).

#### macOS

```bash
# With Homebrew:
brew install --cask flutter
# Or official zip: https://docs.flutter.dev/get-started/install/macos

flutter doctor
flutter config --enable-web
```

#### Linux

```bash
# Official guide: https://docs.flutter.dev/get-started/install/linux
# Extract, add flutter/bin to PATH, install listed system deps
flutter doctor
flutter config --enable-web
```

#### Verify tools

```bash
git --version
flutter --version          # Flutter 3.x; match pubspec SDK
python3 --version          # On Windows often: python --version
```

Also install **Python 3.10+** (local SQLite + static files + image proxy):

- Windows / general: [python.org](https://www.python.org/downloads/)  
- macOS: `brew install python` (optional)  
- Linux: distro package manager (`python3`)

### ② Run this project as fast as possible

```bash
git clone https://github.com/pxxpkm/acg-todo-sandbox.git
cd acg-todo-sandbox/acg_todo

flutter pub get
flutter build web --release
python proxy_server.py
# or: python3 proxy_server.py --port 8090
```

Open in a browser (**same port**):

| Command | URL |
|---------|-----|
| Default `python proxy_server.py` | http://127.0.0.1:8080 |
| `python proxy_server.py --port 8090` | http://127.0.0.1:8090 |

Health check: http://127.0.0.1:8080/api/health (match your port)  
Expect JSON: `ok: true`, local `dbPath`, item counts, etc.

**One-liner mental model:**

```text
Install Flutter + Python → clone → flutter pub get → flutter build web → python proxy_server.py → open 127.0.0.1:<port>
```

### After code changes

```bash
cd acg-todo-sandbox/acg_todo
flutter build web --release
# Restart proxy, or in-app: Settings → hard reload (clears Service Worker / old JS)
```

### Quick-deploy pitfalls

| Issue | Fix |
|-------|-----|
| `flutter` not found | PATH not active → new terminal; ensure `flutter/bin` is on PATH |
| Broken posters / CORS / empty lib | Always use **proxy_server**; not bare `http.server`; not random-port `flutter run` as the real library |
| First `build web` is slow | Normal; later builds are faster |
| UI-only smoke test | `flutter run -d chrome` (often Hive; clearing site data can wipe the library) |
| Windows second launch | After a prior build, double-click `start_acg_todo.bat` (**:8090**); `stop_acg_todo.bat` stops the server |

### Not required (Web-only)

- No Supabase / Firebase account  
- No Android SDK / Xcode  
- No Node.js  

---

## Prerequisites checklist

### Required

| Tool | Role | Download |
|------|------|----------|
| **Git** | `git clone` | [git-scm.com](https://git-scm.com/) |
| **Flutter 3.x** (Dart) | Build web | [Flutter install](https://docs.flutter.dev/get-started/install) |
| **Python 3.10+** | `proxy_server.py` | [python.org](https://www.python.org/downloads/) |

### Nice to have

| Tool | Role |
|------|------|
| **Chrome / Edge / Firefox** | Open the local app |
| **VS Code / Android Studio** | Edit Dart (optional) |
| **GitHub CLI (`gh`)** | Maintainers only (optional) |

### OS notes

| OS | Notes |
|----|--------|
| **Windows** | Command may be `python`; sandbox bat defaults to **8090** |
| **macOS** | Homebrew for git/python; Flutter per official docs |
| **Linux** | Install Flutter’s listed system dependencies |

---

## Clone & run

If Flutter and Python are already installed:

```bash
# 1) Clone
git clone https://github.com/pxxpkm/acg-todo-sandbox.git
cd acg-todo-sandbox/acg_todo

# 2) Dart deps
flutter pub get

# 3) Build web (output: build/web)
flutter build web --release

# 4) Local server (static + SQLite API + image proxy)
python proxy_server.py
# or: python3 proxy_server.py --port 8090

# 5) Browser only:
#    http://127.0.0.1:8080
#    or your --port
```

### Windows one-click (optional)

After `flutter build web` at least once:

1. Double-click `acg_todo/start_acg_todo.bat` → server on **8090** + open browser  
2. `stop_acg_todo.bat` → stop server  

First time still needs `flutter pub get` + `flutter build web`.

---

## Day-to-day use

### After UI / Dart changes

```bash
cd acg-todo-sandbox/acg_todo
flutter build web --release
# Restart proxy, or Settings → hard reload
```

Service Worker can pin old JS; **hard reload** beats a normal refresh.

### Update source

```bash
cd acg-todo-sandbox
git pull
cd acg_todo
flutter pub get
flutter build web --release
# Restart proxy_server.py
```

### Not recommended as the “real” library

```bash
flutter run -d chrome   # random port → often Hive; easy to lose data
```

For an on-disk **SQLite** library, always use **build web + proxy_server** on the same origin.

---

## Storage modes

| Mode | When | Where data lives |
|------|------|------------------|
| **Server (SQLite)** | Same-origin `/api/health` OK (proxy running) | `acg_todo/data/library.db` (**not in git**) |
| **Hive** | Probe fails (no proxy / wrong port), or **public site** ([acgtodo.com](https://acgtodo.com)) | Browser IndexedDB; clearing site data wipes it |

- Repo only has `data/.gitkeep` — **after clone the DB is empty**; add titles via search or import a backup JSON.  
- New machine = new clone; use in-app **export backup** to move your library.

---

## Project layout

```text
acg-todo-sandbox/
├── README.md                 # English (this file)
├── README.zh-CN.md           # 中文
├── AGENTS.md                 # Dev / agent conventions
├── HANDOFF.md                # Lab session notes
├── CHANGELOG.md
└── acg_todo/                 # Flutter app root
    ├── lib/
    │   ├── main.dart
    │   ├── core/             # theme, router, web notification stubs…
    │   ├── data/             # repositories, metadata adapters, local store
    │   ├── domain/           # entities, services
    │   └── presentation/     # pages, providers, widgets (bookshelf, Cover Flow…)
    ├── server/               # Python SQLite API
    ├── proxy_server.py       # static web + API + image proxy
    ├── data/                 # library.db (local, gitignored)
    ├── web/
    ├── test/
    ├── start_acg_todo.bat    # Windows sandbox :8090
    └── stop_acg_todo.bat
```

---

## Tests

```bash
cd acg_todo
flutter test
flutter analyze
```

---

## FAQ

**Q: Broken posters / CORS?**  
A: Always open the app via `proxy_server.py`, not a bare static server.

**Q: Library disappeared?**  
A: Wrong port, or Hive mode then site data cleared. Check `/api/health` → `dbPath`.

**Q: Native Mac / Linux desktop app?**  
A: **Web-first** today; no `macos/` or `linux/` targets. On Mac/Linux use a browser with the flow above. Android/iOS folders exist but need local SDKs; not the default path.

**Q: Relation to “production”?**  
A: This is a **public lab sandbox**. Features may lead or diverge from any formal product; no merge guarantee.

**Q: Port in use?**  
```bash
python proxy_server.py --port 8090
```

---

## License & privacy

- **License:** [Apache License 2.0](LICENSE) — see also [NOTICE](NOTICE).  
- **Your code in this repo** may be used under Apache-2.0 (including commercial use, with attribution).  
- **Dependencies** (Flutter packages, SDK, fonts, etc.) keep **their own** licenses; this grant does not re-license them.  
- **Bangumi / AniList** (and similar APIs) are governed by **their terms of service**, not Apache-2.0.  
- **Do not** commit `.env`, `library.db`, or token credential files.  
- Commit author metadata is whatever appears in git history.

---

## Quick command card

```bash
# First time (after Flutter is installed — see Quick Flutter deploy)
git clone https://github.com/pxxpkm/acg-todo-sandbox.git
cd acg-todo-sandbox/acg_todo
flutter pub get && flutter build web --release
python proxy_server.py          # or python3 / --port 8090
# Browser → http://127.0.0.1:8080
```

```bash
# Flutter SDK only (any OS)
flutter doctor
flutter config --enable-web
```

Have fun. Issues / PRs welcome (lab project — response time not guaranteed).

**中文說明 → [README.zh-CN.md](README.zh-CN.md)**
