import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'ACG To-Do'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get navCollection;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @upNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get upNext;

  /// No description provided for @openLibrary.
  ///
  /// In en, this message translates to:
  /// **'Open library'**
  String get openLibrary;

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @noInProgress.
  ///
  /// In en, this message translates to:
  /// **'Nothing in progress · browse the library'**
  String get noInProgress;

  /// No description provided for @watchingCount.
  ///
  /// In en, this message translates to:
  /// **'Watching {count}'**
  String watchingCount(int count);

  /// No description provided for @priorityCount.
  ///
  /// In en, this message translates to:
  /// **'Priority {count}'**
  String priorityCount(int count);

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected {count}'**
  String selectedCount(int count);

  /// No description provided for @addToShelf.
  ///
  /// In en, this message translates to:
  /// **'Add to shelf'**
  String get addToShelf;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @searchOnShelfHint.
  ///
  /// In en, this message translates to:
  /// **'Search your shelf…'**
  String get searchOnShelfHint;

  /// No description provided for @searchResultCount.
  ///
  /// In en, this message translates to:
  /// **'Search \"{query}\" · {count} items'**
  String searchResultCount(String query, int count);

  /// No description provided for @noMatchForQuery.
  ///
  /// In en, this message translates to:
  /// **'No titles match \"{query}\"'**
  String noMatchForQuery(String query);

  /// No description provided for @tryOtherKeywords.
  ///
  /// In en, this message translates to:
  /// **'Try other keywords or clear filters'**
  String get tryOtherKeywords;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @goAdd.
  ///
  /// In en, this message translates to:
  /// **'Add titles'**
  String get goAdd;

  /// No description provided for @folderEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'This shelf is empty'**
  String get folderEmptyTitle;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the shelf yet'**
  String get libraryEmptyTitle;

  /// No description provided for @folderEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Drag titles in, or move them via ⋮'**
  String get folderEmptyHint;

  /// No description provided for @libraryEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Search and pin your first poster'**
  String get libraryEmptyHint;

  /// No description provided for @goSearchAdd.
  ///
  /// In en, this message translates to:
  /// **'Search & add'**
  String get goSearchAdd;

  /// No description provided for @coverFlowLabel.
  ///
  /// In en, this message translates to:
  /// **'Cover Flow  ·  {current}/{total}'**
  String coverFlowLabel(int current, int total);

  /// No description provided for @todaysHero.
  ///
  /// In en, this message translates to:
  /// **'Today\'s hero'**
  String get todaysHero;

  /// No description provided for @posterGacha.
  ///
  /// In en, this message translates to:
  /// **'Gacha'**
  String get posterGacha;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @pinHero.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pinHero;

  /// No description provided for @heroPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get heroPinned;

  /// No description provided for @plusOne.
  ///
  /// In en, this message translates to:
  /// **'+1'**
  String get plusOne;

  /// No description provided for @prevPoster.
  ///
  /// In en, this message translates to:
  /// **'Previous poster'**
  String get prevPoster;

  /// No description provided for @nextPoster.
  ///
  /// In en, this message translates to:
  /// **'Next poster'**
  String get nextPoster;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageZh.
  ///
  /// In en, this message translates to:
  /// **'Traditional Chinese'**
  String get languageZh;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Default follows the system language'**
  String get languageSubtitle;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @switchToWall.
  ///
  /// In en, this message translates to:
  /// **'Poster wall'**
  String get switchToWall;

  /// No description provided for @switchToBookshelf.
  ///
  /// In en, this message translates to:
  /// **'Bookshelf'**
  String get switchToBookshelf;

  /// No description provided for @shelfStyleSpine.
  ///
  /// In en, this message translates to:
  /// **'Spine shelf · tap for cover bricks'**
  String get shelfStyleSpine;

  /// No description provided for @shelfStyleFace.
  ///
  /// In en, this message translates to:
  /// **'Cover shelf · tap for spines'**
  String get shelfStyleFace;

  /// No description provided for @heroEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add titles and this becomes today\'s hero'**
  String get heroEmptyHint;

  /// No description provided for @searchAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Search & add'**
  String get searchAndAdd;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @sectionStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get sectionStorage;

  /// No description provided for @sectionBangumi.
  ///
  /// In en, this message translates to:
  /// **'Bangumi account'**
  String get sectionBangumi;

  /// No description provided for @sectionGoals.
  ///
  /// In en, this message translates to:
  /// **'Progress goals'**
  String get sectionGoals;

  /// No description provided for @sectionTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get sectionTheme;

  /// No description provided for @sectionHomeLook.
  ///
  /// In en, this message translates to:
  /// **'Home appearance'**
  String get sectionHomeLook;

  /// No description provided for @sectionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get sectionSearch;

  /// No description provided for @sectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get sectionNotifications;

  /// No description provided for @sectionData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get sectionData;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// No description provided for @bangumiLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked: {username}'**
  String bangumiLinked(String username);

  /// No description provided for @bangumiTapUnlink.
  ///
  /// In en, this message translates to:
  /// **'Tap to unlink'**
  String get bangumiTapUnlink;

  /// No description provided for @tokenSaveToDisk.
  ///
  /// In en, this message translates to:
  /// **'Save token to disk library'**
  String get tokenSaveToDisk;

  /// No description provided for @tokenPersistOn.
  ///
  /// In en, this message translates to:
  /// **'Saved in library.db (survives clearing browser data)'**
  String get tokenPersistOn;

  /// No description provided for @tokenPersistOff.
  ///
  /// In en, this message translates to:
  /// **'Browser only by default; enable to also write to disk (opt-in)'**
  String get tokenPersistOff;

  /// No description provided for @tokenSavedToDisk.
  ///
  /// In en, this message translates to:
  /// **'Token saved to disk library'**
  String get tokenSavedToDisk;

  /// No description provided for @tokenBrowserOnly.
  ///
  /// In en, this message translates to:
  /// **'Token storage set back to browser only'**
  String get tokenBrowserOnly;

  /// No description provided for @importBangumiCollection.
  ///
  /// In en, this message translates to:
  /// **'Import my collection'**
  String get importBangumiCollection;

  /// No description provided for @importBangumiCollectionHint.
  ///
  /// In en, this message translates to:
  /// **'Import plan-to-watch / watching / completed from Bangumi'**
  String get importBangumiCollectionHint;

  /// No description provided for @bangumiTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Bangumi Token'**
  String get bangumiTokenLabel;

  /// No description provided for @bangumiTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your Access Token'**
  String get bangumiTokenHint;

  /// No description provided for @verifyAndLink.
  ///
  /// In en, this message translates to:
  /// **'Verify & link'**
  String get verifyAndLink;

  /// No description provided for @bangumiTokenHelp.
  ///
  /// In en, this message translates to:
  /// **'Get a token from bgm.tv settings'**
  String get bangumiTokenHelp;

  /// No description provided for @goalToday.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get goalToday;

  /// No description provided for @goalRolling.
  ///
  /// In en, this message translates to:
  /// **'Last {days}-day goal'**
  String goalRolling(int days);

  /// No description provided for @goalMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly goal'**
  String get goalMonth;

  /// No description provided for @goalYear.
  ///
  /// In en, this message translates to:
  /// **'Yearly goal'**
  String get goalYear;

  /// No description provided for @daysLabel.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get daysLabel;

  /// No description provided for @themeFollowSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system light/dark'**
  String get themeFollowSystem;

  /// No description provided for @themeSystemDetail.
  ///
  /// In en, this message translates to:
  /// **'Day: {light} · Night: {dark}'**
  String themeSystemDetail(String light, String dark);

  /// No description provided for @themeManualHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any theme to apply instantly'**
  String get themeManualHint;

  /// No description provided for @themeDayPacks.
  ///
  /// In en, this message translates to:
  /// **'Day themes'**
  String get themeDayPacks;

  /// No description provided for @themeNightPacks.
  ///
  /// In en, this message translates to:
  /// **'Night themes'**
  String get themeNightPacks;

  /// No description provided for @themeShowingNow.
  ///
  /// In en, this message translates to:
  /// **'Showing now: {label} (from system light/dark)'**
  String themeShowingNow(String label);

  /// No description provided for @posterSize.
  ///
  /// In en, this message translates to:
  /// **'Library poster size'**
  String get posterSize;

  /// No description provided for @densityGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get densityGallery;

  /// No description provided for @densityStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get densityStandard;

  /// No description provided for @densityCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get densityCompact;

  /// No description provided for @posterCrop.
  ///
  /// In en, this message translates to:
  /// **'Library poster crop'**
  String get posterCrop;

  /// No description provided for @fitCover.
  ///
  /// In en, this message translates to:
  /// **'Fill & crop'**
  String get fitCover;

  /// No description provided for @fitContain.
  ///
  /// In en, this message translates to:
  /// **'Fit whole'**
  String get fitContain;

  /// No description provided for @posterFitHint.
  ///
  /// In en, this message translates to:
  /// **'Affects library wall only. Home hero / gacha stay fill.'**
  String get posterFitHint;

  /// No description provided for @homeHeroSetting.
  ///
  /// In en, this message translates to:
  /// **'Home hero poster'**
  String get homeHeroSetting;

  /// No description provided for @heroModeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get heroModeDaily;

  /// No description provided for @heroModePinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get heroModePinned;

  /// No description provided for @heroModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get heroModeOff;

  /// No description provided for @heroModeHint.
  ///
  /// In en, this message translates to:
  /// **'Pin: home hero pin button or gacha “set as home poster”. Arrows/swipe only browse; they don\'t change pin tiers.'**
  String get heroModeHint;

  /// No description provided for @funMode.
  ///
  /// In en, this message translates to:
  /// **'Fun mode'**
  String get funMode;

  /// No description provided for @funModeHint.
  ///
  /// In en, this message translates to:
  /// **'Master switch: +1 hit FX / COMBO / home particles. Off = light toast only for +1.'**
  String get funModeHint;

  /// No description provided for @funParticles.
  ///
  /// In en, this message translates to:
  /// **'Fun particles'**
  String get funParticles;

  /// No description provided for @funParticlesOn.
  ///
  /// In en, this message translates to:
  /// **'Light particles on home hero (petals / stardust); OS reduce-motion forces off'**
  String get funParticlesOn;

  /// No description provided for @funParticlesNeedFun.
  ///
  /// In en, this message translates to:
  /// **'Turn on Fun mode first'**
  String get funParticlesNeedFun;

  /// No description provided for @searchT2s.
  ///
  /// In en, this message translates to:
  /// **'Bangumi search trad→simp'**
  String get searchT2s;

  /// No description provided for @searchT2sHint.
  ///
  /// In en, this message translates to:
  /// **'Convert Traditional keywords to Simplified before search'**
  String get searchT2sHint;

  /// No description provided for @titleS2t.
  ///
  /// In en, this message translates to:
  /// **'Title simp→trad'**
  String get titleS2t;

  /// No description provided for @titleS2tHint.
  ///
  /// In en, this message translates to:
  /// **'Convert Simplified titles to Traditional when adding and displaying'**
  String get titleS2tHint;

  /// No description provided for @migrateHiveToServer.
  ///
  /// In en, this message translates to:
  /// **'Upload browser data to disk library'**
  String get migrateHiveToServer;

  /// No description provided for @migrateHiveDetail.
  ///
  /// In en, this message translates to:
  /// **'Hive items {items} · folders {folders} → library.db'**
  String migrateHiveDetail(int items, int folders);

  /// No description provided for @migrateHiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'No browser items to migrate'**
  String get migrateHiveEmpty;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get exportBackup;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get importBackup;

  /// No description provided for @importBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Merge another origin\'s library, or restore JSON'**
  String get importBackupHint;

  /// No description provided for @clearLocalItems.
  ///
  /// In en, this message translates to:
  /// **'Clear local items'**
  String get clearLocalItems;

  /// No description provided for @clearLocalItemsServerHint.
  ///
  /// In en, this message translates to:
  /// **'Delete all items in the disk library (folders kept)'**
  String get clearLocalItemsServerHint;

  /// No description provided for @clearLocalItemsHiveHint.
  ///
  /// In en, this message translates to:
  /// **'Delete all items in this browser origin (folders kept)'**
  String get clearLocalItemsHiveHint;

  /// No description provided for @clearLocalItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear local items?'**
  String get clearLocalItemsTitle;

  /// No description provided for @clearLocalItemsServerBody.
  ///
  /// In en, this message translates to:
  /// **'Deletes all items in the disk library (SQLite). Cannot undo. Export a backup first.'**
  String get clearLocalItemsServerBody;

  /// No description provided for @clearLocalItemsHiveBody.
  ///
  /// In en, this message translates to:
  /// **'Deletes all items under this browser origin. Cannot undo. Export a backup first.'**
  String get clearLocalItemsHiveBody;

  /// No description provided for @clearedLocalItems.
  ///
  /// In en, this message translates to:
  /// **'Local items cleared'**
  String get clearedLocalItems;

  /// No description provided for @dataSources.
  ///
  /// In en, this message translates to:
  /// **'Data sources'**
  String get dataSources;

  /// No description provided for @dataSourcesValue.
  ///
  /// In en, this message translates to:
  /// **'AniList / Bangumi'**
  String get dataSourcesValue;

  /// No description provided for @openSource.
  ///
  /// In en, this message translates to:
  /// **'Open source'**
  String get openSource;

  /// No description provided for @openSourceHint.
  ///
  /// In en, this message translates to:
  /// **'GitHub · Apache-2.0 · pxxpkm/acg-todo-sandbox'**
  String get openSourceHint;

  /// No description provided for @openSourceLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'View on GitHub'**
  String get openSourceLinkLabel;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @hardReload.
  ///
  /// In en, this message translates to:
  /// **'Force reload'**
  String get hardReload;

  /// No description provided for @hardReloadHint.
  ///
  /// In en, this message translates to:
  /// **'Clear Service Worker / cache then reload (if UI looks stale after updates)'**
  String get hardReloadHint;

  /// No description provided for @hardReloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Force reload?'**
  String get hardReloadTitle;

  /// No description provided for @hardReloadBody.
  ///
  /// In en, this message translates to:
  /// **'Unregisters the Service Worker, clears Cache Storage, then reloads. Your library data is not deleted.'**
  String get hardReloadBody;

  /// No description provided for @hardReloadConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get hardReloadConfirm;

  /// No description provided for @backupNeverExported.
  ///
  /// In en, this message translates to:
  /// **'Download JSON (items, folders, goals) · not exported yet{hiveHint}'**
  String backupNeverExported(String hiveHint);

  /// No description provided for @backupLastExported.
  ///
  /// In en, this message translates to:
  /// **'Last {stamp}{stale}{hiveHint}'**
  String backupLastExported(String stamp, String stale, String hiveHint);

  /// No description provided for @backupStaleHint.
  ///
  /// In en, this message translates to:
  /// **' · consider re-exporting'**
  String get backupStaleHint;

  /// No description provided for @backupHiveHint.
  ///
  /// In en, this message translates to:
  /// **' · Hive browser library'**
  String get backupHiveHint;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @collectionHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a folder to open the library; long-press to rename or delete.'**
  String get collectionHint;

  /// No description provided for @newFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get newFolder;

  /// No description provided for @folderCreated.
  ///
  /// In en, this message translates to:
  /// **'Created “{name}”'**
  String folderCreated(String name);

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @deleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete folder'**
  String get deleteFolder;

  /// No description provided for @deleteFolderItemsUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Items return to Uncategorized'**
  String get deleteFolderItemsUncategorized;

  /// No description provided for @deleteFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete folder?'**
  String get deleteFolderTitle;

  /// No description provided for @deleteFolderBody.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be deleted; items inside return to Uncategorized.'**
  String deleteFolderBody(String name);

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @noFoldersYet.
  ///
  /// In en, this message translates to:
  /// **'No folders yet'**
  String get noFoldersYet;

  /// No description provided for @noFoldersHint.
  ///
  /// In en, this message translates to:
  /// **'Create folders to organize titles, or search and add first.'**
  String get noFoldersHint;

  /// No description provided for @addFolder.
  ///
  /// In en, this message translates to:
  /// **'Add folder'**
  String get addFolder;

  /// No description provided for @searchAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Search & add'**
  String get searchAddTitle;

  /// No description provided for @batch.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get batch;

  /// No description provided for @manual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manual;

  /// No description provided for @searchCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Search {category}…'**
  String searchCategoryHint(String category);

  /// No description provided for @convertedToSimp.
  ///
  /// In en, this message translates to:
  /// **'Searching Simplified: {query}'**
  String convertedToSimp(String query);

  /// No description provided for @anilistNoGames.
  ///
  /// In en, this message translates to:
  /// **'AniList does not support games'**
  String get anilistNoGames;

  /// No description provided for @anilistNoGamesHint.
  ///
  /// In en, this message translates to:
  /// **'Switch to Bangumi, or create manually'**
  String get anilistNoGamesHint;

  /// No description provided for @manualCreate.
  ///
  /// In en, this message translates to:
  /// **'Create manually'**
  String get manualCreate;

  /// No description provided for @typeToSearch.
  ///
  /// In en, this message translates to:
  /// **'Type a keyword to search'**
  String get typeToSearch;

  /// No description provided for @typeToSearchHint.
  ///
  /// In en, this message translates to:
  /// **'You can add many without leaving this page'**
  String get typeToSearchHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @noResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try other keywords, or create manually'**
  String get noResultsHint;

  /// No description provided for @itemAdded.
  ///
  /// In en, this message translates to:
  /// **'Added “{title}”'**
  String itemAdded(String title);

  /// No description provided for @itemAlreadyInList.
  ///
  /// In en, this message translates to:
  /// **'“{title}” is already on the list'**
  String itemAlreadyInList(String title);

  /// No description provided for @gachaCloseBarrier.
  ///
  /// In en, this message translates to:
  /// **'Close gacha'**
  String get gachaCloseBarrier;

  /// No description provided for @gachaRolling.
  ///
  /// In en, this message translates to:
  /// **'Rolling…'**
  String get gachaRolling;

  /// No description provided for @gachaSsrTitle.
  ///
  /// In en, this message translates to:
  /// **'SSR! Today\'s fate poster'**
  String get gachaSsrTitle;

  /// No description provided for @gachaGotIt.
  ///
  /// In en, this message translates to:
  /// **'You got it!'**
  String get gachaGotIt;

  /// No description provided for @gachaFunOnly.
  ///
  /// In en, this message translates to:
  /// **'For fun · doesn\'t change pins'**
  String get gachaFunOnly;

  /// No description provided for @gachaRarityLine.
  ///
  /// In en, this message translates to:
  /// **'{label} · {flavor} · fun only, no pin change'**
  String gachaRarityLine(String label, String flavor);

  /// No description provided for @gachaAgain.
  ///
  /// In en, this message translates to:
  /// **'Roll again'**
  String get gachaAgain;

  /// No description provided for @gachaOpenItem.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get gachaOpenItem;

  /// No description provided for @gachaSetHomeHero.
  ///
  /// In en, this message translates to:
  /// **'Set as home poster'**
  String get gachaSetHomeHero;

  /// No description provided for @setAsHomeHero.
  ///
  /// In en, this message translates to:
  /// **'Set “{title}” as home poster'**
  String setAsHomeHero(String title);

  /// No description provided for @heroUnpinnedDaily.
  ///
  /// In en, this message translates to:
  /// **'Back to daily hero'**
  String get heroUnpinnedDaily;

  /// No description provided for @heroPinnedSnack.
  ///
  /// In en, this message translates to:
  /// **'Set “{title}” as home poster'**
  String heroPinnedSnack(String title);

  /// No description provided for @todayProgressShort.
  ///
  /// In en, this message translates to:
  /// **'Today {current}/{target}'**
  String todayProgressShort(int current, int target);

  /// No description provided for @resetTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset today\'s progress?'**
  String get resetTodayTitle;

  /// No description provided for @resetTodayBody.
  ///
  /// In en, this message translates to:
  /// **'Zeros today\'s accumulated progress.\nMonth / rolling / year goals are not cleared.'**
  String get resetTodayBody;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @todayProgressReset.
  ///
  /// In en, this message translates to:
  /// **'Today\'s progress reset to zero'**
  String get todayProgressReset;

  /// No description provided for @noGoalsSet.
  ///
  /// In en, this message translates to:
  /// **'No goals configured yet'**
  String get noGoalsSet;

  /// No description provided for @todayProgress.
  ///
  /// In en, this message translates to:
  /// **'Today\'s progress'**
  String get todayProgress;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @resetToday.
  ///
  /// In en, this message translates to:
  /// **'Reset today'**
  String get resetToday;

  /// No description provided for @todayGoalDone.
  ///
  /// In en, this message translates to:
  /// **'Daily goal complete'**
  String get todayGoalDone;

  /// No description provided for @remainingUnits.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String remainingUnits(int count);

  /// No description provided for @suggestedNext.
  ///
  /// In en, this message translates to:
  /// **'Suggested next'**
  String get suggestedNext;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @sortManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get sortManual;

  /// No description provided for @sortDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get sortDeadline;

  /// No description provided for @sortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get sortUpdated;

  /// No description provided for @sortCreated.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get sortCreated;

  /// No description provided for @sortTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get sortTitle;

  /// No description provided for @sortSiteScore.
  ///
  /// In en, this message translates to:
  /// **'Site score'**
  String get sortSiteScore;

  /// No description provided for @sortMyScore.
  ///
  /// In en, this message translates to:
  /// **'My score'**
  String get sortMyScore;

  /// No description provided for @sortProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get sortProgress;

  /// No description provided for @sortAscending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortDescending;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @sortMenuHeader.
  ///
  /// In en, this message translates to:
  /// **'Sort · {mode} · {dir}'**
  String sortMenuHeader(String mode, String dir);

  /// No description provided for @pinWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get pinWatching;

  /// No description provided for @pinPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get pinPriority;

  /// No description provided for @pinNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get pinNone;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusDropped.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get statusDropped;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @notifMaster.
  ///
  /// In en, this message translates to:
  /// **'All reminders'**
  String get notifMaster;

  /// No description provided for @notifMasterHint.
  ///
  /// In en, this message translates to:
  /// **'When off, no new reminders are created'**
  String get notifMasterHint;

  /// No description provided for @notifDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline reminders'**
  String get notifDeadline;

  /// No description provided for @notifDeadlineHint.
  ///
  /// In en, this message translates to:
  /// **'Fire by the “days left” chips below'**
  String get notifDeadlineHint;

  /// No description provided for @notifOffsetLabel.
  ///
  /// In en, this message translates to:
  /// **'Remind when days left'**
  String get notifOffsetLabel;

  /// No description provided for @notifDayZero.
  ///
  /// In en, this message translates to:
  /// **'Due day'**
  String get notifDayZero;

  /// No description provided for @notifDaysN.
  ///
  /// In en, this message translates to:
  /// **'{days} d'**
  String notifDaysN(int days);

  /// No description provided for @notifOverdueAlso.
  ///
  /// In en, this message translates to:
  /// **'Also remind when overdue'**
  String get notifOverdueAlso;

  /// No description provided for @notifStale.
  ///
  /// In en, this message translates to:
  /// **'Stale progress'**
  String get notifStale;

  /// No description provided for @notifStaleHint.
  ///
  /// In en, this message translates to:
  /// **'No progress for more than {days} days'**
  String notifStaleHint(int days);

  /// No description provided for @notifStaleDays.
  ///
  /// In en, this message translates to:
  /// **'Stale days'**
  String get notifStaleDays;

  /// No description provided for @notifDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reminder'**
  String get notifDailyGoal;

  /// No description provided for @notifDailyGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Remind once a day when under target'**
  String get notifDailyGoalHint;

  /// No description provided for @browserNotifications.
  ///
  /// In en, this message translates to:
  /// **'Browser notifications'**
  String get browserNotifications;

  /// No description provided for @browserAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get browserAllow;

  /// No description provided for @browserPermResult.
  ///
  /// In en, this message translates to:
  /// **'Permission: {status}'**
  String browserPermResult(String status);

  /// No description provided for @browserNotifHint.
  ///
  /// In en, this message translates to:
  /// **'Web: reminders go to the in-app inbox; after Allow you may also get system toasts. No background push when the tab is closed.'**
  String get browserNotifHint;

  /// No description provided for @runReminderCheck.
  ///
  /// In en, this message translates to:
  /// **'Check reminders now'**
  String get runReminderCheck;

  /// No description provided for @runReminderCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Generate notifications from current items and goals'**
  String get runReminderCheckHint;

  /// No description provided for @noNewReminders.
  ///
  /// In en, this message translates to:
  /// **'No new reminders'**
  String get noNewReminders;

  /// No description provided for @newRemindersCount.
  ///
  /// In en, this message translates to:
  /// **'Added {count} reminders'**
  String newRemindersCount(int count);

  /// No description provided for @browserPermGranted.
  ///
  /// In en, this message translates to:
  /// **'System notifications allowed'**
  String get browserPermGranted;

  /// No description provided for @browserPermDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied (inbox still works)'**
  String get browserPermDenied;

  /// No description provided for @browserPermDefault.
  ///
  /// In en, this message translates to:
  /// **'Permission not requested yet'**
  String get browserPermDefault;

  /// No description provided for @browserPermUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported'**
  String get browserPermUnsupported;

  /// No description provided for @itemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found'**
  String get itemNotFound;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get editItem;

  /// No description provided for @remindOff.
  ///
  /// In en, this message translates to:
  /// **'No reminders'**
  String get remindOff;

  /// No description provided for @remindCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom {offsets}'**
  String remindCustom(String offsets);

  /// No description provided for @remindGlobal.
  ///
  /// In en, this message translates to:
  /// **'Use global reminder days'**
  String get remindGlobal;

  /// No description provided for @pinAction.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pinAction;

  /// No description provided for @unpinAction.
  ///
  /// In en, this message translates to:
  /// **'Don\'t pin'**
  String get unpinAction;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @myScore.
  ///
  /// In en, this message translates to:
  /// **'My score'**
  String get myScore;

  /// No description provided for @myScoreValue.
  ///
  /// In en, this message translates to:
  /// **'Mine {score}'**
  String myScoreValue(String score);

  /// No description provided for @noDeadline.
  ///
  /// In en, this message translates to:
  /// **'No deadline'**
  String get noDeadline;

  /// No description provided for @sectionSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get sectionSummary;

  /// No description provided for @sectionTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get sectionTags;

  /// No description provided for @sectionNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get sectionNotes;

  /// No description provided for @expand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get expand;

  /// No description provided for @collapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get collapse;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Progress notes, links, thoughts…'**
  String get notesHint;

  /// No description provided for @addedOn.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String addedOn(String date);

  /// No description provided for @completedOn.
  ///
  /// In en, this message translates to:
  /// **'Done {date}'**
  String completedOn(String date);

  /// No description provided for @folder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get folder;

  /// No description provided for @deadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get deadline;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get markComplete;

  /// No description provided for @uncomplete.
  ///
  /// In en, this message translates to:
  /// **'Undo complete'**
  String get uncomplete;

  /// No description provided for @setTotalFirst.
  ///
  /// In en, this message translates to:
  /// **'Set total first'**
  String get setTotalFirst;

  /// No description provided for @lastProgressToday.
  ///
  /// In en, this message translates to:
  /// **'Last progress · today'**
  String get lastProgressToday;

  /// No description provided for @lastProgressYesterday.
  ///
  /// In en, this message translates to:
  /// **'Last progress · yesterday'**
  String get lastProgressYesterday;

  /// No description provided for @lastProgressDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Last progress · {days}d ago'**
  String lastProgressDaysAgo(int days);

  /// No description provided for @lastProgressOn.
  ///
  /// In en, this message translates to:
  /// **'Last progress · {date}'**
  String lastProgressOn(String date);

  /// No description provided for @editTotal.
  ///
  /// In en, this message translates to:
  /// **'Edit total'**
  String get editTotal;

  /// No description provided for @setTotal.
  ///
  /// In en, this message translates to:
  /// **'Set total'**
  String get setTotal;

  /// No description provided for @totalUnknown.
  ///
  /// In en, this message translates to:
  /// **'Total unknown · set on the right'**
  String get totalUnknown;

  /// No description provided for @totalUnknownSlider.
  ///
  /// In en, this message translates to:
  /// **'Total unknown · set on the right to use the slider'**
  String get totalUnknownSlider;

  /// No description provided for @bookmarkAt.
  ///
  /// In en, this message translates to:
  /// **'Bookmark {units}'**
  String bookmarkAt(int units);

  /// No description provided for @setBookmark.
  ///
  /// In en, this message translates to:
  /// **'Set bookmark'**
  String get setBookmark;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title is required'**
  String get titleRequired;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit (ep/vol/ch…)'**
  String get unitLabel;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @pinLevel.
  ///
  /// In en, this message translates to:
  /// **'Pin level'**
  String get pinLevel;

  /// No description provided for @myScoreWithValue.
  ///
  /// In en, this message translates to:
  /// **'My score: {value}'**
  String myScoreWithValue(String value);

  /// No description provided for @myScoreUnrated.
  ///
  /// In en, this message translates to:
  /// **'My score: none'**
  String get myScoreUnrated;

  /// No description provided for @clearScore.
  ///
  /// In en, this message translates to:
  /// **'Clear score'**
  String get clearScore;

  /// No description provided for @siteScoreReadonly.
  ///
  /// In en, this message translates to:
  /// **'Site score ★ {score} (read-only)'**
  String siteScoreReadonly(String score);

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @manualCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create manually'**
  String get manualCreateTitle;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @titleRequiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get titleRequiredLabel;

  /// No description provided for @titleHint.
  ///
  /// In en, this message translates to:
  /// **'Title name'**
  String get titleHint;

  /// No description provided for @posterUrlOptional.
  ///
  /// In en, this message translates to:
  /// **'Poster image URL (optional)'**
  String get posterUrlOptional;

  /// No description provided for @totalUnitsOptional.
  ///
  /// In en, this message translates to:
  /// **'Total {unit} (optional)'**
  String totalUnitsOptional(String unit);

  /// No description provided for @totalUnitsPercentOptional.
  ///
  /// In en, this message translates to:
  /// **'Total (percent, optional)'**
  String get totalUnitsPercentOptional;

  /// No description provided for @example12.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12'**
  String get example12;

  /// No description provided for @deadlineOptional.
  ///
  /// In en, this message translates to:
  /// **'Deadline (optional)'**
  String get deadlineOptional;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @createItem.
  ///
  /// In en, this message translates to:
  /// **'Create item'**
  String get createItem;

  /// No description provided for @batchAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Batch add'**
  String get batchAddTitle;

  /// No description provided for @batchHint.
  ///
  /// In en, this message translates to:
  /// **'One title per line, max 30\ne.g.\nMushoku Tensei\nThe Apothecary Diaries\n…'**
  String get batchHint;

  /// No description provided for @previewSearch.
  ///
  /// In en, this message translates to:
  /// **'Preview search'**
  String get previewSearch;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searching;

  /// No description provided for @backToEdit.
  ///
  /// In en, this message translates to:
  /// **'Back to edit'**
  String get backToEdit;

  /// No description provided for @adding.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get adding;

  /// No description provided for @addNItems.
  ///
  /// In en, this message translates to:
  /// **'Add {count}'**
  String addNItems(int count);

  /// No description provided for @noItemsToAdd.
  ///
  /// In en, this message translates to:
  /// **'Nothing to add'**
  String get noItemsToAdd;

  /// No description provided for @addedNSkippedDupes.
  ///
  /// In en, this message translates to:
  /// **'Added {count} (skipped duplicates)'**
  String addedNSkippedDupes(int count);

  /// No description provided for @errorNoResult.
  ///
  /// In en, this message translates to:
  /// **'No result'**
  String get errorNoResult;

  /// No description provided for @errorAlreadyInList.
  ///
  /// In en, this message translates to:
  /// **'Already listed'**
  String get errorAlreadyInList;

  /// No description provided for @errorSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed'**
  String get errorSearchFailed;

  /// No description provided for @importCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Import collection'**
  String get importCollectionTitle;

  /// No description provided for @importN.
  ///
  /// In en, this message translates to:
  /// **'Import ({count})'**
  String importN(int count);

  /// No description provided for @importNItems.
  ///
  /// In en, this message translates to:
  /// **'Import {count} items'**
  String importNItems(int count);

  /// No description provided for @classification.
  ///
  /// In en, this message translates to:
  /// **'Status group'**
  String get classification;

  /// No description provided for @emptyCollectionGroup.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this group'**
  String get emptyCollectionGroup;

  /// No description provided for @bgmWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get bgmWatching;

  /// No description provided for @bgmPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan to watch'**
  String get bgmPlan;

  /// No description provided for @bgmCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get bgmCompleted;

  /// No description provided for @bgmOnHold.
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get bgmOnHold;

  /// No description provided for @bgmDropped.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get bgmDropped;

  /// No description provided for @alreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Already exists'**
  String get alreadyExists;

  /// No description provided for @epsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} eps'**
  String epsCount(int count);

  /// No description provided for @errorNoToken.
  ///
  /// In en, this message translates to:
  /// **'No token'**
  String get errorNoToken;

  /// No description provided for @errorLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Load failed: {error}'**
  String errorLoadFailed(String error);

  /// No description provided for @errorImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String errorImportFailed(String error);

  /// No description provided for @importedNItems.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} items'**
  String importedNItems(int count);

  /// No description provided for @notificationsCenter.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsCenter;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @filterDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get filterDailyGoal;

  /// No description provided for @filterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get filterOverdue;

  /// No description provided for @filterStale.
  ///
  /// In en, this message translates to:
  /// **'Stale'**
  String get filterStale;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get dueTomorrow;

  /// No description provided for @dueInNDays.
  ///
  /// In en, this message translates to:
  /// **'Due in {days} days'**
  String dueInNDays(int days);

  /// No description provided for @dailyGoalIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Daily goal not met'**
  String get dailyGoalIncomplete;

  /// No description provided for @overdueLabel.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdueLabel;

  /// No description provided for @staleMessage.
  ///
  /// In en, this message translates to:
  /// **'Progress stalled — time to move'**
  String get staleMessage;

  /// No description provided for @dailyGoalNotMet.
  ///
  /// In en, this message translates to:
  /// **'Haven\'t hit today\'s unit goal yet'**
  String get dailyGoalNotMet;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @checkNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get checkNow;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @onboardWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to ACG To-Do'**
  String get onboardWelcomeTitle;

  /// No description provided for @onboardWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Track Anime, Manga, Light Novels, and Games'**
  String get onboardWelcomeBody;

  /// No description provided for @onboardProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress tracking'**
  String get onboardProgressTitle;

  /// No description provided for @onboardProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Log episodes watched, chapters read, or game completion %'**
  String get onboardProgressBody;

  /// No description provided for @onboardDeadlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Don\'t miss deadlines'**
  String get onboardDeadlineTitle;

  /// No description provided for @onboardDeadlineBody.
  ///
  /// In en, this message translates to:
  /// **'Set target dates and get reminders as they approach'**
  String get onboardDeadlineBody;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'Goal progress'**
  String get goalProgress;

  /// No description provided for @goalProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Only clears goal totals (today/rolling/month/year), not item units.'**
  String get goalProgressHint;

  /// No description provided for @resetAllGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset all goal progress?'**
  String get resetAllGoalsTitle;

  /// No description provided for @resetAllGoalsBody.
  ///
  /// In en, this message translates to:
  /// **'Clears goal totals for every day. Item progress is unchanged.'**
  String get resetAllGoalsBody;

  /// No description provided for @resetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get resetAll;

  /// No description provided for @categoryDistribution.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get categoryDistribution;

  /// No description provided for @last14Days.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get last14Days;

  /// No description provided for @statsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add items to see stats'**
  String get statsEmpty;

  /// No description provided for @goalsNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'No goals enabled'**
  String get goalsNotEnabled;

  /// No description provided for @resetPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset {label} progress?'**
  String resetPeriodTitle(String label);

  /// No description provided for @resetPeriodBody.
  ///
  /// In en, this message translates to:
  /// **'Only clears goal totals for “{label}”. Item units stay the same.'**
  String resetPeriodBody(String label);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @resetPeriodTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reset {label}'**
  String resetPeriodTooltip(String label);

  /// No description provided for @goalsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Goal progress reset'**
  String get goalsResetDone;

  /// No description provided for @importBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get importBackupTitle;

  /// No description provided for @importBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Merge another origin\'s library, or restore a JSON backup.'**
  String get importBackupDesc;

  /// No description provided for @pickJsonFile.
  ///
  /// In en, this message translates to:
  /// **'Choose JSON file'**
  String get pickJsonFile;

  /// No description provided for @parsePasted.
  ///
  /// In en, this message translates to:
  /// **'Parse pasted JSON'**
  String get parsePasted;

  /// No description provided for @pasteJsonHint.
  ///
  /// In en, this message translates to:
  /// **'Or paste backup JSON here…'**
  String get pasteJsonHint;

  /// No description provided for @mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get mode;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @mergeProgressKeepGoals.
  ///
  /// In en, this message translates to:
  /// **'Also merge daily progress (keep local goal settings)'**
  String get mergeProgressKeepGoals;

  /// No description provided for @restoreGoalsAndProgress.
  ///
  /// In en, this message translates to:
  /// **'Also restore goals and progress settings'**
  String get restoreGoalsAndProgress;

  /// No description provided for @previewWriteN.
  ///
  /// In en, this message translates to:
  /// **'Will write {count} items'**
  String previewWriteN(int count);

  /// No description provided for @previewMergeDetail.
  ///
  /// In en, this message translates to:
  /// **'Add {added} · update {merged} · unchanged {unchanged} · new folders {folders}'**
  String previewMergeDetail(int added, int merged, int unchanged, int folders);

  /// No description provided for @confirmImport.
  ///
  /// In en, this message translates to:
  /// **'Confirm import'**
  String get confirmImport;

  /// No description provided for @replaceLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace local data?'**
  String get replaceLocalTitle;

  /// No description provided for @replaceLocalBody.
  ///
  /// In en, this message translates to:
  /// **'Clears all local items then writes the backup. Cannot undo. Continue?'**
  String get replaceLocalBody;

  /// No description provided for @confirmReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get confirmReplace;

  /// No description provided for @restoredN.
  ///
  /// In en, this message translates to:
  /// **'Restored: {count} items'**
  String restoredN(int count);

  /// No description provided for @mergedN.
  ///
  /// In en, this message translates to:
  /// **'Merged: added {added}, updated {merged}'**
  String mergedN(int added, int merged);

  /// No description provided for @errorReadBackup.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read backup: {error}'**
  String errorReadBackup(String error);

  /// No description provided for @errorPickFile.
  ///
  /// In en, this message translates to:
  /// **'File pick failed: {error}'**
  String errorPickFile(String error);

  /// No description provided for @errorPasteEmpty.
  ///
  /// In en, this message translates to:
  /// **'Paste JSON first'**
  String get errorPasteEmpty;

  /// No description provided for @errorImportGeneric.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String errorImportGeneric(String error);

  /// No description provided for @downloadedName.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {name}'**
  String downloadedName(String name);

  /// No description provided for @downloadFailedCopied.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download file; full JSON copied to clipboard'**
  String get downloadFailedCopied;

  /// No description provided for @migrateTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload browser data to disk'**
  String get migrateTitle;

  /// No description provided for @migrateDesc.
  ///
  /// In en, this message translates to:
  /// **'Merge IndexedDB (Hive) items into library.db.'**
  String get migrateDesc;

  /// No description provided for @migrateCounts.
  ///
  /// In en, this message translates to:
  /// **'Browser: items {hiveItems} · folders {hiveFolders}\nDisk: items {diskItems} · folders {diskFolders}'**
  String migrateCounts(
    String hiveItems,
    String hiveFolders,
    int diskItems,
    int diskFolders,
  );

  /// No description provided for @mergeDailyProgress.
  ///
  /// In en, this message translates to:
  /// **'Also merge daily progress'**
  String get mergeDailyProgress;

  /// No description provided for @overwriteGoalsUi.
  ///
  /// In en, this message translates to:
  /// **'Overwrite goals / appearance (use browser copy)'**
  String get overwriteGoalsUi;

  /// No description provided for @confirmMigrate.
  ///
  /// In en, this message translates to:
  /// **'Confirm migrate'**
  String get confirmMigrate;

  /// No description provided for @replaceDiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace disk library?'**
  String get replaceDiskTitle;

  /// No description provided for @replaceDiskBody.
  ///
  /// In en, this message translates to:
  /// **'Overwrites disk items with browser data. Cannot undo. Export a backup first.'**
  String get replaceDiskBody;

  /// No description provided for @migratedReplaceN.
  ///
  /// In en, this message translates to:
  /// **'Disk replaced: {count} items'**
  String migratedReplaceN(int count);

  /// No description provided for @errorHiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'Browser (Hive) has no items or folders to migrate'**
  String get errorHiveEmpty;

  /// No description provided for @errorReadHive.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read browser data: {error}'**
  String errorReadHive(String error);

  /// No description provided for @errorMigrateFailed.
  ///
  /// In en, this message translates to:
  /// **'Migrate failed: {error}'**
  String errorMigrateFailed(String error);

  /// No description provided for @previewMigrateWrite.
  ///
  /// In en, this message translates to:
  /// **'Will write {count} items'**
  String previewMigrateWrite(int count);

  /// No description provided for @previewMigrateMerge.
  ///
  /// In en, this message translates to:
  /// **'Add {added} · update {merged} · new folders {folders}'**
  String previewMigrateMerge(int added, int merged, int folders);

  /// No description provided for @unitEp.
  ///
  /// In en, this message translates to:
  /// **'ep'**
  String get unitEp;

  /// No description provided for @unitCh.
  ///
  /// In en, this message translates to:
  /// **'ch'**
  String get unitCh;

  /// No description provided for @unitVol.
  ///
  /// In en, this message translates to:
  /// **'vol'**
  String get unitVol;

  /// No description provided for @countdownOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get countdownOverdue;

  /// No description provided for @countdownToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get countdownToday;

  /// No description provided for @countdownTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get countdownTomorrow;

  /// No description provided for @countdownInDays.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String countdownInDays(int days);

  /// No description provided for @gachaFlavorN.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get gachaFlavorN;

  /// No description provided for @gachaFlavorR.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get gachaFlavorR;

  /// No description provided for @gachaFlavorSr.
  ///
  /// In en, this message translates to:
  /// **'Super rare'**
  String get gachaFlavorSr;

  /// No description provided for @gachaFlavorSsr.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get gachaFlavorSsr;

  /// No description provided for @batchDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete selected'**
  String get batchDeleteTitle;

  /// No description provided for @batchDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} items? Cannot undo.'**
  String batchDeleteBody(int count);

  /// No description provided for @deletedNItems.
  ///
  /// In en, this message translates to:
  /// **'Deleted {count} items'**
  String deletedNItems(int count);

  /// No description provided for @deleteItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete item'**
  String get deleteItemTitle;

  /// No description provided for @deleteItemBody.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”? Cannot undo.'**
  String deleteItemBody(String title);

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @shelfOrderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Shelf order updated (manual sort)'**
  String get shelfOrderUpdated;

  /// No description provided for @pinnedToWatching.
  ///
  /// In en, this message translates to:
  /// **'Pinned to Watching'**
  String get pinnedToWatching;

  /// No description provided for @pinnedToPriority.
  ///
  /// In en, this message translates to:
  /// **'Pinned to Priority'**
  String get pinnedToPriority;

  /// No description provided for @unpinned.
  ///
  /// In en, this message translates to:
  /// **'Unpinned'**
  String get unpinned;

  /// No description provided for @movedToFolder.
  ///
  /// In en, this message translates to:
  /// **'Moved to “{name}”'**
  String movedToFolder(String name);

  /// No description provided for @openDetail.
  ///
  /// In en, this message translates to:
  /// **'Open detail'**
  String get openDetail;

  /// No description provided for @setHomeHeroMenu.
  ///
  /// In en, this message translates to:
  /// **'Set as home poster'**
  String get setHomeHeroMenu;

  /// No description provided for @setHomeHeroMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t change pin tiers · only the home hero'**
  String get setHomeHeroMenuHint;

  /// No description provided for @moveToFolder.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get moveToFolder;

  /// No description provided for @pinToWatching.
  ///
  /// In en, this message translates to:
  /// **'Pin to Watching'**
  String get pinToWatching;

  /// No description provided for @pinToPriority.
  ///
  /// In en, this message translates to:
  /// **'Pin to Priority'**
  String get pinToPriority;

  /// No description provided for @checkedPinWatching.
  ///
  /// In en, this message translates to:
  /// **'✓ Watching'**
  String get checkedPinWatching;

  /// No description provided for @checkedPinPriority.
  ///
  /// In en, this message translates to:
  /// **'✓ Priority'**
  String get checkedPinPriority;

  /// No description provided for @removePin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get removePin;

  /// No description provided for @editRemark.
  ///
  /// In en, this message translates to:
  /// **'Edit notes'**
  String get editRemark;

  /// No description provided for @deadlineAndReminders.
  ///
  /// In en, this message translates to:
  /// **'Deadline & reminders'**
  String get deadlineAndReminders;

  /// No description provided for @allTags.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get allTags;

  /// No description provided for @noTags.
  ///
  /// In en, this message translates to:
  /// **'No tags'**
  String get noTags;

  /// No description provided for @newFolderShort.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newFolderShort;

  /// No description provided for @moveToTier.
  ///
  /// In en, this message translates to:
  /// **'Move to {tier}'**
  String moveToTier(String tier);

  /// No description provided for @movedToTier.
  ///
  /// In en, this message translates to:
  /// **'Moved to {tier}'**
  String movedToTier(String tier);

  /// No description provided for @pinListCount.
  ///
  /// In en, this message translates to:
  /// **'{count} · long-press to reorder'**
  String pinListCount(int count);

  /// No description provided for @pinListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get pinListEmpty;

  /// No description provided for @pinListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No {tier} items yet'**
  String pinListEmptyTitle(String tier);

  /// No description provided for @pinListEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Use ⋮ on an item to pin to {tier}'**
  String pinListEmptyHint(String tier);

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back home'**
  String get backHome;

  /// No description provided for @deleteWorkTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete title'**
  String get deleteWorkTitle;

  /// No description provided for @deleteWorkBody.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String deleteWorkBody(String title);

  /// No description provided for @deadlineRemindTitle.
  ///
  /// In en, this message translates to:
  /// **'Deadline & reminders'**
  String get deadlineRemindTitle;

  /// No description provided for @pick.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get pick;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @clearDeadline.
  ///
  /// In en, this message translates to:
  /// **'Clear deadline'**
  String get clearDeadline;

  /// No description provided for @remindDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'Remind (days left until due)'**
  String get remindDaysLeft;

  /// No description provided for @useGlobalRemind.
  ///
  /// In en, this message translates to:
  /// **'Use global settings ({days} days)'**
  String useGlobalRemind(String days);

  /// No description provided for @customRemindDays.
  ///
  /// In en, this message translates to:
  /// **'Custom reminder days'**
  String get customRemindDays;

  /// No description provided for @noRemindThisItem.
  ///
  /// In en, this message translates to:
  /// **'No reminders for this item'**
  String get noRemindThisItem;

  /// No description provided for @setTotalUnitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Set total {unit}'**
  String setTotalUnitsTitle(String unit);

  /// No description provided for @totalHintEmptyUnknown.
  ///
  /// In en, this message translates to:
  /// **'e.g. 12 (empty = unknown)'**
  String get totalHintEmptyUnknown;

  /// No description provided for @createAndMove.
  ///
  /// In en, this message translates to:
  /// **'Create & move'**
  String get createAndMove;

  /// No description provided for @folderNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Winter season, commute manga'**
  String get folderNameHint;

  /// No description provided for @continueRecent.
  ///
  /// In en, this message translates to:
  /// **'By recent progress'**
  String get continueRecent;

  /// No description provided for @continueWithPins.
  ///
  /// In en, this message translates to:
  /// **'Recent progress · includes pins'**
  String get continueWithPins;

  /// No description provided for @dragToReorderRight.
  ///
  /// In en, this message translates to:
  /// **'Drag right handle to reorder'**
  String get dragToReorderRight;

  /// No description provided for @suggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest'**
  String get suggest;

  /// No description provided for @myScoreShort.
  ///
  /// In en, this message translates to:
  /// **'Me {score}'**
  String myScoreShort(String score);

  /// No description provided for @staleBadge.
  ///
  /// In en, this message translates to:
  /// **'Stale'**
  String get staleBadge;

  /// No description provided for @onShelf.
  ///
  /// In en, this message translates to:
  /// **'On shelf'**
  String get onShelf;

  /// No description provided for @unrated.
  ///
  /// In en, this message translates to:
  /// **'Unrated'**
  String get unrated;

  /// No description provided for @addTagHint.
  ///
  /// In en, this message translates to:
  /// **'Add tag then press Enter'**
  String get addTagHint;

  /// No description provided for @reloadingDisk.
  ///
  /// In en, this message translates to:
  /// **'Disk library detected, reloading…'**
  String get reloadingDisk;

  /// No description provided for @healthFailLocal.
  ///
  /// In en, this message translates to:
  /// **'Still can\'t reach /api/health — run proxy on 8080'**
  String get healthFailLocal;

  /// No description provided for @healthFailCloud.
  ///
  /// In en, this message translates to:
  /// **'This origin has no disk library API (static cloud = browser storage)'**
  String get healthFailCloud;

  /// No description provided for @localDiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Local disk library'**
  String get localDiskTitle;

  /// No description provided for @cloudBrowserTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud browser storage'**
  String get cloudBrowserTitle;

  /// No description provided for @localDiskHelp.
  ///
  /// In en, this message translates to:
  /// **'Proper local setup:\n1. flutter build web\n2. python proxy_server.py\n3. Open only http://127.0.0.1:8080\n\nflutter run on a random port falls back to browser Hive; clearing cache may wipe items.'**
  String get localDiskHelp;

  /// No description provided for @cloudBrowserHelp.
  ///
  /// In en, this message translates to:
  /// **'This URL is a static deploy (e.g. Cloudflare Pages).\n\nItems live in **this browser** (Hive / IndexedDB), not a shared cloud DB.\n\nPosters load via same-origin /proxy (Pages Function or local proxy).'**
  String get cloudBrowserHelp;

  /// No description provided for @goBackupSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to backup settings'**
  String get goBackupSettings;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @sandboxPortHint.
  ///
  /// In en, this message translates to:
  /// **'Sandbox :8090 (todo_copy2) · production DB is :8080 — interaction experiments stay here'**
  String get sandboxPortHint;

  /// No description provided for @notConnectedDisk.
  ///
  /// In en, this message translates to:
  /// **'Not connected to local disk library. Run python proxy_server.py and open http://127.0.0.1:8080 so items/goals survive cache clears.'**
  String get notConnectedDisk;

  /// No description provided for @browserDataRisk.
  ///
  /// In en, this message translates to:
  /// **'Data is in this browser (not a shared cloud library). Clearing the site or switching devices may lose items — export backups regularly in Settings.'**
  String get browserDataRisk;

  /// No description provided for @retryConnect.
  ///
  /// In en, this message translates to:
  /// **'Retry connection'**
  String get retryConnect;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @backendServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Disk library (SQLite)'**
  String get backendServerTitle;

  /// No description provided for @backendHiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Browser (Hive)'**
  String get backendHiveTitle;

  /// No description provided for @backendHiveDetail.
  ///
  /// In en, this message translates to:
  /// **'Clearing site data wipes items and goals'**
  String get backendHiveDetail;

  /// No description provided for @bootstrapFailed.
  ///
  /// In en, this message translates to:
  /// **'Startup failed\n\nAfter an app upgrade, try:\n1. Open in a private window, or\n2. Clear this site\'s data then reload\n   (F12 → Application → Clear site data)\n\nError:\n{error}\n\n{stack}'**
  String bootstrapFailed(String error, String stack);

  /// No description provided for @bangumiVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Verification failed: check that the token is valid'**
  String get bangumiVerifyFailed;

  /// No description provided for @bangumiVerifyFailedDetail.
  ///
  /// In en, this message translates to:
  /// **'Verification failed: {error}'**
  String bangumiVerifyFailedDetail(String error);

  /// No description provided for @bangumiImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String bangumiImportFailed(String error);

  /// No description provided for @systemFolderLocked.
  ///
  /// In en, this message translates to:
  /// **'“Completed” is a system folder and can\'t be renamed or deleted'**
  String get systemFolderLocked;

  /// No description provided for @goalPeriodDay.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get goalPeriodDay;

  /// No description provided for @goalPeriodRolling.
  ///
  /// In en, this message translates to:
  /// **'Last {days} days'**
  String goalPeriodRolling(int days);

  /// No description provided for @goalPeriodMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get goalPeriodMonth;

  /// No description provided for @goalPeriodYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get goalPeriodYear;

  /// No description provided for @themePackPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get themePackPaper;

  /// No description provided for @themePackNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get themePackNight;

  /// No description provided for @themePackInk.
  ///
  /// In en, this message translates to:
  /// **'Ink'**
  String get themePackInk;

  /// No description provided for @themePackSakura.
  ///
  /// In en, this message translates to:
  /// **'Sakura'**
  String get themePackSakura;

  /// No description provided for @themePackMori.
  ///
  /// In en, this message translates to:
  /// **'Mori'**
  String get themePackMori;

  /// No description provided for @themePackDune.
  ///
  /// In en, this message translates to:
  /// **'Dune'**
  String get themePackDune;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
