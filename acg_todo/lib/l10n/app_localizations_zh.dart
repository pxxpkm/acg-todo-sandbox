// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'ACG To-Do';

  @override
  String get navHome => '主頁';

  @override
  String get navLibrary => '媒體庫';

  @override
  String get navCollection => '收藏';

  @override
  String get navSettings => '設定';

  @override
  String get upNext => '接下來';

  @override
  String get openLibrary => '打開媒體庫';

  @override
  String get library => '媒體庫';

  @override
  String get noInProgress => '沒有進行中的作品 · 去媒體庫逛逛';

  @override
  String watchingCount(int count) {
    return '正在追 $count';
  }

  @override
  String priorityCount(int count) {
    return '優先 $count';
  }

  @override
  String selectedCount(int count) {
    return '已選 $count';
  }

  @override
  String get addToShelf => '加入架上';

  @override
  String get cancel => '取消';

  @override
  String get delete => '刪除';

  @override
  String get save => '儲存';

  @override
  String get close => '關閉';

  @override
  String get more => '更多';

  @override
  String get clear => '清除';

  @override
  String get confirm => '確認';

  @override
  String get searchOnShelfHint => '搜尋架上作品…';

  @override
  String searchResultCount(String query, int count) {
    return '搜尋「$query」· $count 筆';
  }

  @override
  String noMatchForQuery(String query) {
    return '沒有符合「$query」的作品';
  }

  @override
  String get tryOtherKeywords => '試試其他關鍵字，或清除篩選';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String get goAdd => '去新增';

  @override
  String get folderEmptyTitle => '這個架子還是空的';

  @override
  String get libraryEmptyTitle => '架上還沒有作品';

  @override
  String get folderEmptyHint => '把作品拖進資料夾，或用 ⋮ 移入';

  @override
  String get libraryEmptyHint => '搜尋後放上第一張海報';

  @override
  String get goSearchAdd => '去搜尋新增';

  @override
  String coverFlowLabel(int current, int total) {
    return 'Cover Flow  ·  $current/$total';
  }

  @override
  String get todaysHero => '今日主視覺';

  @override
  String get posterGacha => '抽海報';

  @override
  String get open => '開啟';

  @override
  String get pinHero => '固定';

  @override
  String get heroPinned => '已固定';

  @override
  String get plusOne => '+1';

  @override
  String get prevPoster => '上一張海報';

  @override
  String get nextPoster => '下一張海報';

  @override
  String get language => '語言';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get languageZh => '繁體中文';

  @override
  String get languageEn => 'English';

  @override
  String get languageSubtitle => '預設跟隨系統語言（中文→繁中，其他→英文）';

  @override
  String get sectionAppearance => '外觀';

  @override
  String get switchToWall => '切換海報牆';

  @override
  String get switchToBookshelf => '切換書櫃';

  @override
  String get shelfStyleSpine => '書脊書櫃 · 撳轉封面磚';

  @override
  String get shelfStyleFace => '封面書櫃 · 撳轉書脊排';

  @override
  String get heroEmptyHint => '加入作品後，這裡會成為今日主視覺';

  @override
  String get searchAndAdd => '搜尋並加入';

  @override
  String get viewAll => '看全部';

  @override
  String get sectionStorage => '儲存位置';

  @override
  String get sectionBangumi => 'Bangumi 帳號';

  @override
  String get sectionGoals => '進度目標';

  @override
  String get sectionTheme => '主題';

  @override
  String get sectionHomeLook => '主頁外觀';

  @override
  String get sectionSearch => '搜尋';

  @override
  String get sectionNotifications => '通知設定';

  @override
  String get sectionData => '資料';

  @override
  String get sectionAbout => '關於';

  @override
  String bangumiLinked(String username) {
    return '已連結：$username';
  }

  @override
  String get bangumiTapUnlink => '點擊取消連結';

  @override
  String get tokenSaveToDisk => 'Token 存到磁碟庫';

  @override
  String get tokenPersistOn => '已寫入 library.db 設定（清瀏覽器仍保留）';

  @override
  String get tokenPersistOff => '預設只在瀏覽器；開啟後一併寫入磁碟（opt-in）';

  @override
  String get tokenSavedToDisk => '已將 Token 存到磁碟庫';

  @override
  String get tokenBrowserOnly => '已改回僅瀏覽器儲存';

  @override
  String get importBangumiCollection => '匯入我的收藏列表';

  @override
  String get importBangumiCollectionHint => '從 Bangumi 匯入你的想看/在看/看過';

  @override
  String get bangumiTokenLabel => 'Bangumi Token';

  @override
  String get bangumiTokenHint => '貼上您的 Access Token';

  @override
  String get verifyAndLink => '驗證並連結';

  @override
  String get bangumiTokenHelp => 'Token 可在 bgm.tv 設定頁取得';

  @override
  String get goalToday => '今日目標';

  @override
  String goalRolling(int days) {
    return '近 $days 日目標';
  }

  @override
  String get goalMonth => '本月目標';

  @override
  String get goalYear => '今年目標';

  @override
  String get daysLabel => '天數';

  @override
  String get themeFollowSystem => '跟系統淺／深';

  @override
  String themeSystemDetail(String light, String dark) {
    return '日間用 $light · 夜間用 $dark';
  }

  @override
  String get themeManualHint => '撳下面任何主題會即刻套用';

  @override
  String get themeDayPacks => '日間主題';

  @override
  String get themeNightPacks => '夜間主題';

  @override
  String themeShowingNow(String label) {
    return '目前顯示：$label（由系統淺／深決定）';
  }

  @override
  String get posterSize => '媒體庫海報大小';

  @override
  String get densityGallery => '畫廊';

  @override
  String get densityStandard => '標準';

  @override
  String get densityCompact => '緊湊';

  @override
  String get posterCrop => '媒體庫海報裁切';

  @override
  String get fitCover => '填滿裁切';

  @override
  String get fitContain => '完整顯示';

  @override
  String get posterFitHint => '僅影響媒體庫海報牆。主頁大海報 / 抽海報維持填滿。';

  @override
  String get homeHeroSetting => '主頁大海報';

  @override
  String get heroModeDaily => '每日';

  @override
  String get heroModePinned => '固定';

  @override
  String get heroModeOff => '關閉';

  @override
  String get heroModeHint => '固定：主頁海報「固定」鈕或抽海報「設為主頁海報」。箭嘴/滑動只瀏覽，不改釘選。';

  @override
  String get funMode => '趣味模式';

  @override
  String get funModeHint => '總開關：+1 打擊感 / COMBO / 主頁粒子。關閉後 +1 只留輕提示';

  @override
  String get funParticles => '趣味粒子';

  @override
  String get funParticlesOn => '主頁海報輕微粒子（櫻花／星塵）；系統「減少動效」會強制關閉';

  @override
  String get funParticlesNeedFun => '需先開啟「趣味模式」';

  @override
  String get searchT2s => 'Bangumi 搜尋繁轉簡';

  @override
  String get searchT2sHint => '繁體關鍵字自動轉簡體再搜尋';

  @override
  String get titleS2t => '標題簡轉繁';

  @override
  String get titleS2tHint => '新增與顯示時把簡體標題轉成繁體';

  @override
  String get migrateHiveToServer => '上傳瀏覽器資料到磁碟庫';

  @override
  String migrateHiveDetail(int items, int folders) {
    return 'Hive 作品 $items · 資料夾 $folders → library.db';
  }

  @override
  String get migrateHiveEmpty => '瀏覽器無作品可遷移';

  @override
  String get exportBackup => '匯出備份';

  @override
  String get importBackup => '匯入備份';

  @override
  String get importBackupHint => '合併另一個網址的庫，或還原 JSON';

  @override
  String get clearLocalItems => '清除本機作品';

  @override
  String get clearLocalItemsServerHint => '刪除磁碟庫中的全部作品（資料夾保留）';

  @override
  String get clearLocalItemsHiveHint => '刪除瀏覽器內全部作品（資料夾保留）';

  @override
  String get clearLocalItemsTitle => '清除本機作品？';

  @override
  String get clearLocalItemsServerBody =>
      '將刪除磁碟庫（SQLite）中的全部作品，無法復原。建議先「匯出備份」。';

  @override
  String get clearLocalItemsHiveBody => '將刪除這個瀏覽器網址下的全部作品，無法復原。建議先「匯出備份」。';

  @override
  String get clearedLocalItems => '已清除本機作品';

  @override
  String get dataSources => '資料來源';

  @override
  String get dataSourcesValue => 'AniList / Bangumi';

  @override
  String get openSource => '開源專案';

  @override
  String get openSourceHint => 'GitHub · Apache-2.0 · pxxpkm/acg-todo-sandbox';

  @override
  String get openSourceLinkLabel => '在 GitHub 查看';

  @override
  String get version => '版本';

  @override
  String get hardReload => '強制重新載入';

  @override
  String get hardReloadHint => '清除 Service Worker / 快取後重整（改 UI 後若仍見舊版）';

  @override
  String get hardReloadTitle => '強制重新載入？';

  @override
  String get hardReloadBody =>
      '會取消註冊 Service Worker、清 Cache Storage，然後重新整理頁面。本機作品資料不會因此刪除。';

  @override
  String get hardReloadConfirm => '重新載入';

  @override
  String backupNeverExported(String hiveHint) {
    return '下載 JSON（作品、資料夾、目標進度）· 尚未匯出$hiveHint';
  }

  @override
  String backupLastExported(String stamp, String stale, String hiveHint) {
    return '上次 $stamp$stale$hiveHint';
  }

  @override
  String get backupStaleHint => ' · 建議再匯出';

  @override
  String get backupHiveHint => ' · Hive 瀏覽器庫';

  @override
  String get collection => '收藏';

  @override
  String get add => '新增';

  @override
  String get collectionHint => '點資料夾開啟媒體庫；長按可重新命名或刪除。';

  @override
  String get newFolder => '新增資料夾';

  @override
  String folderCreated(String name) {
    return '已建立「$name」';
  }

  @override
  String get rename => '重新命名';

  @override
  String get deleteFolder => '刪除資料夾';

  @override
  String get deleteFolderItemsUncategorized => '作品會回到未分類';

  @override
  String get deleteFolderTitle => '刪除資料夾？';

  @override
  String deleteFolderBody(String name) {
    return '「$name」會被刪除，裡面的作品會回到未分類。';
  }

  @override
  String get uncategorized => '未分類';

  @override
  String get noFoldersYet => '還沒有資料夾';

  @override
  String get noFoldersHint => '建立資料夾整理作品，或先去搜尋加入。';

  @override
  String get addFolder => '新增資料夾';

  @override
  String get searchAddTitle => '搜尋新增';

  @override
  String get batch => '批量';

  @override
  String get manual => '手動';

  @override
  String searchCategoryHint(String category) {
    return '搜尋 $category...';
  }

  @override
  String convertedToSimp(String query) {
    return '已轉簡體搜尋：$query';
  }

  @override
  String get anilistNoGames => 'AniList 不支援遊戲';

  @override
  String get anilistNoGamesHint => '請切換 Bangumi，或改用手動建立';

  @override
  String get manualCreate => '手動建立';

  @override
  String get typeToSearch => '輸入關鍵字搜尋';

  @override
  String get typeToSearchHint => '可連續新增，不會自動返回主頁';

  @override
  String get noResults => '沒有結果';

  @override
  String get noResultsHint => '試試其他關鍵字，或手動建立';

  @override
  String itemAdded(String title) {
    return '已新增「$title」';
  }

  @override
  String itemAlreadyInList(String title) {
    return '「$title」已在清單中';
  }

  @override
  String get gachaCloseBarrier => '關閉抽海報';

  @override
  String get gachaRolling => '抽海報中…';

  @override
  String get gachaSsrTitle => 'SSR！今日命運海報';

  @override
  String get gachaGotIt => '抽到了！';

  @override
  String get gachaFunOnly => '純娛樂 · 不影響釘選';

  @override
  String gachaRarityLine(String label, String flavor) {
    return '$label · $flavor · 純娛樂不改釘選';
  }

  @override
  String get gachaAgain => '再抽一次';

  @override
  String get gachaOpenItem => '去看看';

  @override
  String get gachaSetHomeHero => '設為主頁海報';

  @override
  String setAsHomeHero(String title) {
    return '已設「$title」為主頁海報';
  }

  @override
  String get heroUnpinnedDaily => '已改回每日主視覺';

  @override
  String heroPinnedSnack(String title) {
    return '已設「$title」為主頁海報';
  }

  @override
  String todayProgressShort(int current, int target) {
    return '今日 $current/$target';
  }

  @override
  String get resetTodayTitle => '重設今日進度？';

  @override
  String get resetTodayBody => '會把「今日」累計進度歸零。\n月 / 滾動 / 年目標不會自動清掉。';

  @override
  String get reset => '重設';

  @override
  String get todayProgressReset => '今日進度已歸零';

  @override
  String get noGoalsSet => '尚未設定目標';

  @override
  String get todayProgress => '今日進度';

  @override
  String get completed => '已完成';

  @override
  String get resetToday => '重設今日';

  @override
  String get todayGoalDone => '今日目標已完成';

  @override
  String remainingUnits(int count) {
    return '還差 $count';
  }

  @override
  String get suggestedNext => '建議接著看';

  @override
  String get sort => '排序';

  @override
  String get sortManual => '手動';

  @override
  String get sortDeadline => '限期';

  @override
  String get sortUpdated => '最近更新';

  @override
  String get sortCreated => '最近新增';

  @override
  String get sortTitle => '標題';

  @override
  String get sortSiteScore => '站點評分';

  @override
  String get sortMyScore => '我的評分';

  @override
  String get sortProgress => '進度';

  @override
  String get sortAscending => '升序';

  @override
  String get sortDescending => '降序';

  @override
  String get select => '選擇';

  @override
  String get stats => '統計';

  @override
  String sortMenuHeader(String mode, String dir) {
    return '排序 · $mode · $dir';
  }

  @override
  String get pinWatching => '正在追';

  @override
  String get pinPriority => '優先追';

  @override
  String get pinNone => '無';

  @override
  String get statusInProgress => '進行中';

  @override
  String get statusPaused => '暫停';

  @override
  String get statusDropped => '棄坑';

  @override
  String get statusCompleted => '已完成';

  @override
  String get notifMaster => '提醒總開關';

  @override
  String get notifMasterHint => '關閉後不再產生新提醒';

  @override
  String get notifDeadline => '期限提醒';

  @override
  String get notifDeadlineHint => '依下方自訂「還剩幾天」觸發';

  @override
  String get notifOffsetLabel => '提醒日（距到期還剩）';

  @override
  String get notifDayZero => '當天';

  @override
  String notifDaysN(int days) {
    return '$days 天';
  }

  @override
  String get notifOverdueAlso => '逾期也提醒';

  @override
  String get notifStale => '進度停滯提醒';

  @override
  String notifStaleHint(int days) {
    return '超過 $days 天未更新進度';
  }

  @override
  String get notifStaleDays => '停滯天數';

  @override
  String get notifDailyGoal => '今日目標提醒';

  @override
  String get notifDailyGoalHint => '未達標時提醒（一天一則）';

  @override
  String get browserNotifications => '瀏覽器通知';

  @override
  String get browserAllow => '允許';

  @override
  String browserPermResult(String status) {
    return '權限：$status';
  }

  @override
  String get browserNotifHint => '網頁版：提醒會寫入通知中心；允許後可再跳系統氣泡。關閉瀏覽器後無法背景推送。';

  @override
  String get runReminderCheck => '立即檢查提醒';

  @override
  String get runReminderCheckHint => '依目前作品與目標產生通知';

  @override
  String get noNewReminders => '沒有新提醒';

  @override
  String newRemindersCount(int count) {
    return '新增了 $count 則提醒';
  }

  @override
  String get browserPermGranted => '已允許系統通知';

  @override
  String get browserPermDenied => '已拒絕（仍可用通知中心）';

  @override
  String get browserPermDefault => '尚未請求權限';

  @override
  String get browserPermUnsupported => '不支援';

  @override
  String get itemNotFound => '項目不存在';

  @override
  String get editItem => '編輯項目';

  @override
  String get remindOff => '不提醒';

  @override
  String remindCustom(String offsets) {
    return '自訂 $offsets';
  }

  @override
  String get remindGlobal => '使用全域提醒日';

  @override
  String get pinAction => '釘選';

  @override
  String get unpinAction => '不釘選';

  @override
  String get link => '連結';

  @override
  String get myScore => '我的評分';

  @override
  String myScoreValue(String score) {
    return '我的 $score';
  }

  @override
  String get noDeadline => '未設定限期';

  @override
  String get sectionSummary => '簡介';

  @override
  String get sectionTags => '標籤';

  @override
  String get sectionNotes => '備註';

  @override
  String get expand => '展開';

  @override
  String get collapse => '收起';

  @override
  String get notesHint => '進度備忘、連結、感想…';

  @override
  String addedOn(String date) {
    return '加入 $date';
  }

  @override
  String completedOn(String date) {
    return '完成 $date';
  }

  @override
  String get folder => '資料夾';

  @override
  String get deadline => '限期';

  @override
  String get details => '詳情';

  @override
  String get markComplete => '標記完成';

  @override
  String get uncomplete => '取消完成';

  @override
  String get setTotalFirst => '先設總量';

  @override
  String get lastProgressToday => '上次進度 · 今天';

  @override
  String get lastProgressYesterday => '上次進度 · 昨天';

  @override
  String lastProgressDaysAgo(int days) {
    return '上次進度 · $days 天前';
  }

  @override
  String lastProgressOn(String date) {
    return '上次進度 · $date';
  }

  @override
  String get editTotal => '改總量';

  @override
  String get setTotal => '設總量';

  @override
  String get totalUnknown => '總量未知 · 點右側設定';

  @override
  String get totalUnknownSlider => '總量未知 · 點右側設定後可用滑桿';

  @override
  String bookmarkAt(int units) {
    return '書籤 $units';
  }

  @override
  String get setBookmark => '設書籤';

  @override
  String get titleRequired => '標題不可為空';

  @override
  String get title => '標題';

  @override
  String get type => '類型';

  @override
  String get unitLabel => '單位（集/卷/章…）';

  @override
  String get status => '狀態';

  @override
  String get pinLevel => '置頂層級';

  @override
  String myScoreWithValue(String value) {
    return '我的評分：$value';
  }

  @override
  String get myScoreUnrated => '我的評分：未評';

  @override
  String get clearScore => '清除評分';

  @override
  String siteScoreReadonly(String score) {
    return '站點評分 ★ $score（唯讀）';
  }

  @override
  String get tags => '標籤';

  @override
  String get manualCreateTitle => '手動建立';

  @override
  String get category => '類別';

  @override
  String get titleRequiredLabel => '標題 *';

  @override
  String get titleHint => '作品名稱';

  @override
  String get posterUrlOptional => '海報圖片網址（選填）';

  @override
  String totalUnitsOptional(String unit) {
    return '總共有幾$unit（選填）';
  }

  @override
  String get totalUnitsPercentOptional => '總共（百分比，選填）';

  @override
  String get example12 => '例如：12';

  @override
  String get deadlineOptional => '限期（選填）';

  @override
  String get pickDate => '選擇日期';

  @override
  String get createItem => '建立項目';

  @override
  String get batchAddTitle => '批量新增';

  @override
  String get batchHint => '每行一個標題，最多 30 行\n例如：\n無職轉生\n藥屋少女的呢喃\n…';

  @override
  String get previewSearch => '預覽搜尋';

  @override
  String get searching => '搜尋中…';

  @override
  String get backToEdit => '返回編輯';

  @override
  String get adding => '新增中…';

  @override
  String addNItems(int count) {
    return '新增 $count 部';
  }

  @override
  String get noItemsToAdd => '沒有可新增的項目';

  @override
  String addedNSkippedDupes(int count) {
    return '已新增 $count 部（略過重複）';
  }

  @override
  String get errorNoResult => '無結果';

  @override
  String get errorAlreadyInList => '已在清單';

  @override
  String get errorSearchFailed => '搜尋失敗';

  @override
  String get importCollectionTitle => '匯入收藏列表';

  @override
  String importN(int count) {
    return '匯入($count)';
  }

  @override
  String importNItems(int count) {
    return '匯入 $count 個項目';
  }

  @override
  String get classification => '分類';

  @override
  String get emptyCollectionGroup => '此分類暫無收藏';

  @override
  String get bgmWatching => '在看';

  @override
  String get bgmPlan => '想看';

  @override
  String get bgmCompleted => '看過';

  @override
  String get bgmOnHold => '擱置';

  @override
  String get bgmDropped => '拋棄';

  @override
  String get alreadyExists => '已存在';

  @override
  String epsCount(int count) {
    return '$count 集';
  }

  @override
  String get errorNoToken => '未取得 Token';

  @override
  String errorLoadFailed(String error) {
    return '載入失敗：$error';
  }

  @override
  String errorImportFailed(String error) {
    return '匯入失敗：$error';
  }

  @override
  String importedNItems(int count) {
    return '已匯入 $count 個項目';
  }

  @override
  String get notificationsCenter => '通知中心';

  @override
  String get clearAll => '清除全部';

  @override
  String get filterDailyGoal => '今日目標';

  @override
  String get filterOverdue => '已逾期';

  @override
  String get filterStale => '進度停滯';

  @override
  String get dueToday => '今天到期';

  @override
  String get dueTomorrow => '明天到期';

  @override
  String dueInNDays(int days) {
    return '還有 $days 天到期';
  }

  @override
  String get dailyGoalIncomplete => '今日目標未完成';

  @override
  String get overdueLabel => '已逾期';

  @override
  String get staleMessage => '進度停滯，該動一動了';

  @override
  String get dailyGoalNotMet => '還沒達到今日集數目標';

  @override
  String get noNotifications => '目前沒有通知';

  @override
  String get checkNow => '立即檢查';

  @override
  String get skip => '跳過';

  @override
  String get next => '下一步';

  @override
  String get getStarted => '開始使用';

  @override
  String get onboardWelcomeTitle => '歡迎使用 ACG To-Do';

  @override
  String get onboardWelcomeBody => '管理你的 Anime、Manga、Light Novel、Game 進度';

  @override
  String get onboardProgressTitle => '進度追蹤';

  @override
  String get onboardProgressBody => '記錄目前看到第幾集、讀到第幾章、玩到多少百分比';

  @override
  String get onboardDeadlineTitle => '不要錯過期限';

  @override
  String get onboardDeadlineBody => '設定目標完成日，快到期時推播通知提醒你';

  @override
  String get all => '全部';

  @override
  String get goalProgress => '目標進度';

  @override
  String get goalProgressHint => '只清目標累計（今日/滾動/月/年），不會改作品集數。';

  @override
  String get resetAllGoalsTitle => '重設全部目標進度？';

  @override
  String get resetAllGoalsBody => '會清空所有日期的目標累計。作品進度不受影響。';

  @override
  String get resetAll => '全部重設';

  @override
  String get categoryDistribution => '類別分佈';

  @override
  String get last14Days => '近 14 日進度';

  @override
  String get statsEmpty => '新增項目後即可查看統計';

  @override
  String get goalsNotEnabled => '尚未啟用目標';

  @override
  String resetPeriodTitle(String label) {
    return '重設$label進度？';
  }

  @override
  String resetPeriodBody(String label) {
    return '只會清掉「$label」相關的目標累計，作品集數不會變。';
  }

  @override
  String get done => '完成';

  @override
  String resetPeriodTooltip(String label) {
    return '重設$label';
  }

  @override
  String get goalsResetDone => '目標進度已重設';

  @override
  String get importBackupTitle => '匯入備份';

  @override
  String get importBackupDesc => '用於合併另一個瀏覽器網址（port）的庫，或還原 JSON 備份。';

  @override
  String get pickJsonFile => '選擇 JSON 檔';

  @override
  String get parsePasted => '解析貼上內容';

  @override
  String get pasteJsonHint => '或在此貼上備份 JSON…';

  @override
  String get mode => '模式';

  @override
  String get merge => '合併';

  @override
  String get replace => '取代';

  @override
  String get mergeProgressKeepGoals => '一併合併每日進度（目標設定保留本機）';

  @override
  String get restoreGoalsAndProgress => '一併還原目標與進度設定';

  @override
  String previewWriteN(int count) {
    return '將寫入 $count 部作品';
  }

  @override
  String previewMergeDetail(int added, int merged, int unchanged, int folders) {
    return '新增 $added · 合併更新 $merged · 未變 $unchanged · 新資料夾 $folders';
  }

  @override
  String get confirmImport => '確認匯入';

  @override
  String get replaceLocalTitle => '取代本機資料？';

  @override
  String get replaceLocalBody => '將清除本機全部作品後寫入備份，無法復原。確定繼續？';

  @override
  String get confirmReplace => '確定取代';

  @override
  String restoredN(int count) {
    return '已還原：$count 部作品';
  }

  @override
  String mergedN(int added, int merged) {
    return '已合併：新增 $added、更新 $merged';
  }

  @override
  String errorReadBackup(String error) {
    return '無法讀取備份：$error';
  }

  @override
  String errorPickFile(String error) {
    return '選檔失敗：$error';
  }

  @override
  String get errorPasteEmpty => '請先貼上 JSON 內容';

  @override
  String errorImportGeneric(String error) {
    return '匯入失敗：$error';
  }

  @override
  String downloadedName(String name) {
    return '已下載 $name';
  }

  @override
  String get downloadFailedCopied => '無法下載檔案，已複製完整 JSON 到剪貼簿';

  @override
  String get migrateTitle => '上傳瀏覽器資料到磁碟庫';

  @override
  String get migrateDesc => '把 IndexedDB（Hive）裡的作品合併進 library.db。';

  @override
  String migrateCounts(
    String hiveItems,
    String hiveFolders,
    int diskItems,
    int diskFolders,
  ) {
    return '瀏覽器：作品 $hiveItems · 資料夾 $hiveFolders\n磁碟庫：作品 $diskItems · 資料夾 $diskFolders';
  }

  @override
  String get mergeDailyProgress => '一併合併每日進度';

  @override
  String get overwriteGoalsUi => '覆寫目標 / 外觀設定（用瀏覽器那份）';

  @override
  String get confirmMigrate => '確認遷移';

  @override
  String get replaceDiskTitle => '取代磁碟庫？';

  @override
  String get replaceDiskBody => '將以瀏覽器資料覆寫磁碟庫作品，無法復原。建議先匯出備份。';

  @override
  String migratedReplaceN(int count) {
    return '已取代磁碟庫：$count 部作品';
  }

  @override
  String get errorHiveEmpty => '瀏覽器（Hive）沒有可遷移的作品或資料夾';

  @override
  String errorReadHive(String error) {
    return '無法讀取瀏覽器資料：$error';
  }

  @override
  String errorMigrateFailed(String error) {
    return '遷移失敗：$error';
  }

  @override
  String previewMigrateWrite(int count) {
    return '將寫入 $count 部作品';
  }

  @override
  String previewMigrateMerge(int added, int merged, int folders) {
    return '新增 $added · 合併更新 $merged · 新資料夾 $folders';
  }

  @override
  String get unitEp => '集';

  @override
  String get unitCh => '章';

  @override
  String get unitVol => '卷';

  @override
  String get countdownOverdue => '已逾期';

  @override
  String get countdownToday => '今天';

  @override
  String get countdownTomorrow => '明天';

  @override
  String countdownInDays(int days) {
    return '還有 $days 天';
  }

  @override
  String get gachaFlavorN => '普通';

  @override
  String get gachaFlavorR => '稀有';

  @override
  String get gachaFlavorSr => '超稀有';

  @override
  String get gachaFlavorSsr => '傳說';

  @override
  String get batchDeleteTitle => '批量刪除';

  @override
  String batchDeleteBody(int count) {
    return '確定刪除 $count 個項目？無法復原。';
  }

  @override
  String deletedNItems(int count) {
    return '已刪除 $count 項';
  }

  @override
  String get deleteItemTitle => '刪除項目';

  @override
  String deleteItemBody(String title) {
    return '確定刪除「$title」？無法復原。';
  }

  @override
  String get deleted => '已刪除';

  @override
  String get shelfOrderUpdated => '已更新書架順序（手動排序）';

  @override
  String get pinnedToWatching => '已釘選到正在追';

  @override
  String get pinnedToPriority => '已釘選到優先追';

  @override
  String get unpinned => '已取消置頂';

  @override
  String movedToFolder(String name) {
    return '已移至「$name」';
  }

  @override
  String get openDetail => '打開詳情';

  @override
  String get setHomeHeroMenu => '設為主頁海報';

  @override
  String get setHomeHeroMenuHint => '不改釘選分層 · 只換主頁大海報';

  @override
  String get moveToFolder => '移到資料夾';

  @override
  String get pinToWatching => '釘選到正在追';

  @override
  String get pinToPriority => '釘選到優先追';

  @override
  String get checkedPinWatching => '✓ 正在追';

  @override
  String get checkedPinPriority => '✓ 優先追';

  @override
  String get removePin => '取消置頂';

  @override
  String get editRemark => '編輯備註';

  @override
  String get deadlineAndReminders => '限期與提醒';

  @override
  String get allTags => '全部標籤';

  @override
  String get noTags => '無標籤';

  @override
  String get newFolderShort => '新建';

  @override
  String moveToTier(String tier) {
    return '移到$tier';
  }

  @override
  String movedToTier(String tier) {
    return '已移到$tier';
  }

  @override
  String pinListCount(int count) {
    return '$count 本 · 長按拖曳排序';
  }

  @override
  String get pinListEmpty => '尚無作品';

  @override
  String pinListEmptyTitle(String tier) {
    return '還沒有$tier的作品';
  }

  @override
  String pinListEmptyHint(String tier) {
    return '在作品選單用 ⋮ 釘選到$tier';
  }

  @override
  String get backHome => '回主頁';

  @override
  String get deleteWorkTitle => '刪除作品';

  @override
  String deleteWorkBody(String title) {
    return '確定刪除「$title」？';
  }

  @override
  String get deadlineRemindTitle => '限期與提醒';

  @override
  String get pick => '選擇';

  @override
  String get change => '變更';

  @override
  String get clearDeadline => '清除限期';

  @override
  String get remindDaysLeft => '提醒（距到期還剩幾天）';

  @override
  String useGlobalRemind(String days) {
    return '使用全域設定（$days 天）';
  }

  @override
  String get customRemindDays => '自訂提醒日';

  @override
  String get noRemindThisItem => '此作品不提醒';

  @override
  String setTotalUnitsTitle(String unit) {
    return '設定總$unit數';
  }

  @override
  String get totalHintEmptyUnknown => '例如 12（留空=未知）';

  @override
  String get createAndMove => '新建並移入';

  @override
  String get folderNameHint => '例如：冬番、通勤漫畫';

  @override
  String get continueRecent => '依最近進度排序';

  @override
  String get continueWithPins => '最近進度 · 含釘選';

  @override
  String get dragToReorderRight => '右側拖排序';

  @override
  String get suggest => '建議';

  @override
  String myScoreShort(String score) {
    return '我 $score';
  }

  @override
  String get staleBadge => '久未動';

  @override
  String get onShelf => '在架上';

  @override
  String get unrated => '未評分';

  @override
  String get addTagHint => '新增標籤後按 Enter';

  @override
  String get reloadingDisk => '已偵測到磁碟庫，正在重新載入…';

  @override
  String get healthFailLocal => '仍連不上 /api/health — 請確認 proxy 已在 8080 執行';

  @override
  String get healthFailCloud => '此站點未提供磁碟庫 API（雲端靜態部署為瀏覽器儲存）';

  @override
  String get localDiskTitle => '本機磁碟庫';

  @override
  String get cloudBrowserTitle => '雲端瀏覽器儲存';

  @override
  String get localDiskHelp =>
      '正式本機用法：\n1. flutter build web\n2. python proxy_server.py\n3. 只用 http://127.0.0.1:8080 開啟\n\n若用 flutter run 隨機埠，會退回瀏覽器 Hive，清快取可能丟失作品。';

  @override
  String get cloudBrowserHelp =>
      '此網址為靜態部署（如 Cloudflare Pages）。\n\n作品資料存在**這個瀏覽器**（Hive / IndexedDB），不是雲端共用資料庫。\n\n海報圖經同源 /proxy（Pages Function 或本機 proxy）載入。';

  @override
  String get goBackupSettings => '去設定備份';

  @override
  String get gotIt => '知道了';

  @override
  String get sandboxPortHint => '沙盒 :8090（todo_copy2）· 正式庫是 :8080 — 互動改動只在這邊';

  @override
  String get notConnectedDisk =>
      '未連上本機磁碟庫。請執行 python proxy_server.py，並用 http://127.0.0.1:8080 開啟，作品與目標才不會因清快取消失。';

  @override
  String get browserDataRisk =>
      '資料存在此瀏覽器（非雲端共用庫）。清站或換裝置可能丟失作品 — 請定期「設定 → 匯出備份」。';

  @override
  String get retryConnect => '重試連線';

  @override
  String get help => '說明';

  @override
  String get backendServerTitle => '磁碟庫 (SQLite)';

  @override
  String get backendHiveTitle => '瀏覽器 (Hive)';

  @override
  String get backendHiveDetail => '清站資料會丟失作品與目標';

  @override
  String bootstrapFailed(String error, String stack) {
    return '啟動失敗\n\n若剛升級過 App，可嘗試：\n1. 無痕模式開啟，或\n2. 清除本站資料後重新整理\n   (F12 → Application → Clear site data)\n\n錯誤：\n$error\n\n$stack';
  }

  @override
  String get bangumiVerifyFailed => '驗證失敗：請檢查 Token 是否正確';

  @override
  String bangumiVerifyFailedDetail(String error) {
    return '驗證失敗：$error';
  }

  @override
  String bangumiImportFailed(String error) {
    return '匯入失敗：$error';
  }

  @override
  String get systemFolderLocked => '「已完成」為系統資料夾，不可改名或刪除';

  @override
  String get goalPeriodDay => '今日';

  @override
  String goalPeriodRolling(int days) {
    return '近$days日';
  }

  @override
  String get goalPeriodMonth => '本月';

  @override
  String get goalPeriodYear => '今年';

  @override
  String get themePackPaper => '紙';

  @override
  String get themePackNight => '夜';

  @override
  String get themePackInk => '墨';

  @override
  String get themePackSakura => '櫻';

  @override
  String get themePackMori => '森';

  @override
  String get themePackDune => '砂';
}
