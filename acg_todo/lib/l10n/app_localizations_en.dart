// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ACG To-Do';

  @override
  String get navHome => 'Home';

  @override
  String get navLibrary => 'Library';

  @override
  String get navCollection => 'Collection';

  @override
  String get navSettings => 'Settings';

  @override
  String get upNext => 'Up next';

  @override
  String get openLibrary => 'Open library';

  @override
  String get library => 'Library';

  @override
  String get noInProgress => 'Nothing in progress · browse the library';

  @override
  String watchingCount(int count) {
    return 'Watching $count';
  }

  @override
  String priorityCount(int count) {
    return 'Priority $count';
  }

  @override
  String selectedCount(int count) {
    return 'Selected $count';
  }

  @override
  String get addToShelf => 'Add to shelf';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get more => 'More';

  @override
  String get clear => 'Clear';

  @override
  String get confirm => 'Confirm';

  @override
  String get searchOnShelfHint => 'Search your shelf…';

  @override
  String searchResultCount(String query, int count) {
    return 'Search \"$query\" · $count items';
  }

  @override
  String noMatchForQuery(String query) {
    return 'No titles match \"$query\"';
  }

  @override
  String get tryOtherKeywords => 'Try other keywords or clear filters';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get goAdd => 'Add titles';

  @override
  String get folderEmptyTitle => 'This shelf is empty';

  @override
  String get libraryEmptyTitle => 'Nothing on the shelf yet';

  @override
  String get folderEmptyHint => 'Drag titles in, or move them via ⋮';

  @override
  String get libraryEmptyHint => 'Search and pin your first poster';

  @override
  String get goSearchAdd => 'Search & add';

  @override
  String coverFlowLabel(int current, int total) {
    return 'Cover Flow  ·  $current/$total';
  }

  @override
  String get todaysHero => 'Today\'s hero';

  @override
  String get posterGacha => 'Gacha';

  @override
  String get open => 'Open';

  @override
  String get pinHero => 'Pin';

  @override
  String get heroPinned => 'Pinned';

  @override
  String get plusOne => '+1';

  @override
  String get prevPoster => 'Previous poster';

  @override
  String get nextPoster => 'Next poster';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageZh => 'Traditional Chinese';

  @override
  String get languageEn => 'English';

  @override
  String get languageSubtitle => 'Default follows the system language';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get switchToWall => 'Poster wall';

  @override
  String get switchToBookshelf => 'Bookshelf';

  @override
  String get shelfStyleSpine => 'Spine shelf · tap for cover bricks';

  @override
  String get shelfStyleFace => 'Cover shelf · tap for spines';

  @override
  String get heroEmptyHint => 'Add titles and this becomes today\'s hero';

  @override
  String get searchAndAdd => 'Search & add';

  @override
  String get viewAll => 'View all';

  @override
  String get sectionStorage => 'Storage';

  @override
  String get sectionBangumi => 'Bangumi account';

  @override
  String get sectionGoals => 'Progress goals';

  @override
  String get sectionTheme => 'Theme';

  @override
  String get sectionHomeLook => 'Home appearance';

  @override
  String get sectionSearch => 'Search';

  @override
  String get sectionNotifications => 'Notifications';

  @override
  String get sectionData => 'Data';

  @override
  String get sectionAbout => 'About';

  @override
  String bangumiLinked(String username) {
    return 'Linked: $username';
  }

  @override
  String get bangumiTapUnlink => 'Tap to unlink';

  @override
  String get tokenSaveToDisk => 'Save token to disk library';

  @override
  String get tokenPersistOn =>
      'Saved in library.db (survives clearing browser data)';

  @override
  String get tokenPersistOff =>
      'Browser only by default; enable to also write to disk (opt-in)';

  @override
  String get tokenSavedToDisk => 'Token saved to disk library';

  @override
  String get tokenBrowserOnly => 'Token storage set back to browser only';

  @override
  String get importBangumiCollection => 'Import my collection';

  @override
  String get importBangumiCollectionHint =>
      'Import plan-to-watch / watching / completed from Bangumi';

  @override
  String get bangumiTokenLabel => 'Bangumi Token';

  @override
  String get bangumiTokenHint => 'Paste your Access Token';

  @override
  String get verifyAndLink => 'Verify & link';

  @override
  String get bangumiTokenHelp => 'Get a token from bgm.tv settings';

  @override
  String get goalToday => 'Daily goal';

  @override
  String goalRolling(int days) {
    return 'Last $days-day goal';
  }

  @override
  String get goalMonth => 'Monthly goal';

  @override
  String get goalYear => 'Yearly goal';

  @override
  String get daysLabel => 'Days';

  @override
  String get themeFollowSystem => 'Follow system light/dark';

  @override
  String themeSystemDetail(String light, String dark) {
    return 'Day: $light · Night: $dark';
  }

  @override
  String get themeManualHint => 'Tap any theme to apply instantly';

  @override
  String get themeDayPacks => 'Day themes';

  @override
  String get themeNightPacks => 'Night themes';

  @override
  String themeShowingNow(String label) {
    return 'Showing now: $label (from system light/dark)';
  }

  @override
  String get posterSize => 'Library poster size';

  @override
  String get densityGallery => 'Gallery';

  @override
  String get densityStandard => 'Standard';

  @override
  String get densityCompact => 'Compact';

  @override
  String get posterCrop => 'Library poster crop';

  @override
  String get fitCover => 'Fill & crop';

  @override
  String get fitContain => 'Fit whole';

  @override
  String get posterFitHint =>
      'Affects library wall only. Home hero / gacha stay fill.';

  @override
  String get homeHeroSetting => 'Home hero poster';

  @override
  String get heroModeDaily => 'Daily';

  @override
  String get heroModePinned => 'Pinned';

  @override
  String get heroModeOff => 'Off';

  @override
  String get heroModeHint =>
      'Pin: home hero pin button or gacha “set as home poster”. Arrows/swipe only browse; they don\'t change pin tiers.';

  @override
  String get funMode => 'Fun mode';

  @override
  String get funModeHint =>
      'Master switch: +1 hit FX / COMBO / home particles. Off = light toast only for +1.';

  @override
  String get funParticles => 'Fun particles';

  @override
  String get funParticlesOn =>
      'Light particles on home hero (petals / stardust); OS reduce-motion forces off';

  @override
  String get funParticlesNeedFun => 'Turn on Fun mode first';

  @override
  String get searchT2s => 'Bangumi search trad→simp';

  @override
  String get searchT2sHint =>
      'Convert Traditional keywords to Simplified before search';

  @override
  String get titleS2t => 'Title simp→trad';

  @override
  String get titleS2tHint =>
      'Convert Simplified titles to Traditional when adding and displaying';

  @override
  String get migrateHiveToServer => 'Upload browser data to disk library';

  @override
  String migrateHiveDetail(int items, int folders) {
    return 'Hive items $items · folders $folders → library.db';
  }

  @override
  String get migrateHiveEmpty => 'No browser items to migrate';

  @override
  String get exportBackup => 'Export backup';

  @override
  String get importBackup => 'Import backup';

  @override
  String get importBackupHint =>
      'Merge another origin\'s library, or restore JSON';

  @override
  String get clearLocalItems => 'Clear local items';

  @override
  String get clearLocalItemsServerHint =>
      'Delete all items in the disk library (folders kept)';

  @override
  String get clearLocalItemsHiveHint =>
      'Delete all items in this browser origin (folders kept)';

  @override
  String get clearLocalItemsTitle => 'Clear local items?';

  @override
  String get clearLocalItemsServerBody =>
      'Deletes all items in the disk library (SQLite). Cannot undo. Export a backup first.';

  @override
  String get clearLocalItemsHiveBody =>
      'Deletes all items under this browser origin. Cannot undo. Export a backup first.';

  @override
  String get clearedLocalItems => 'Local items cleared';

  @override
  String get dataSources => 'Data sources';

  @override
  String get dataSourcesValue => 'AniList / Bangumi';

  @override
  String get openSource => 'Open source';

  @override
  String get openSourceHint => 'GitHub · Apache-2.0 · pxxpkm/acg-todo-sandbox';

  @override
  String get openSourceLinkLabel => 'View on GitHub';

  @override
  String get version => 'Version';

  @override
  String get hardReload => 'Force reload';

  @override
  String get hardReloadHint =>
      'Clear Service Worker / cache then reload (if UI looks stale after updates)';

  @override
  String get hardReloadTitle => 'Force reload?';

  @override
  String get hardReloadBody =>
      'Unregisters the Service Worker, clears Cache Storage, then reloads. Your library data is not deleted.';

  @override
  String get hardReloadConfirm => 'Reload';

  @override
  String backupNeverExported(String hiveHint) {
    return 'Download JSON (items, folders, goals) · not exported yet$hiveHint';
  }

  @override
  String backupLastExported(String stamp, String stale, String hiveHint) {
    return 'Last $stamp$stale$hiveHint';
  }

  @override
  String get backupStaleHint => ' · consider re-exporting';

  @override
  String get backupHiveHint => ' · Hive browser library';

  @override
  String get collection => 'Collection';

  @override
  String get add => 'Add';

  @override
  String get collectionHint =>
      'Tap a folder to open the library; long-press to rename or delete.';

  @override
  String get newFolder => 'New folder';

  @override
  String folderCreated(String name) {
    return 'Created “$name”';
  }

  @override
  String get rename => 'Rename';

  @override
  String get deleteFolder => 'Delete folder';

  @override
  String get deleteFolderItemsUncategorized => 'Items return to Uncategorized';

  @override
  String get deleteFolderTitle => 'Delete folder?';

  @override
  String deleteFolderBody(String name) {
    return '“$name” will be deleted; items inside return to Uncategorized.';
  }

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get noFoldersYet => 'No folders yet';

  @override
  String get noFoldersHint =>
      'Create folders to organize titles, or search and add first.';

  @override
  String get addFolder => 'Add folder';

  @override
  String get searchAddTitle => 'Search & add';

  @override
  String get batch => 'Batch';

  @override
  String get manual => 'Manual';

  @override
  String searchCategoryHint(String category) {
    return 'Search $category…';
  }

  @override
  String convertedToSimp(String query) {
    return 'Searching Simplified: $query';
  }

  @override
  String get anilistNoGames => 'AniList does not support games';

  @override
  String get anilistNoGamesHint => 'Switch to Bangumi, or create manually';

  @override
  String get manualCreate => 'Create manually';

  @override
  String get typeToSearch => 'Type a keyword to search';

  @override
  String get typeToSearchHint => 'You can add many without leaving this page';

  @override
  String get noResults => 'No results';

  @override
  String get noResultsHint => 'Try other keywords, or create manually';

  @override
  String itemAdded(String title) {
    return 'Added “$title”';
  }

  @override
  String itemAlreadyInList(String title) {
    return '“$title” is already on the list';
  }

  @override
  String get gachaCloseBarrier => 'Close gacha';

  @override
  String get gachaRolling => 'Rolling…';

  @override
  String get gachaSsrTitle => 'SSR! Today\'s fate poster';

  @override
  String get gachaGotIt => 'You got it!';

  @override
  String get gachaFunOnly => 'For fun · doesn\'t change pins';

  @override
  String gachaRarityLine(String label, String flavor) {
    return '$label · $flavor · fun only, no pin change';
  }

  @override
  String get gachaAgain => 'Roll again';

  @override
  String get gachaOpenItem => 'Open';

  @override
  String get gachaSetHomeHero => 'Set as home poster';

  @override
  String setAsHomeHero(String title) {
    return 'Set “$title” as home poster';
  }

  @override
  String get heroUnpinnedDaily => 'Back to daily hero';

  @override
  String heroPinnedSnack(String title) {
    return 'Set “$title” as home poster';
  }

  @override
  String todayProgressShort(int current, int target) {
    return 'Today $current/$target';
  }

  @override
  String get resetTodayTitle => 'Reset today\'s progress?';

  @override
  String get resetTodayBody =>
      'Zeros today\'s accumulated progress.\nMonth / rolling / year goals are not cleared.';

  @override
  String get reset => 'Reset';

  @override
  String get todayProgressReset => 'Today\'s progress reset to zero';

  @override
  String get noGoalsSet => 'No goals configured yet';

  @override
  String get todayProgress => 'Today\'s progress';

  @override
  String get completed => 'Completed';

  @override
  String get resetToday => 'Reset today';

  @override
  String get todayGoalDone => 'Daily goal complete';

  @override
  String remainingUnits(int count) {
    return '$count left';
  }

  @override
  String get suggestedNext => 'Suggested next';

  @override
  String get sort => 'Sort';

  @override
  String get sortManual => 'Manual';

  @override
  String get sortDeadline => 'Deadline';

  @override
  String get sortUpdated => 'Recently updated';

  @override
  String get sortCreated => 'Recently added';

  @override
  String get sortTitle => 'Title';

  @override
  String get sortSiteScore => 'Site score';

  @override
  String get sortMyScore => 'My score';

  @override
  String get sortProgress => 'Progress';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get select => 'Select';

  @override
  String get stats => 'Stats';

  @override
  String sortMenuHeader(String mode, String dir) {
    return 'Sort · $mode · $dir';
  }

  @override
  String get pinWatching => 'Watching';

  @override
  String get pinPriority => 'Priority';

  @override
  String get pinNone => 'None';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusDropped => 'Dropped';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get notifMaster => 'All reminders';

  @override
  String get notifMasterHint => 'When off, no new reminders are created';

  @override
  String get notifDeadline => 'Deadline reminders';

  @override
  String get notifDeadlineHint => 'Fire by the “days left” chips below';

  @override
  String get notifOffsetLabel => 'Remind when days left';

  @override
  String get notifDayZero => 'Due day';

  @override
  String notifDaysN(int days) {
    return '$days d';
  }

  @override
  String get notifOverdueAlso => 'Also remind when overdue';

  @override
  String get notifStale => 'Stale progress';

  @override
  String notifStaleHint(int days) {
    return 'No progress for more than $days days';
  }

  @override
  String get notifStaleDays => 'Stale days';

  @override
  String get notifDailyGoal => 'Daily goal reminder';

  @override
  String get notifDailyGoalHint => 'Remind once a day when under target';

  @override
  String get browserNotifications => 'Browser notifications';

  @override
  String get browserAllow => 'Allow';

  @override
  String browserPermResult(String status) {
    return 'Permission: $status';
  }

  @override
  String get browserNotifHint =>
      'Web: reminders go to the in-app inbox; after Allow you may also get system toasts. No background push when the tab is closed.';

  @override
  String get runReminderCheck => 'Check reminders now';

  @override
  String get runReminderCheckHint =>
      'Generate notifications from current items and goals';

  @override
  String get noNewReminders => 'No new reminders';

  @override
  String newRemindersCount(int count) {
    return 'Added $count reminders';
  }

  @override
  String get browserPermGranted => 'System notifications allowed';

  @override
  String get browserPermDenied => 'Denied (inbox still works)';

  @override
  String get browserPermDefault => 'Permission not requested yet';

  @override
  String get browserPermUnsupported => 'Not supported';

  @override
  String get itemNotFound => 'Item not found';

  @override
  String get editItem => 'Edit item';

  @override
  String get remindOff => 'No reminders';

  @override
  String remindCustom(String offsets) {
    return 'Custom $offsets';
  }

  @override
  String get remindGlobal => 'Use global reminder days';

  @override
  String get pinAction => 'Pin';

  @override
  String get unpinAction => 'Don\'t pin';

  @override
  String get link => 'Link';

  @override
  String get myScore => 'My score';

  @override
  String myScoreValue(String score) {
    return 'Mine $score';
  }

  @override
  String get noDeadline => 'No deadline';

  @override
  String get sectionSummary => 'Summary';

  @override
  String get sectionTags => 'Tags';

  @override
  String get sectionNotes => 'Notes';

  @override
  String get expand => 'Expand';

  @override
  String get collapse => 'Collapse';

  @override
  String get notesHint => 'Progress notes, links, thoughts…';

  @override
  String addedOn(String date) {
    return 'Added $date';
  }

  @override
  String completedOn(String date) {
    return 'Done $date';
  }

  @override
  String get folder => 'Folder';

  @override
  String get deadline => 'Deadline';

  @override
  String get details => 'Details';

  @override
  String get markComplete => 'Mark complete';

  @override
  String get uncomplete => 'Undo complete';

  @override
  String get setTotalFirst => 'Set total first';

  @override
  String get lastProgressToday => 'Last progress · today';

  @override
  String get lastProgressYesterday => 'Last progress · yesterday';

  @override
  String lastProgressDaysAgo(int days) {
    return 'Last progress · ${days}d ago';
  }

  @override
  String lastProgressOn(String date) {
    return 'Last progress · $date';
  }

  @override
  String get editTotal => 'Edit total';

  @override
  String get setTotal => 'Set total';

  @override
  String get totalUnknown => 'Total unknown · set on the right';

  @override
  String get totalUnknownSlider =>
      'Total unknown · set on the right to use the slider';

  @override
  String bookmarkAt(int units) {
    return 'Bookmark $units';
  }

  @override
  String get setBookmark => 'Set bookmark';

  @override
  String get titleRequired => 'Title is required';

  @override
  String get title => 'Title';

  @override
  String get type => 'Type';

  @override
  String get unitLabel => 'Unit (ep/vol/ch…)';

  @override
  String get status => 'Status';

  @override
  String get pinLevel => 'Pin level';

  @override
  String myScoreWithValue(String value) {
    return 'My score: $value';
  }

  @override
  String get myScoreUnrated => 'My score: none';

  @override
  String get clearScore => 'Clear score';

  @override
  String siteScoreReadonly(String score) {
    return 'Site score ★ $score (read-only)';
  }

  @override
  String get tags => 'Tags';

  @override
  String get manualCreateTitle => 'Create manually';

  @override
  String get category => 'Category';

  @override
  String get titleRequiredLabel => 'Title *';

  @override
  String get titleHint => 'Title name';

  @override
  String get posterUrlOptional => 'Poster image URL (optional)';

  @override
  String totalUnitsOptional(String unit) {
    return 'Total $unit (optional)';
  }

  @override
  String get totalUnitsPercentOptional => 'Total (percent, optional)';

  @override
  String get example12 => 'e.g. 12';

  @override
  String get deadlineOptional => 'Deadline (optional)';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get createItem => 'Create item';

  @override
  String get batchAddTitle => 'Batch add';

  @override
  String get batchHint =>
      'One title per line, max 30\ne.g.\nMushoku Tensei\nThe Apothecary Diaries\n…';

  @override
  String get previewSearch => 'Preview search';

  @override
  String get searching => 'Searching…';

  @override
  String get backToEdit => 'Back to edit';

  @override
  String get adding => 'Adding…';

  @override
  String addNItems(int count) {
    return 'Add $count';
  }

  @override
  String get noItemsToAdd => 'Nothing to add';

  @override
  String addedNSkippedDupes(int count) {
    return 'Added $count (skipped duplicates)';
  }

  @override
  String get errorNoResult => 'No result';

  @override
  String get errorAlreadyInList => 'Already listed';

  @override
  String get errorSearchFailed => 'Search failed';

  @override
  String get importCollectionTitle => 'Import collection';

  @override
  String importN(int count) {
    return 'Import ($count)';
  }

  @override
  String importNItems(int count) {
    return 'Import $count items';
  }

  @override
  String get classification => 'Status group';

  @override
  String get emptyCollectionGroup => 'Nothing in this group';

  @override
  String get bgmWatching => 'Watching';

  @override
  String get bgmPlan => 'Plan to watch';

  @override
  String get bgmCompleted => 'Completed';

  @override
  String get bgmOnHold => 'On hold';

  @override
  String get bgmDropped => 'Dropped';

  @override
  String get alreadyExists => 'Already exists';

  @override
  String epsCount(int count) {
    return '$count eps';
  }

  @override
  String get errorNoToken => 'No token';

  @override
  String errorLoadFailed(String error) {
    return 'Load failed: $error';
  }

  @override
  String errorImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String importedNItems(int count) {
    return 'Imported $count items';
  }

  @override
  String get notificationsCenter => 'Notifications';

  @override
  String get clearAll => 'Clear all';

  @override
  String get filterDailyGoal => 'Daily goal';

  @override
  String get filterOverdue => 'Overdue';

  @override
  String get filterStale => 'Stale';

  @override
  String get dueToday => 'Due today';

  @override
  String get dueTomorrow => 'Due tomorrow';

  @override
  String dueInNDays(int days) {
    return 'Due in $days days';
  }

  @override
  String get dailyGoalIncomplete => 'Daily goal not met';

  @override
  String get overdueLabel => 'Overdue';

  @override
  String get staleMessage => 'Progress stalled — time to move';

  @override
  String get dailyGoalNotMet => 'Haven\'t hit today\'s unit goal yet';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get checkNow => 'Check now';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get onboardWelcomeTitle => 'Welcome to ACG To-Do';

  @override
  String get onboardWelcomeBody =>
      'Track Anime, Manga, Light Novels, and Games';

  @override
  String get onboardProgressTitle => 'Progress tracking';

  @override
  String get onboardProgressBody =>
      'Log episodes watched, chapters read, or game completion %';

  @override
  String get onboardDeadlineTitle => 'Don\'t miss deadlines';

  @override
  String get onboardDeadlineBody =>
      'Set target dates and get reminders as they approach';

  @override
  String get all => 'All';

  @override
  String get goalProgress => 'Goal progress';

  @override
  String get goalProgressHint =>
      'Only clears goal totals (today/rolling/month/year), not item units.';

  @override
  String get resetAllGoalsTitle => 'Reset all goal progress?';

  @override
  String get resetAllGoalsBody =>
      'Clears goal totals for every day. Item progress is unchanged.';

  @override
  String get resetAll => 'Reset all';

  @override
  String get categoryDistribution => 'By category';

  @override
  String get last14Days => 'Last 14 days';

  @override
  String get statsEmpty => 'Add items to see stats';

  @override
  String get goalsNotEnabled => 'No goals enabled';

  @override
  String resetPeriodTitle(String label) {
    return 'Reset $label progress?';
  }

  @override
  String resetPeriodBody(String label) {
    return 'Only clears goal totals for “$label”. Item units stay the same.';
  }

  @override
  String get done => 'Done';

  @override
  String resetPeriodTooltip(String label) {
    return 'Reset $label';
  }

  @override
  String get goalsResetDone => 'Goal progress reset';

  @override
  String get importBackupTitle => 'Import backup';

  @override
  String get importBackupDesc =>
      'Merge another origin\'s library, or restore a JSON backup.';

  @override
  String get pickJsonFile => 'Choose JSON file';

  @override
  String get parsePasted => 'Parse pasted JSON';

  @override
  String get pasteJsonHint => 'Or paste backup JSON here…';

  @override
  String get mode => 'Mode';

  @override
  String get merge => 'Merge';

  @override
  String get replace => 'Replace';

  @override
  String get mergeProgressKeepGoals =>
      'Also merge daily progress (keep local goal settings)';

  @override
  String get restoreGoalsAndProgress =>
      'Also restore goals and progress settings';

  @override
  String previewWriteN(int count) {
    return 'Will write $count items';
  }

  @override
  String previewMergeDetail(int added, int merged, int unchanged, int folders) {
    return 'Add $added · update $merged · unchanged $unchanged · new folders $folders';
  }

  @override
  String get confirmImport => 'Confirm import';

  @override
  String get replaceLocalTitle => 'Replace local data?';

  @override
  String get replaceLocalBody =>
      'Clears all local items then writes the backup. Cannot undo. Continue?';

  @override
  String get confirmReplace => 'Replace';

  @override
  String restoredN(int count) {
    return 'Restored: $count items';
  }

  @override
  String mergedN(int added, int merged) {
    return 'Merged: added $added, updated $merged';
  }

  @override
  String errorReadBackup(String error) {
    return 'Can\'t read backup: $error';
  }

  @override
  String errorPickFile(String error) {
    return 'File pick failed: $error';
  }

  @override
  String get errorPasteEmpty => 'Paste JSON first';

  @override
  String errorImportGeneric(String error) {
    return 'Import failed: $error';
  }

  @override
  String downloadedName(String name) {
    return 'Downloaded $name';
  }

  @override
  String get downloadFailedCopied =>
      'Couldn\'t download file; full JSON copied to clipboard';

  @override
  String get migrateTitle => 'Upload browser data to disk';

  @override
  String get migrateDesc => 'Merge IndexedDB (Hive) items into library.db.';

  @override
  String migrateCounts(
    String hiveItems,
    String hiveFolders,
    int diskItems,
    int diskFolders,
  ) {
    return 'Browser: items $hiveItems · folders $hiveFolders\nDisk: items $diskItems · folders $diskFolders';
  }

  @override
  String get mergeDailyProgress => 'Also merge daily progress';

  @override
  String get overwriteGoalsUi =>
      'Overwrite goals / appearance (use browser copy)';

  @override
  String get confirmMigrate => 'Confirm migrate';

  @override
  String get replaceDiskTitle => 'Replace disk library?';

  @override
  String get replaceDiskBody =>
      'Overwrites disk items with browser data. Cannot undo. Export a backup first.';

  @override
  String migratedReplaceN(int count) {
    return 'Disk replaced: $count items';
  }

  @override
  String get errorHiveEmpty =>
      'Browser (Hive) has no items or folders to migrate';

  @override
  String errorReadHive(String error) {
    return 'Can\'t read browser data: $error';
  }

  @override
  String errorMigrateFailed(String error) {
    return 'Migrate failed: $error';
  }

  @override
  String previewMigrateWrite(int count) {
    return 'Will write $count items';
  }

  @override
  String previewMigrateMerge(int added, int merged, int folders) {
    return 'Add $added · update $merged · new folders $folders';
  }

  @override
  String get unitEp => 'ep';

  @override
  String get unitCh => 'ch';

  @override
  String get unitVol => 'vol';

  @override
  String get countdownOverdue => 'Overdue';

  @override
  String get countdownToday => 'Today';

  @override
  String get countdownTomorrow => 'Tomorrow';

  @override
  String countdownInDays(int days) {
    return 'In $days days';
  }

  @override
  String get gachaFlavorN => 'Common';

  @override
  String get gachaFlavorR => 'Rare';

  @override
  String get gachaFlavorSr => 'Super rare';

  @override
  String get gachaFlavorSsr => 'Legendary';

  @override
  String get batchDeleteTitle => 'Delete selected';

  @override
  String batchDeleteBody(int count) {
    return 'Delete $count items? Cannot undo.';
  }

  @override
  String deletedNItems(int count) {
    return 'Deleted $count items';
  }

  @override
  String get deleteItemTitle => 'Delete item';

  @override
  String deleteItemBody(String title) {
    return 'Delete “$title”? Cannot undo.';
  }

  @override
  String get deleted => 'Deleted';

  @override
  String get shelfOrderUpdated => 'Shelf order updated (manual sort)';

  @override
  String get pinnedToWatching => 'Pinned to Watching';

  @override
  String get pinnedToPriority => 'Pinned to Priority';

  @override
  String get unpinned => 'Unpinned';

  @override
  String movedToFolder(String name) {
    return 'Moved to “$name”';
  }

  @override
  String get openDetail => 'Open detail';

  @override
  String get setHomeHeroMenu => 'Set as home poster';

  @override
  String get setHomeHeroMenuHint =>
      'Doesn\'t change pin tiers · only the home hero';

  @override
  String get moveToFolder => 'Move to folder';

  @override
  String get pinToWatching => 'Pin to Watching';

  @override
  String get pinToPriority => 'Pin to Priority';

  @override
  String get checkedPinWatching => '✓ Watching';

  @override
  String get checkedPinPriority => '✓ Priority';

  @override
  String get removePin => 'Unpin';

  @override
  String get editRemark => 'Edit notes';

  @override
  String get deadlineAndReminders => 'Deadline & reminders';

  @override
  String get allTags => 'All tags';

  @override
  String get noTags => 'No tags';

  @override
  String get newFolderShort => 'New';

  @override
  String moveToTier(String tier) {
    return 'Move to $tier';
  }

  @override
  String movedToTier(String tier) {
    return 'Moved to $tier';
  }

  @override
  String pinListCount(int count) {
    return '$count · long-press to reorder';
  }

  @override
  String get pinListEmpty => 'No items yet';

  @override
  String pinListEmptyTitle(String tier) {
    return 'No $tier items yet';
  }

  @override
  String pinListEmptyHint(String tier) {
    return 'Use ⋮ on an item to pin to $tier';
  }

  @override
  String get backHome => 'Back home';

  @override
  String get deleteWorkTitle => 'Delete title';

  @override
  String deleteWorkBody(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get deadlineRemindTitle => 'Deadline & reminders';

  @override
  String get pick => 'Pick';

  @override
  String get change => 'Change';

  @override
  String get clearDeadline => 'Clear deadline';

  @override
  String get remindDaysLeft => 'Remind (days left until due)';

  @override
  String useGlobalRemind(String days) {
    return 'Use global settings ($days days)';
  }

  @override
  String get customRemindDays => 'Custom reminder days';

  @override
  String get noRemindThisItem => 'No reminders for this item';

  @override
  String setTotalUnitsTitle(String unit) {
    return 'Set total $unit';
  }

  @override
  String get totalHintEmptyUnknown => 'e.g. 12 (empty = unknown)';

  @override
  String get createAndMove => 'Create & move';

  @override
  String get folderNameHint => 'e.g. Winter season, commute manga';

  @override
  String get continueRecent => 'By recent progress';

  @override
  String get continueWithPins => 'Recent progress · includes pins';

  @override
  String get dragToReorderRight => 'Drag right handle to reorder';

  @override
  String get suggest => 'Suggest';

  @override
  String myScoreShort(String score) {
    return 'Me $score';
  }

  @override
  String get staleBadge => 'Stale';

  @override
  String get onShelf => 'On shelf';

  @override
  String get unrated => 'Unrated';

  @override
  String get addTagHint => 'Add tag then press Enter';

  @override
  String get reloadingDisk => 'Disk library detected, reloading…';

  @override
  String get healthFailLocal =>
      'Still can\'t reach /api/health — run proxy on 8080';

  @override
  String get healthFailCloud =>
      'This origin has no disk library API (static cloud = browser storage)';

  @override
  String get localDiskTitle => 'Local disk library';

  @override
  String get cloudBrowserTitle => 'Cloud browser storage';

  @override
  String get localDiskHelp =>
      'Proper local setup:\n1. flutter build web\n2. python proxy_server.py\n3. Open only http://127.0.0.1:8080\n\nflutter run on a random port falls back to browser Hive; clearing cache may wipe items.';

  @override
  String get cloudBrowserHelp =>
      'This URL is a static deploy (e.g. Cloudflare Pages).\n\nItems live in **this browser** (Hive / IndexedDB), not a shared cloud DB.\n\nPosters load via same-origin /proxy (Pages Function or local proxy).';

  @override
  String get goBackupSettings => 'Go to backup settings';

  @override
  String get gotIt => 'Got it';

  @override
  String get sandboxPortHint =>
      'Sandbox :8090 (todo_copy2) · production DB is :8080 — interaction experiments stay here';

  @override
  String get notConnectedDisk =>
      'Not connected to local disk library. Run python proxy_server.py and open http://127.0.0.1:8080 so items/goals survive cache clears.';

  @override
  String get browserDataRisk =>
      'Data is in this browser (not a shared cloud library). Clearing the site or switching devices may lose items — export backups regularly in Settings.';

  @override
  String get retryConnect => 'Retry connection';

  @override
  String get help => 'Help';

  @override
  String get backendServerTitle => 'Disk library (SQLite)';

  @override
  String get backendHiveTitle => 'Browser (Hive)';

  @override
  String get backendHiveDetail => 'Clearing site data wipes items and goals';

  @override
  String bootstrapFailed(String error, String stack) {
    return 'Startup failed\n\nAfter an app upgrade, try:\n1. Open in a private window, or\n2. Clear this site\'s data then reload\n   (F12 → Application → Clear site data)\n\nError:\n$error\n\n$stack';
  }

  @override
  String get bangumiVerifyFailed =>
      'Verification failed: check that the token is valid';

  @override
  String bangumiVerifyFailedDetail(String error) {
    return 'Verification failed: $error';
  }

  @override
  String bangumiImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get systemFolderLocked =>
      '“Completed” is a system folder and can\'t be renamed or deleted';

  @override
  String get goalPeriodDay => 'Today';

  @override
  String goalPeriodRolling(int days) {
    return 'Last $days days';
  }

  @override
  String get goalPeriodMonth => 'This month';

  @override
  String get goalPeriodYear => 'This year';

  @override
  String get themePackPaper => 'Paper';

  @override
  String get themePackNight => 'Night';

  @override
  String get themePackInk => 'Ink';

  @override
  String get themePackSakura => 'Sakura';

  @override
  String get themePackMori => 'Mori';

  @override
  String get themePackDune => 'Dune';
}
