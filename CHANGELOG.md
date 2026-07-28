# Changelog

## 1.1.0 — 2026-07-28

Post-1.0 milestone (`f242832` → `d19bfa4`; ~137 files, +23.9k/−3.6k).
Product direction settled: **Flutter Web first, paper light theme, local-first
SQLite disk library** — items do not go to any cloud.

### Features
- Paper light UI (`AppTheme.dark` aliases light); Noto TC typography
- Rail/drawer shell; routes: `/`, `/library`, `/collection`, `/settings`, fullscreen detail/search/stats
- Local SQLite library via `python proxy_server.py` (items/folders/goals/notifications on disk,
  `data/library.db`), Hive fallback with `StorageModeBanner` + one-time Hive→disk migration
- Immersive home hero (2:3, arrows / swipe / keyboard browse) + today-goal pill + 「接下來」
  continue strip with stale/deadline-risk badges + poster gacha dialog (no pinTier writes)
- Densified item detail (≥900 wide split, narrow stack), stats goals page, collection folder grid
- Library poster wall: densities, asc/desc sort, poster fit cover/contain, `/` `Esc` `Ctrl+A` keys
- Bangumi collection import + batch add; Bangumi token disk opt-in (`settings.bangumi_auth`)
- Metadata source adapters (`SourceRegistry` / `SourceCandidate`) + `SearchFacade`;
  `ItemsNotifier` incremental patch
- JSON backup with `last_backup_at` stamp; web hard reload (SW/cache clear)
- Cloudflare Pages deploy path: static + `functions/proxy.js` (bgm.tv-whitelisted image proxy),
  see `docs/deploy-cloudflare.md`

### Fixes
- Track `*token_store.dart` sources previously swallowed by the credential-ignore glob

### Known limits
- No multi-device cloud sync (public Pages build uses browser Hive — export backups)
- Supabase/FCM remain optional shells, undeployed

## 1.0.0 — 2026-07-10

First formal baseline (`git tag v1.0.0`, `pubspec` `1.0.0+1`).

### Features
- Bangumi + AniList search/add; manual entry; poster wall (Web CORS proxy)
- Progress, deadlines, reminders, folders (incl. system「已完成」)
- Multi-period goals (day / rolling / month / year)
- Home: type/folder/tag filters, sort modes, multi-select delete
- Personal `userScore` (0–10 step 0.1); free tags; item editor
- Site score (BGM/AniList) read-only
- Local Hive; optional Supabase/Firebase init only

### Known limits
- Sort drag only in **手動** + folder/uncategorized view
- Auto sort on「全部」uses flat poster wall
- No cloud sync for items; FCM/Edge not deployed
