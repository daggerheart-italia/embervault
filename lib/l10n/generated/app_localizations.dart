// Flutter's gen-l10n still emits the deprecated SDK localization delegates.
// Remove this workaround when the generator supports material_ui/cupertino_ui.
// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @campaignsNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get campaignsNavLabel;

  /// No description provided for @libraryNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryNavLabel;

  /// No description provided for @settingsNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsNavLabel;

  /// No description provided for @campaignsTitle.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get campaignsTitle;

  /// No description provided for @newCampaignTooltip.
  ///
  /// In en, this message translates to:
  /// **'New campaign'**
  String get newCampaignTooltip;

  /// No description provided for @failedToLoadCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Failed to load campaigns: {error}'**
  String failedToLoadCampaigns(String error);

  /// No description provided for @noCampaignsYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No campaigns yet'**
  String get noCampaignsYetTitle;

  /// No description provided for @noCampaignsYetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your first campaign to get started'**
  String get noCampaignsYetSubtitle;

  /// No description provided for @deleteCampaignTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete campaign?'**
  String get deleteCampaignTitle;

  /// No description provided for @deleteCampaignContent.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes \"{name}\" and everything in it (sessions, notes, and any other campaign data). This cannot be undone.'**
  String deleteCampaignContent(String name);

  /// No description provided for @activeBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeBadge;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get noDescription;

  /// No description provided for @sessionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} session} other{{count} sessions}}'**
  String sessionCount(int count);

  /// No description provided for @updatedOn.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String updatedOn(String date);

  /// No description provided for @editCampaignTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit campaign'**
  String get editCampaignTitle;

  /// No description provided for @newCampaignTitle.
  ///
  /// In en, this message translates to:
  /// **'New campaign'**
  String get newCampaignTitle;

  /// No description provided for @editCampaignTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit campaign'**
  String get editCampaignTooltip;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @failedToLoadCampaign.
  ///
  /// In en, this message translates to:
  /// **'Failed to load campaign: {error}'**
  String failedToLoadCampaign(String error);

  /// No description provided for @campaignNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'This campaign no longer exists.'**
  String get campaignNoLongerExists;

  /// No description provided for @noDescriptionYet.
  ///
  /// In en, this message translates to:
  /// **'No description yet.'**
  String get noDescriptionYet;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTitle;

  /// No description provided for @createdLabel.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get createdLabel;

  /// No description provided for @lastUpdatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdatedLabel;

  /// No description provided for @npcsTitle.
  ///
  /// In en, this message translates to:
  /// **'NPCs'**
  String get npcsTitle;

  /// No description provided for @placesTitle.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get placesTitle;

  /// No description provided for @factionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Factions'**
  String get factionsTitle;

  /// No description provided for @newWorldEntryTooltip.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newWorldEntryTooltip;

  /// No description provided for @noWorldEntriesYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get noWorldEntriesYet;

  /// No description provided for @deleteWorldEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry?'**
  String get deleteWorldEntryTitle;

  /// No description provided for @loadingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingEllipsis;

  /// No description provided for @noteCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} note} other{{count} notes}}'**
  String noteCount(int count);

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @newNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get newNoteTooltip;

  /// No description provided for @searchNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get searchNotesHint;

  /// No description provided for @failedToLoadNotes.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notes: {error}'**
  String failedToLoadNotes(String error);

  /// No description provided for @noNotesYet.
  ///
  /// In en, this message translates to:
  /// **'No notes yet — create one to get started.'**
  String get noNotesYet;

  /// No description provided for @noNotesMatch.
  ///
  /// In en, this message translates to:
  /// **'No notes match \"{query}\".'**
  String noNotesMatch(String query);

  /// No description provided for @untitledNote.
  ///
  /// In en, this message translates to:
  /// **'Untitled note'**
  String get untitledNote;

  /// No description provided for @pinTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pinTooltip;

  /// No description provided for @unpinTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpinTooltip;

  /// No description provided for @favoriteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favoriteTooltip;

  /// No description provided for @unfavoriteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unfavorite'**
  String get unfavoriteTooltip;

  /// No description provided for @previewTooltip.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewTooltip;

  /// No description provided for @editTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editTooltip;

  /// No description provided for @deleteNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get deleteNoteTooltip;

  /// No description provided for @writeMarkdownHint.
  ///
  /// In en, this message translates to:
  /// **'Write in Markdown. Use [[Note Title]] to link.'**
  String get writeMarkdownHint;

  /// No description provided for @deleteNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete note?'**
  String get deleteNoteTitle;

  /// No description provided for @deleteNoteContent.
  ///
  /// In en, this message translates to:
  /// **'It moves to the trash and is deleted for good after 30 days.'**
  String get deleteNoteContent;

  /// No description provided for @noteNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'This note no longer exists.'**
  String get noteNoLongerExists;

  /// No description provided for @failedToLoadNote.
  ///
  /// In en, this message translates to:
  /// **'Failed to load note: {error}'**
  String failedToLoadNote(String error);

  /// No description provided for @linkedFromTitle.
  ///
  /// In en, this message translates to:
  /// **'Linked from'**
  String get linkedFromTitle;

  /// No description provided for @nothingHereYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get nothingHereYet;

  /// No description provided for @addTagAction.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTagAction;

  /// No description provided for @tagNameHint.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagNameHint;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @windowSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get windowSectionTitle;

  /// No description provided for @windowNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Window management is only available on desktop.'**
  String get windowNotSupported;

  /// No description provided for @fullscreenWindowedLabel.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen / windowed'**
  String get fullscreenWindowedLabel;

  /// No description provided for @toggleFullscreenButton.
  ///
  /// In en, this message translates to:
  /// **'Toggle fullscreen'**
  String get toggleFullscreenButton;

  /// No description provided for @windowSizePresetLabel.
  ///
  /// In en, this message translates to:
  /// **'Window size preset'**
  String get windowSizePresetLabel;

  /// No description provided for @presetCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get presetCompact;

  /// No description provided for @presetMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get presetMedium;

  /// No description provided for @presetLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get presetLarge;

  /// No description provided for @presetUltrawide.
  ///
  /// In en, this message translates to:
  /// **'Ultrawide'**
  String get presetUltrawide;

  /// No description provided for @presetCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get presetCustom;

  /// No description provided for @languageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSectionTitle;

  /// No description provided for @languageSettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the app\'s display language.'**
  String get languageSettingSubtitle;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguageTitle;

  /// No description provided for @chooseLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this later from Settings.'**
  String get chooseLanguageSubtitle;

  /// No description provided for @charactersTitle.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get charactersTitle;

  /// No description provided for @newCharacterTooltip.
  ///
  /// In en, this message translates to:
  /// **'New character'**
  String get newCharacterTooltip;

  /// No description provided for @newCharacterTitle.
  ///
  /// In en, this message translates to:
  /// **'New character'**
  String get newCharacterTitle;

  /// No description provided for @editCharacterTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit character'**
  String get editCharacterTitle;

  /// No description provided for @failedToLoadCharacters.
  ///
  /// In en, this message translates to:
  /// **'Failed to load characters: {error}'**
  String failedToLoadCharacters(String error);

  /// No description provided for @noCharactersYet.
  ///
  /// In en, this message translates to:
  /// **'No characters yet.'**
  String get noCharactersYet;

  /// No description provided for @classLabel.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get classLabel;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get levelLabel;

  /// No description provided for @hpMaxLabel.
  ///
  /// In en, this message translates to:
  /// **'HP max'**
  String get hpMaxLabel;

  /// No description provided for @stressMaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Stress max'**
  String get stressMaxLabel;

  /// No description provided for @armorMaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Armor max'**
  String get armorMaxLabel;

  /// No description provided for @hopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Hope'**
  String get hopeLabel;

  /// No description provided for @hpLabel.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get hpLabel;

  /// No description provided for @stressLabel.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get stressLabel;

  /// No description provided for @armorLabel.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get armorLabel;

  /// No description provided for @levelLine.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelLine(int level);

  /// No description provided for @classAndLevelLine.
  ///
  /// In en, this message translates to:
  /// **'{className} · Level {level}'**
  String classAndLevelLine(String className, int level);

  /// No description provided for @deleteCharacterTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete character?'**
  String get deleteCharacterTitle;

  /// No description provided for @deleteCharacterContent.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes \"{name}\". This cannot be undone.'**
  String deleteCharacterContent(String name);

  /// No description provided for @characterCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} character} other{{count} characters}}'**
  String characterCount(int count);

  /// No description provided for @fearTitle.
  ///
  /// In en, this message translates to:
  /// **'Fear'**
  String get fearTitle;

  /// No description provided for @resetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetAction;

  /// No description provided for @completeAction.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get completeAction;

  /// No description provided for @reopenAction.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopenAction;

  /// No description provided for @newCountdownTitle.
  ///
  /// In en, this message translates to:
  /// **'New countdown'**
  String get newCountdownTitle;

  /// No description provided for @newCountdownTooltip.
  ///
  /// In en, this message translates to:
  /// **'New countdown'**
  String get newCountdownTooltip;

  /// No description provided for @countdownTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get countdownTypeLabel;

  /// No description provided for @countdownTypeNumeric.
  ///
  /// In en, this message translates to:
  /// **'Numeric'**
  String get countdownTypeNumeric;

  /// No description provided for @countdownTypeSegmented.
  ///
  /// In en, this message translates to:
  /// **'Segmented'**
  String get countdownTypeSegmented;

  /// No description provided for @countdownMaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get countdownMaxLabel;

  /// No description provided for @countdownMaxInvalid.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 1'**
  String get countdownMaxInvalid;

  /// No description provided for @countdownsTitle.
  ///
  /// In en, this message translates to:
  /// **'Countdowns'**
  String get countdownsTitle;

  /// No description provided for @noCountdownsYet.
  ///
  /// In en, this message translates to:
  /// **'No countdowns yet.'**
  String get noCountdownsYet;

  /// No description provided for @sessionCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get sessionCardTitle;

  /// No description provided for @noActiveSession.
  ///
  /// In en, this message translates to:
  /// **'No active session'**
  String get noActiveSession;

  /// No description provided for @sessionInProgress.
  ///
  /// In en, this message translates to:
  /// **'Session {number} in progress'**
  String sessionInProgress(int number);

  /// No description provided for @startSessionAction.
  ///
  /// In en, this message translates to:
  /// **'Start session'**
  String get startSessionAction;

  /// No description provided for @resumeSessionAction.
  ///
  /// In en, this message translates to:
  /// **'Resume session'**
  String get resumeSessionAction;

  /// No description provided for @sessionAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Session {number}'**
  String sessionAppBarTitle(int number);

  /// No description provided for @endSessionAction.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get endSessionAction;

  /// No description provided for @endSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'End this session?'**
  String get endSessionTitle;

  /// No description provided for @endSessionContent.
  ///
  /// In en, this message translates to:
  /// **'You can save the scratchpad as a permanent note, or discard it.'**
  String get endSessionContent;

  /// No description provided for @endSessionWithoutSaving.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get endSessionWithoutSaving;

  /// No description provided for @endSessionSaveAsNote.
  ///
  /// In en, this message translates to:
  /// **'Save as note'**
  String get endSessionSaveAsNote;

  /// No description provided for @sessionRecapNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Session {number} recap'**
  String sessionRecapNoteTitle(int number);

  /// No description provided for @sessionScratchpadTitle.
  ///
  /// In en, this message translates to:
  /// **'Session notes'**
  String get sessionScratchpadTitle;

  /// No description provided for @sessionScratchpadHint.
  ///
  /// In en, this message translates to:
  /// **'Quick notes for this session — you\'ll be offered to save these as a permanent note when you end the session.'**
  String get sessionScratchpadHint;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @adversariesTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Adversaries'**
  String get adversariesTabLabel;

  /// No description provided for @environmentsTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Environments'**
  String get environmentsTabLabel;

  /// No description provided for @aboutTabLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTabLabel;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @tierLabel.
  ///
  /// In en, this message translates to:
  /// **'Tier'**
  String get tierLabel;

  /// No description provided for @typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeLabel;

  /// No description provided for @difficultyLabel.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficultyLabel;

  /// No description provided for @thresholdsLabel.
  ///
  /// In en, this message translates to:
  /// **'Thresholds'**
  String get thresholdsLabel;

  /// No description provided for @attackLabel.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get attackLabel;

  /// No description provided for @motivesAndTacticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Motives & Tactics'**
  String get motivesAndTacticsLabel;

  /// No description provided for @impulsesLabel.
  ///
  /// In en, this message translates to:
  /// **'Impulses'**
  String get impulsesLabel;

  /// No description provided for @potentialAdversariesLabel.
  ///
  /// In en, this message translates to:
  /// **'Potential adversaries'**
  String get potentialAdversariesLabel;

  /// No description provided for @newAdversaryTooltip.
  ///
  /// In en, this message translates to:
  /// **'New adversary'**
  String get newAdversaryTooltip;

  /// No description provided for @newAdversaryTitle.
  ///
  /// In en, this message translates to:
  /// **'New adversary'**
  String get newAdversaryTitle;

  /// No description provided for @editAdversaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit adversary'**
  String get editAdversaryTitle;

  /// No description provided for @searchAdversariesHint.
  ///
  /// In en, this message translates to:
  /// **'Search adversaries'**
  String get searchAdversariesHint;

  /// No description provided for @noAdversariesFound.
  ///
  /// In en, this message translates to:
  /// **'No adversaries found.'**
  String get noAdversariesFound;

  /// No description provided for @tierLine.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier}'**
  String tierLine(int tier);

  /// No description provided for @tierAndRoleLine.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier} · {role}'**
  String tierAndRoleLine(int tier, String role);

  /// No description provided for @newEnvironmentTooltip.
  ///
  /// In en, this message translates to:
  /// **'New environment'**
  String get newEnvironmentTooltip;

  /// No description provided for @newEnvironmentTitle.
  ///
  /// In en, this message translates to:
  /// **'New environment'**
  String get newEnvironmentTitle;

  /// No description provided for @editEnvironmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit environment'**
  String get editEnvironmentTitle;

  /// No description provided for @searchEnvironmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Search environments'**
  String get searchEnvironmentsHint;

  /// No description provided for @noEnvironmentsFound.
  ///
  /// In en, this message translates to:
  /// **'No environments found.'**
  String get noEnvironmentsFound;

  /// No description provided for @tierAndTypeLine.
  ///
  /// In en, this message translates to:
  /// **'Tier {tier} · {type}'**
  String tierAndTypeLine(int tier, String type);

  /// No description provided for @searchReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'Search reference'**
  String get searchReferenceHint;

  /// No description provided for @noReferenceResults.
  ///
  /// In en, this message translates to:
  /// **'No results.'**
  String get noReferenceResults;

  /// No description provided for @categoryClass.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get categoryClass;

  /// No description provided for @categorySubclass.
  ///
  /// In en, this message translates to:
  /// **'Subclasses'**
  String get categorySubclass;

  /// No description provided for @categoryDomain.
  ///
  /// In en, this message translates to:
  /// **'Domains'**
  String get categoryDomain;

  /// No description provided for @categoryAncestry.
  ///
  /// In en, this message translates to:
  /// **'Ancestries'**
  String get categoryAncestry;

  /// No description provided for @categoryCommunity.
  ///
  /// In en, this message translates to:
  /// **'Communities'**
  String get categoryCommunity;

  /// No description provided for @categoryAbility.
  ///
  /// In en, this message translates to:
  /// **'Abilities'**
  String get categoryAbility;

  /// No description provided for @categoryWeapon.
  ///
  /// In en, this message translates to:
  /// **'Weapons'**
  String get categoryWeapon;

  /// No description provided for @categoryArmor.
  ///
  /// In en, this message translates to:
  /// **'Armor'**
  String get categoryArmor;

  /// No description provided for @categoryItem.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get categoryItem;

  /// No description provided for @categoryConsumable.
  ///
  /// In en, this message translates to:
  /// **'Consumables'**
  String get categoryConsumable;

  /// No description provided for @categoryTransformation.
  ///
  /// In en, this message translates to:
  /// **'Transformations'**
  String get categoryTransformation;

  /// No description provided for @categoryMotherboardAugment.
  ///
  /// In en, this message translates to:
  /// **'Motherboard Augments'**
  String get categoryMotherboardAugment;

  /// No description provided for @aboutSrdTitle.
  ///
  /// In en, this message translates to:
  /// **'Daggerheart SRD'**
  String get aboutSrdTitle;

  /// No description provided for @aboutSrdBody.
  ///
  /// In en, this message translates to:
  /// **'The Adversaries, Environments and Reference content in this Library come from the Daggerheart System Reference Document, used under license — see the attribution below. Content you create yourself (homebrew) is marked separately and is never overwritten by app updates.'**
  String get aboutSrdBody;

  /// No description provided for @fieldCharacterDescription.
  ///
  /// In en, this message translates to:
  /// **'Character description'**
  String get fieldCharacterDescription;

  /// No description provided for @fieldClothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get fieldClothes;

  /// No description provided for @fieldEyes.
  ///
  /// In en, this message translates to:
  /// **'Eyes'**
  String get fieldEyes;

  /// No description provided for @fieldBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get fieldBody;

  /// No description provided for @fieldSkin.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get fieldSkin;

  /// No description provided for @fieldAttitude.
  ///
  /// In en, this message translates to:
  /// **'Attitude'**
  String get fieldAttitude;

  /// No description provided for @fieldDomain1.
  ///
  /// In en, this message translates to:
  /// **'Domain 1'**
  String get fieldDomain1;

  /// No description provided for @fieldDomain2.
  ///
  /// In en, this message translates to:
  /// **'Domain 2'**
  String get fieldDomain2;

  /// No description provided for @fieldEvasion.
  ///
  /// In en, this message translates to:
  /// **'Evasion'**
  String get fieldEvasion;

  /// No description provided for @fieldStartingItems.
  ///
  /// In en, this message translates to:
  /// **'Starting items'**
  String get fieldStartingItems;

  /// No description provided for @fieldSubclass1.
  ///
  /// In en, this message translates to:
  /// **'Subclass 1'**
  String get fieldSubclass1;

  /// No description provided for @fieldSubclass2.
  ///
  /// In en, this message translates to:
  /// **'Subclass 2'**
  String get fieldSubclass2;

  /// No description provided for @fieldSuggestedTraits.
  ///
  /// In en, this message translates to:
  /// **'Suggested traits'**
  String get fieldSuggestedTraits;

  /// No description provided for @fieldSuggestedPrimary.
  ///
  /// In en, this message translates to:
  /// **'Suggested primary weapon'**
  String get fieldSuggestedPrimary;

  /// No description provided for @fieldSuggestedSecondary.
  ///
  /// In en, this message translates to:
  /// **'Suggested secondary weapon'**
  String get fieldSuggestedSecondary;

  /// No description provided for @fieldSuggestedArmor.
  ///
  /// In en, this message translates to:
  /// **'Suggested armor'**
  String get fieldSuggestedArmor;

  /// No description provided for @fieldClassFeats.
  ///
  /// In en, this message translates to:
  /// **'Class feats'**
  String get fieldClassFeats;

  /// No description provided for @fieldBackgrounds.
  ///
  /// In en, this message translates to:
  /// **'Backgrounds'**
  String get fieldBackgrounds;

  /// No description provided for @fieldFeats.
  ///
  /// In en, this message translates to:
  /// **'Feats'**
  String get fieldFeats;

  /// No description provided for @fieldFoundations.
  ///
  /// In en, this message translates to:
  /// **'Foundations'**
  String get fieldFoundations;

  /// No description provided for @fieldSpecializations.
  ///
  /// In en, this message translates to:
  /// **'Specializations'**
  String get fieldSpecializations;

  /// No description provided for @fieldSpellcastTrait.
  ///
  /// In en, this message translates to:
  /// **'Spellcast trait'**
  String get fieldSpellcastTrait;

  /// No description provided for @fieldRecall.
  ///
  /// In en, this message translates to:
  /// **'Recall cost'**
  String get fieldRecall;

  /// No description provided for @fieldPrimaryOrSecondary.
  ///
  /// In en, this message translates to:
  /// **'Primary/Secondary'**
  String get fieldPrimaryOrSecondary;

  /// No description provided for @fieldPhysicalOrMagical.
  ///
  /// In en, this message translates to:
  /// **'Physical/Magical'**
  String get fieldPhysicalOrMagical;

  /// No description provided for @fieldTrait.
  ///
  /// In en, this message translates to:
  /// **'Trait'**
  String get fieldTrait;

  /// No description provided for @fieldRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get fieldRange;

  /// No description provided for @fieldDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get fieldDamage;

  /// No description provided for @fieldBurden.
  ///
  /// In en, this message translates to:
  /// **'Burden'**
  String get fieldBurden;

  /// No description provided for @fieldBaseThresholds.
  ///
  /// In en, this message translates to:
  /// **'Base thresholds'**
  String get fieldBaseThresholds;

  /// No description provided for @fieldBaseScore.
  ///
  /// In en, this message translates to:
  /// **'Base armor score'**
  String get fieldBaseScore;

  /// No description provided for @fieldRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get fieldRoll;

  /// No description provided for @fieldSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get fieldSource;

  /// No description provided for @fieldCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get fieldCredits;

  /// No description provided for @fieldEffect.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get fieldEffect;

  /// No description provided for @fieldMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get fieldMaterials;

  /// No description provided for @fieldActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get fieldActions;

  /// No description provided for @encountersTitle.
  ///
  /// In en, this message translates to:
  /// **'Encounters'**
  String get encountersTitle;

  /// No description provided for @newEncounterTooltip.
  ///
  /// In en, this message translates to:
  /// **'New encounter'**
  String get newEncounterTooltip;

  /// No description provided for @newEncounterTitle.
  ///
  /// In en, this message translates to:
  /// **'New encounter'**
  String get newEncounterTitle;

  /// No description provided for @noEncountersYet.
  ///
  /// In en, this message translates to:
  /// **'No encounters yet.'**
  String get noEncountersYet;

  /// No description provided for @encounterCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} encounter} other{{count} encounters}}'**
  String encounterCount(int count);

  /// No description provided for @encounterStatusPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared'**
  String get encounterStatusPrepared;

  /// No description provided for @encounterStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get encounterStatusActive;

  /// No description provided for @encounterStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get encounterStatusCompleted;

  /// No description provided for @encounterNoLongerExists.
  ///
  /// In en, this message translates to:
  /// **'This encounter no longer exists.'**
  String get encounterNoLongerExists;

  /// No description provided for @environmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get environmentLabel;

  /// No description provided for @noEnvironmentSelected.
  ///
  /// In en, this message translates to:
  /// **'No environment selected'**
  String get noEnvironmentSelected;

  /// No description provided for @selectAction.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectAction;

  /// No description provided for @selectEnvironmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Select environment'**
  String get selectEnvironmentTitle;

  /// No description provided for @clearSelectionAction.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearSelectionAction;

  /// No description provided for @addAdversaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Add adversary'**
  String get addAdversaryTitle;

  /// No description provided for @doneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneAction;

  /// No description provided for @objectivesLabel.
  ///
  /// In en, this message translates to:
  /// **'Objectives'**
  String get objectivesLabel;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @rewardsLabel.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewardsLabel;

  /// No description provided for @deleteEncounterTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete encounter?'**
  String get deleteEncounterTitle;

  /// No description provided for @deleteEncounterContent.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteEncounterContent;

  /// No description provided for @startEncounterAction.
  ///
  /// In en, this message translates to:
  /// **'Start encounter'**
  String get startEncounterAction;

  /// No description provided for @completeEncounterAction.
  ///
  /// In en, this message translates to:
  /// **'Complete encounter'**
  String get completeEncounterAction;

  /// No description provided for @duplicateAction.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicateAction;

  /// No description provided for @removeAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// No description provided for @defeatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Defeated'**
  String get defeatedLabel;

  /// No description provided for @commandPaletteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Command palette'**
  String get commandPaletteTooltip;

  /// No description provided for @commandPaletteHint.
  ///
  /// In en, this message translates to:
  /// **'Search or type a command...'**
  String get commandPaletteHint;

  /// No description provided for @commandGoToCampaigns.
  ///
  /// In en, this message translates to:
  /// **'Go to Campaigns'**
  String get commandGoToCampaigns;

  /// No description provided for @commandGoToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Go to Library'**
  String get commandGoToLibrary;

  /// No description provided for @commandGoToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get commandGoToSettings;

  /// No description provided for @commandToggleFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Toggle fullscreen'**
  String get commandToggleFullscreen;

  /// No description provided for @noCommandResults.
  ///
  /// In en, this message translates to:
  /// **'No matches.'**
  String get noCommandResults;

  /// No description provided for @shortcutsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get shortcutsSectionTitle;

  /// No description provided for @shortcutCommandPaletteLabel.
  ///
  /// In en, this message translates to:
  /// **'Open command palette'**
  String get shortcutCommandPaletteLabel;

  /// No description provided for @shortcutToggleFullscreenLabel.
  ///
  /// In en, this message translates to:
  /// **'Toggle fullscreen'**
  String get shortcutToggleFullscreenLabel;

  /// No description provided for @changeShortcutAction.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeShortcutAction;

  /// No description provided for @recordShortcutTitle.
  ///
  /// In en, this message translates to:
  /// **'Press a key combination'**
  String get recordShortcutTitle;

  /// No description provided for @pressKeysHint.
  ///
  /// In en, this message translates to:
  /// **'Press the new key combination now, or Cancel to keep the current one.'**
  String get pressKeysHint;

  /// No description provided for @shortcutConflict.
  ///
  /// In en, this message translates to:
  /// **'That combination is already used by another shortcut.'**
  String get shortcutConflict;

  /// No description provided for @graphViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Knowledge Graph'**
  String get graphViewTitle;

  /// No description provided for @localGraphTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Graph'**
  String get localGraphTitle;

  /// No description provided for @showFullGraphAction.
  ///
  /// In en, this message translates to:
  /// **'Show full graph'**
  String get showFullGraphAction;

  /// No description provided for @noGraphDataYet.
  ///
  /// In en, this message translates to:
  /// **'No connections yet — link some entities to see them here.'**
  String get noGraphDataYet;

  /// No description provided for @viewInGraphAction.
  ///
  /// In en, this message translates to:
  /// **'View in graph'**
  String get viewInGraphAction;

  /// No description provided for @linkCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} connection} other{{count} connections}}'**
  String linkCount(int count);

  /// No description provided for @storyCanvasTitle.
  ///
  /// In en, this message translates to:
  /// **'Story Canvas'**
  String get storyCanvasTitle;

  /// No description provided for @addStickyNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Add sticky note'**
  String get addStickyNoteAction;

  /// No description provided for @addEntityToCanvasAction.
  ///
  /// In en, this message translates to:
  /// **'Add entity'**
  String get addEntityToCanvasAction;

  /// No description provided for @emptyCanvasHint.
  ///
  /// In en, this message translates to:
  /// **'Empty canvas — add an entity or a sticky note to get started.'**
  String get emptyCanvasHint;

  /// No description provided for @removeFromCanvasAction.
  ///
  /// In en, this message translates to:
  /// **'Remove from canvas'**
  String get removeFromCanvasAction;

  /// No description provided for @stickyNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Write a note...'**
  String get stickyNoteHint;

  /// No description provided for @canvasNodeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} item} other{{count} items}}'**
  String canvasNodeCount(int count);

  /// No description provided for @linksSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get linksSectionTitle;

  /// No description provided for @addLinkAction.
  ///
  /// In en, this message translates to:
  /// **'Add link'**
  String get addLinkAction;

  /// No description provided for @linkToEntityTitle.
  ///
  /// In en, this message translates to:
  /// **'Link to...'**
  String get linkToEntityTitle;

  /// No description provided for @searchToLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Search to link'**
  String get searchToLinkHint;

  /// No description provided for @typeToSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Type to search'**
  String get typeToSearchHint;

  /// No description provided for @noOutgoingLinks.
  ///
  /// In en, this message translates to:
  /// **'No outgoing links.'**
  String get noOutgoingLinks;

  /// No description provided for @noBacklinksYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing links here yet.'**
  String get noBacklinksYet;

  /// No description provided for @removeLinkTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove link'**
  String get removeLinkTooltip;

  /// No description provided for @exportCampaignAction.
  ///
  /// In en, this message translates to:
  /// **'Export campaign...'**
  String get exportCampaignAction;

  /// No description provided for @exportCampaignSuccess.
  ///
  /// In en, this message translates to:
  /// **'Campaign exported.'**
  String get exportCampaignSuccess;

  /// No description provided for @exportCampaignFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export the campaign — check the logs.'**
  String get exportCampaignFailed;

  /// No description provided for @importCampaignTooltip.
  ///
  /// In en, this message translates to:
  /// **'Import campaign...'**
  String get importCampaignTooltip;

  /// No description provided for @importCampaignSuccess.
  ///
  /// In en, this message translates to:
  /// **'Imported \"{name}\".'**
  String importCampaignSuccess(String name);

  /// No description provided for @importCampaignAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is already imported.'**
  String importCampaignAlreadyExists(String name);

  /// No description provided for @importCampaignInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a valid .dhcampaign file.'**
  String get importCampaignInvalidFile;

  /// No description provided for @importCampaignUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'This campaign file was exported by a newer version of Embervault.'**
  String get importCampaignUnsupportedFormat;

  /// No description provided for @backupsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get backupsSectionTitle;

  /// No description provided for @backupNowAction.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNowAction;

  /// No description provided for @backupCreated.
  ///
  /// In en, this message translates to:
  /// **'Backup created.'**
  String get backupCreated;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed — check the logs.'**
  String get backupFailed;

  /// No description provided for @noBackupsYet.
  ///
  /// In en, this message translates to:
  /// **'No backups yet.'**
  String get noBackupsYet;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @deleteBackupTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete backup'**
  String get deleteBackupTooltip;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmContent.
  ///
  /// In en, this message translates to:
  /// **'This replaces everything with the state from this backup, but only after you restart the app — nothing is lost until then.'**
  String get restoreConfirmContent;

  /// No description provided for @restoreStagedTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart required'**
  String get restoreStagedTitle;

  /// No description provided for @restoreStagedContent.
  ///
  /// In en, this message translates to:
  /// **'Close and reopen Embervault to finish restoring this backup.'**
  String get restoreStagedContent;

  /// No description provided for @closeAppAction.
  ///
  /// In en, this message translates to:
  /// **'Close app now'**
  String get closeAppAction;

  /// No description provided for @syncSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncSectionTitle;

  /// No description provided for @syncLocalOnlyExplanation.
  ///
  /// In en, this message translates to:
  /// **'Embervault stores everything on this device only. Cloud sync and a Player View for other devices are planned for a future update — see ADR-007.'**
  String get syncLocalOnlyExplanation;

  /// No description provided for @syncStatusLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get syncStatusLocalOnly;

  /// No description provided for @syncStatusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get syncStatusConnected;

  /// No description provided for @syncStatusSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncStatusSyncing;

  /// No description provided for @syncStatusError.
  ///
  /// In en, this message translates to:
  /// **'Sync error'**
  String get syncStatusError;

  /// No description provided for @playerViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Player View'**
  String get playerViewTitle;

  /// No description provided for @playerViewEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Player View'**
  String get playerViewEntryTitle;

  /// No description provided for @dataSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataSectionTitle;

  /// No description provided for @refreshSrdContentAction.
  ///
  /// In en, this message translates to:
  /// **'Refresh SRD content'**
  String get refreshSrdContentAction;

  /// No description provided for @refreshSrdContentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Re-reads the bundled SRD files from disk — use this after editing a translation file, without waiting for an app update. Never affects your own homebrew content.'**
  String get refreshSrdContentSubtitle;

  /// No description provided for @srdContentRefreshed.
  ///
  /// In en, this message translates to:
  /// **'SRD content refreshed.'**
  String get srdContentRefreshed;

  /// No description provided for @srdContentRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh SRD content — check the logs.'**
  String get srdContentRefreshFailed;

  /// No description provided for @srdCleanupTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean up duplicate SRD entries'**
  String get srdCleanupTitle;

  /// No description provided for @srdCleanupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Found {count} duplicate SRD entries left over from an older version of the app. Cleaning up re-points their references (encounters, canvas, tags) to the correct entry and removes the duplicates. Your homebrew content is never touched.'**
  String srdCleanupSubtitle(int count);

  /// No description provided for @srdCleanupAction.
  ///
  /// In en, this message translates to:
  /// **'Clean up duplicates'**
  String get srdCleanupAction;

  /// No description provided for @srdCleanupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean up duplicate SRD entries?'**
  String get srdCleanupConfirmTitle;

  /// No description provided for @srdCleanupConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove {count} duplicate SRD entries. References in encounters, the canvas, and tags are migrated automatically. Your homebrew content is not affected.'**
  String srdCleanupConfirmMessage(int count);

  /// No description provided for @srdCleanupDone.
  ///
  /// In en, this message translates to:
  /// **'Removed {count} duplicate SRD entries.'**
  String srdCleanupDone(int count);

  /// No description provided for @decreaseValue.
  ///
  /// In en, this message translates to:
  /// **'Decrease value'**
  String get decreaseValue;

  /// No description provided for @increaseValue.
  ///
  /// In en, this message translates to:
  /// **'Increase value'**
  String get increaseValue;

  /// No description provided for @workspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get workspaceTitle;

  /// No description provided for @workspaceOpen.
  ///
  /// In en, this message translates to:
  /// **'Open workspace'**
  String get workspaceOpen;

  /// No description provided for @workspaceNewCard.
  ///
  /// In en, this message translates to:
  /// **'New card'**
  String get workspaceNewCard;

  /// No description provided for @workspaceOpenBeside.
  ///
  /// In en, this message translates to:
  /// **'Open beside'**
  String get workspaceOpenBeside;

  /// No description provided for @workspaceCloseTab.
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get workspaceCloseTab;

  /// No description provided for @workspaceMaximize.
  ///
  /// In en, this message translates to:
  /// **'Focus pane'**
  String get workspaceMaximize;

  /// No description provided for @workspaceRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore panes'**
  String get workspaceRestore;

  /// No description provided for @workspaceSidebar.
  ///
  /// In en, this message translates to:
  /// **'Browse cards'**
  String get workspaceSidebar;

  /// No description provided for @workspaceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search cards'**
  String get workspaceSearchHint;

  /// No description provided for @workspaceAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get workspaceAllTypes;

  /// No description provided for @workspaceSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get workspaceSortName;

  /// No description provided for @workspaceSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get workspaceSortRecent;

  /// No description provided for @workspaceNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get workspaceNewFolder;

  /// No description provided for @workspaceFolderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get workspaceFolderName;

  /// No description provided for @workspaceParentFolder.
  ///
  /// In en, this message translates to:
  /// **'Parent folder'**
  String get workspaceParentFolder;

  /// No description provided for @workspaceRootFolder.
  ///
  /// In en, this message translates to:
  /// **'Unfiled'**
  String get workspaceRootFolder;

  /// No description provided for @workspaceMoveSelection.
  ///
  /// In en, this message translates to:
  /// **'Move selected'**
  String get workspaceMoveSelection;

  /// No description provided for @workspaceSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String workspaceSelectedCount(int count);

  /// No description provided for @workspaceResizePane.
  ///
  /// In en, this message translates to:
  /// **'Resize panes'**
  String get workspaceResizePane;

  /// No description provided for @workspaceNoResults.
  ///
  /// In en, this message translates to:
  /// **'No cards match this search.'**
  String get workspaceNoResults;

  /// No description provided for @workspaceRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get workspaceRecent;

  /// No description provided for @workspaceCreateError.
  ///
  /// In en, this message translates to:
  /// **'Could not create the card. Try again.'**
  String get workspaceCreateError;

  /// No description provided for @workspaceLimit.
  ///
  /// In en, this message translates to:
  /// **'Close a tab before opening another.'**
  String get workspaceLimit;

  /// No description provided for @workspaceDeleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Remove folder, keep cards'**
  String get workspaceDeleteFolder;

  /// No description provided for @workspaceOpenSelection.
  ///
  /// In en, this message translates to:
  /// **'Open selected'**
  String get workspaceOpenSelection;

  /// No description provided for @workspaceClearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get workspaceClearSelection;

  /// No description provided for @workspaceNotFound.
  ///
  /// In en, this message translates to:
  /// **'This card is no longer available.'**
  String get workspaceNotFound;

  /// No description provided for @workspaceFolderInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a different parent folder.'**
  String get workspaceFolderInvalid;

  /// No description provided for @worldPropertiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get worldPropertiesTitle;

  /// No description provided for @worldAddProperty.
  ///
  /// In en, this message translates to:
  /// **'Add property'**
  String get worldAddProperty;

  /// No description provided for @worldPropertyName.
  ///
  /// In en, this message translates to:
  /// **'Property name'**
  String get worldPropertyName;

  /// No description provided for @worldPropertyType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get worldPropertyType;

  /// No description provided for @worldPropertyValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get worldPropertyValue;

  /// No description provided for @worldInvalidValue.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid value for this type.'**
  String get worldInvalidValue;

  /// No description provided for @worldPropertyText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get worldPropertyText;

  /// No description provided for @worldPropertyNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get worldPropertyNumber;

  /// No description provided for @worldPropertyFlag.
  ///
  /// In en, this message translates to:
  /// **'Yes / No'**
  String get worldPropertyFlag;

  /// No description provided for @worldPropertyDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get worldPropertyDate;

  /// No description provided for @worldValueYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get worldValueYes;

  /// No description provided for @worldValueNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get worldValueNo;

  /// No description provided for @worldBlocksTitle.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get worldBlocksTitle;

  /// No description provided for @worldAddBlock.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get worldAddBlock;

  /// No description provided for @worldBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Section title'**
  String get worldBlockTitle;

  /// No description provided for @worldBlockContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get worldBlockContent;

  /// No description provided for @worldMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get worldMoveUp;

  /// No description provided for @worldMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get worldMoveDown;

  /// No description provided for @worldDeleteField.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String worldDeleteField(String name);

  /// No description provided for @peekOpen.
  ///
  /// In en, this message translates to:
  /// **'Open card'**
  String get peekOpen;

  /// No description provided for @peekPreview.
  ///
  /// In en, this message translates to:
  /// **'Card preview'**
  String get peekPreview;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the light parchment or dark ink theme, or follow your system.'**
  String get appearanceSubtitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @reduceTransparencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Reduce transparency'**
  String get reduceTransparencyTitle;

  /// No description provided for @reduceTransparencySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use opaque panels. Always enabled on small screens and with reduced motion or high contrast.'**
  String get reduceTransparencySubtitle;

  /// No description provided for @componentGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Component gallery'**
  String get componentGalleryTitle;

  /// No description provided for @componentGallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shared colors, typography, controls and surfaces in your current theme.'**
  String get componentGallerySubtitle;

  /// No description provided for @attachmentChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get attachmentChoose;

  /// No description provided for @attachmentRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get attachmentRemove;

  /// No description provided for @attachmentCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop image'**
  String get attachmentCropTitle;

  /// No description provided for @attachmentInvalid.
  ///
  /// In en, this message translates to:
  /// **'This image can\'t be used (PNG, JPG, WebP or GIF, up to 10 MB).'**
  String get attachmentInvalid;

  /// No description provided for @mapsTitle.
  ///
  /// In en, this message translates to:
  /// **'Maps'**
  String get mapsTitle;

  /// No description provided for @newMapTooltip.
  ///
  /// In en, this message translates to:
  /// **'New map'**
  String get newMapTooltip;

  /// No description provided for @noMapsYet.
  ///
  /// In en, this message translates to:
  /// **'No maps yet. Add one from an image.'**
  String get noMapsYet;

  /// No description provided for @mapNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Map name'**
  String get mapNameTitle;

  /// No description provided for @pinLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pinLabelTitle;

  /// No description provided for @pinLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get pinLabel;

  /// No description provided for @pinLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Linked card'**
  String get pinLinkLabel;

  /// No description provided for @pinNoLink.
  ///
  /// In en, this message translates to:
  /// **'No link'**
  String get pinNoLink;

  /// No description provided for @pinColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get pinColor;

  /// No description provided for @pinIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get pinIcon;

  /// No description provided for @mapHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press (or right-click) the map to add a pin.'**
  String get mapHint;

  /// No description provided for @mapPinsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pins} one{1 pin} other{{count} pins}}'**
  String mapPinsCount(int count);

  /// No description provided for @openCard.
  ///
  /// In en, this message translates to:
  /// **'Open card'**
  String get openCard;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @redoAction.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redoAction;

  /// No description provided for @fitViewAction.
  ///
  /// In en, this message translates to:
  /// **'Fit to view'**
  String get fitViewAction;

  /// No description provided for @addImageNodeAction.
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get addImageNodeAction;

  /// No description provided for @addGroupAction.
  ///
  /// In en, this message translates to:
  /// **'Add group'**
  String get addGroupAction;

  /// No description provided for @groupDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupDefaultTitle;

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timelineTitle;

  /// No description provided for @addTrackAction.
  ///
  /// In en, this message translates to:
  /// **'Add track'**
  String get addTrackAction;

  /// No description provided for @noTracksYet.
  ///
  /// In en, this message translates to:
  /// **'No tracks yet. Add one to start the timeline.'**
  String get noTracksYet;

  /// No description provided for @trackTitle.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get trackTitle;

  /// No description provided for @eventTitle.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get eventTitle;

  /// No description provided for @eventStartDay.
  ///
  /// In en, this message translates to:
  /// **'Start day'**
  String get eventStartDay;

  /// No description provided for @eventEndDay.
  ///
  /// In en, this message translates to:
  /// **'End day (optional)'**
  String get eventEndDay;

  /// No description provided for @eventInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a title and whole-number days.'**
  String get eventInvalid;

  /// No description provided for @timelineHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press (or right-click) a row to add an event.'**
  String get timelineHint;

  /// No description provided for @trashTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trashTitle;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'The trash is empty.'**
  String get trashEmpty;

  /// No description provided for @trashDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Deleted today} one{1 day left} other{{count} days left}}'**
  String trashDaysLeft(int count);

  /// No description provided for @restoreFromTrash.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreFromTrash;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteForever;

  /// No description provided for @deleteForeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete forever?'**
  String get deleteForeverTitle;

  /// No description provided for @deleteForeverContent.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be removed permanently, with its links and history.'**
  String deleteForeverContent(String title);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No earlier versions yet.'**
  String get historyEmpty;

  /// No description provided for @historyRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore this version'**
  String get historyRestore;

  /// No description provided for @historyRestored.
  ///
  /// In en, this message translates to:
  /// **'Version restored.'**
  String get historyRestored;

  /// No description provided for @historyIdentical.
  ///
  /// In en, this message translates to:
  /// **'Identical to the current text.'**
  String get historyIdentical;

  /// No description provided for @subpageAdd.
  ///
  /// In en, this message translates to:
  /// **'New subpage'**
  String get subpageAdd;

  /// No description provided for @subpagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Subpages'**
  String get subpagesTitle;

  /// No description provided for @noteMove.
  ///
  /// In en, this message translates to:
  /// **'Move under…'**
  String get noteMove;

  /// No description provided for @noteMoveToTop.
  ///
  /// In en, this message translates to:
  /// **'Top level'**
  String get noteMoveToTop;

  /// No description provided for @noteMoveInvalid.
  ///
  /// In en, this message translates to:
  /// **'A note cannot be moved under itself or deeper than 5 levels.'**
  String get noteMoveInvalid;

  /// No description provided for @revisionDiffHint.
  ///
  /// In en, this message translates to:
  /// **'Green lines come back if you restore, red lines are removed.'**
  String get revisionDiffHint;

  /// No description provided for @exportMarkdownAction.
  ///
  /// In en, this message translates to:
  /// **'Export Markdown for players...'**
  String get exportMarkdownAction;

  /// No description provided for @exportWikiAction.
  ///
  /// In en, this message translates to:
  /// **'Export HTML wiki for players...'**
  String get exportWikiAction;

  /// No description provided for @publishSuccess.
  ///
  /// In en, this message translates to:
  /// **'Exported. GM-only and trashed pages were left out.'**
  String get publishSuccess;

  /// No description provided for @publishAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get publishAll;

  /// No description provided for @publishSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get publishSearch;

  /// No description provided for @gmOnlyMark.
  ///
  /// In en, this message translates to:
  /// **'Mark as GM only (hidden from exports)'**
  String get gmOnlyMark;

  /// No description provided for @gmOnlyUnmark.
  ///
  /// In en, this message translates to:
  /// **'GM only: include in exports'**
  String get gmOnlyUnmark;

  /// No description provided for @toolsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsSectionTitle;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @tourBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tourBack;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourDone.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get tourDone;

  /// No description provided for @tourCampaignsTitle.
  ///
  /// In en, this message translates to:
  /// **'Campaigns'**
  String get tourCampaignsTitle;

  /// No description provided for @tourCampaignsBody.
  ///
  /// In en, this message translates to:
  /// **'Each campaign is a separate world: sessions, characters, notes, maps and more live inside it.'**
  String get tourCampaignsBody;

  /// No description provided for @tourKnowledgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your lore'**
  String get tourKnowledgeTitle;

  /// No description provided for @tourKnowledgeBody.
  ///
  /// In en, this message translates to:
  /// **'Link notes, NPCs, places and factions with [[wikilinks]]; see how they relate in the graph and on the canvas.'**
  String get tourKnowledgeBody;

  /// No description provided for @tourSpaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get tourSpaceTitle;

  /// No description provided for @tourSpaceBody.
  ///
  /// In en, this message translates to:
  /// **'Pin places on maps, lay out the story on a timeline, and switch off the tools you do not use in Settings > Tools.'**
  String get tourSpaceBody;

  /// No description provided for @tourSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data stays safe'**
  String get tourSafetyTitle;

  /// No description provided for @tourSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'Deleted items go to the trash for 30 days, notes keep a history, and exports can leave out GM-only content.'**
  String get tourSafetyBody;

  /// No description provided for @fearTrendLabel.
  ///
  /// In en, this message translates to:
  /// **'Fear trend'**
  String get fearTrendLabel;

  /// No description provided for @encounterBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'Encounter board'**
  String get encounterBoardTitle;

  /// No description provided for @encounterBoardActionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Try again.'**
  String get encounterBoardActionFailed;

  /// No description provided for @encounterBoardArrange.
  ///
  /// In en, this message translates to:
  /// **'Arrange cards'**
  String get encounterBoardArrange;

  /// No description provided for @encounterBoardDrag.
  ///
  /// In en, this message translates to:
  /// **'Move card using its handle'**
  String get encounterBoardDrag;

  /// No description provided for @encounterBoardResize.
  ///
  /// In en, this message translates to:
  /// **'Resize card'**
  String get encounterBoardResize;

  /// No description provided for @encounterBoardRoster.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get encounterBoardRoster;

  /// No description provided for @encounterBoardCanvas.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get encounterBoardCanvas;

  /// No description provided for @encounterBoardPlaceAll.
  ///
  /// In en, this message translates to:
  /// **'Place unplaced participants'**
  String get encounterBoardPlaceAll;

  /// No description provided for @encounterBoardPlace.
  ///
  /// In en, this message translates to:
  /// **'Place on board'**
  String get encounterBoardPlace;

  /// No description provided for @encounterBoardPlaced.
  ///
  /// In en, this message translates to:
  /// **'Placed on board'**
  String get encounterBoardPlaced;

  /// No description provided for @encounterBoardCardActions.
  ///
  /// In en, this message translates to:
  /// **'Card actions'**
  String get encounterBoardCardActions;

  /// No description provided for @encounterBoardExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand card'**
  String get encounterBoardExpand;

  /// No description provided for @encounterBoardCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse card'**
  String get encounterBoardCollapse;

  /// No description provided for @encounterBoardLock.
  ///
  /// In en, this message translates to:
  /// **'Lock position'**
  String get encounterBoardLock;

  /// No description provided for @encounterBoardUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock position'**
  String get encounterBoardUnlock;

  /// No description provided for @encounterBoardRemovePlacement.
  ///
  /// In en, this message translates to:
  /// **'Remove from board'**
  String get encounterBoardRemovePlacement;

  /// No description provided for @encounterBoardRemoveInstance.
  ///
  /// In en, this message translates to:
  /// **'Remove from encounter'**
  String get encounterBoardRemoveInstance;

  /// No description provided for @encounterBoardRemoveInstanceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this adversary instance from the encounter?'**
  String get encounterBoardRemoveInstanceConfirm;

  /// No description provided for @encounterBoardDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get encounterBoardDamage;

  /// No description provided for @encounterBoardExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get encounterBoardExperience;

  /// No description provided for @encounterBoardMinions.
  ///
  /// In en, this message translates to:
  /// **'Minion group'**
  String get encounterBoardMinions;

  /// No description provided for @encounterBoardDetails.
  ///
  /// In en, this message translates to:
  /// **'Full stat block'**
  String get encounterBoardDetails;

  /// No description provided for @encounterBoardInitialComposition.
  ///
  /// In en, this message translates to:
  /// **'Initial composition'**
  String get encounterBoardInitialComposition;

  /// No description provided for @encounterBoardDamageReminder.
  ///
  /// In en, this message translates to:
  /// **'Damage bonus: {bonus} on all adversaries; the GM applies it.'**
  String encounterBoardDamageReminder(String bonus);

  /// No description provided for @encounterBoardAllRoles.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get encounterBoardAllRoles;

  /// No description provided for @encounterBoardAllTiers.
  ///
  /// In en, this message translates to:
  /// **'All tiers'**
  String get encounterBoardAllTiers;

  /// No description provided for @encounterBoardAllSources.
  ///
  /// In en, this message translates to:
  /// **'All sources'**
  String get encounterBoardAllSources;

  /// No description provided for @encounterBoardMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count} independent members'**
  String encounterBoardMemberCount(int count);

  /// No description provided for @encounterBoardBudgetSummary.
  ///
  /// In en, this message translates to:
  /// **'{spent}/{budget} BP'**
  String encounterBoardBudgetSummary(int spent, int budget);

  /// No description provided for @encounterBoardTemplateInUse.
  ///
  /// In en, this message translates to:
  /// **'This adversary is used by an encounter. Remove its encounter instances before deleting the template.'**
  String get encounterBoardTemplateInUse;

  /// No description provided for @encounterBoardTemplateWarning.
  ///
  /// In en, this message translates to:
  /// **'Template edits update mechanics shown by existing encounters. Their current HP and Stress remain unchanged.'**
  String get encounterBoardTemplateWarning;

  /// No description provided for @encounterBoardTemplateEditWarning.
  ///
  /// In en, this message translates to:
  /// **'Template changes also update mechanics in existing encounters. Current HP, Stress and conditions are preserved.'**
  String get encounterBoardTemplateEditWarning;

  /// No description provided for @builderTitle.
  ///
  /// In en, this message translates to:
  /// **'Encounter builder'**
  String get builderTitle;

  /// No description provided for @builderCatalog.
  ///
  /// In en, this message translates to:
  /// **'Adversary catalog'**
  String get builderCatalog;

  /// No description provided for @builderDeck.
  ///
  /// In en, this message translates to:
  /// **'Selected adversaries'**
  String get builderDeck;

  /// No description provided for @builderSearch.
  ///
  /// In en, this message translates to:
  /// **'Search names and descriptions'**
  String get builderSearch;

  /// No description provided for @builderAllRoles.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get builderAllRoles;

  /// No description provided for @builderAllTiers.
  ///
  /// In en, this message translates to:
  /// **'All tiers'**
  String get builderAllTiers;

  /// No description provided for @builderAllSources.
  ///
  /// In en, this message translates to:
  /// **'All sources'**
  String get builderAllSources;

  /// No description provided for @builderName.
  ///
  /// In en, this message translates to:
  /// **'Encounter name'**
  String get builderName;

  /// No description provided for @builderPcCount.
  ///
  /// In en, this message translates to:
  /// **'Participating PCs'**
  String get builderPcCount;

  /// No description provided for @builderTier.
  ///
  /// In en, this message translates to:
  /// **'Encounter tier'**
  String get builderTier;

  /// No description provided for @builderEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Environment (optional)'**
  String get builderEnvironment;

  /// No description provided for @builderNoEnvironment.
  ///
  /// In en, this message translates to:
  /// **'No environment'**
  String get builderNoEnvironment;

  /// No description provided for @builderNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get builderNormal;

  /// No description provided for @builderEasier.
  ///
  /// In en, this message translates to:
  /// **'Easier / shorter (−1)'**
  String get builderEasier;

  /// No description provided for @builderHarder.
  ///
  /// In en, this message translates to:
  /// **'Harder / longer (+2)'**
  String get builderHarder;

  /// No description provided for @builderDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get builderDifficulty;

  /// No description provided for @builderDamage.
  ///
  /// In en, this message translates to:
  /// **'All-adversary damage boost'**
  String get builderDamage;

  /// No description provided for @builderNoDamage.
  ///
  /// In en, this message translates to:
  /// **'No damage boost'**
  String get builderNoDamage;

  /// No description provided for @builderDamageD4.
  ///
  /// In en, this message translates to:
  /// **'+1d4 damage (−2 BP)'**
  String get builderDamageD4;

  /// No description provided for @builderDamage2.
  ///
  /// In en, this message translates to:
  /// **'+2 damage (−2 BP)'**
  String get builderDamage2;

  /// No description provided for @builderDamageHelp.
  ///
  /// In en, this message translates to:
  /// **'Records GM intent. Apply the bonus when rolling damage.'**
  String get builderDamageHelp;

  /// No description provided for @builderAdd.
  ///
  /// In en, this message translates to:
  /// **'Add selection'**
  String get builderAdd;

  /// No description provided for @builderPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get builderPreview;

  /// No description provided for @builderQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get builderQuantity;

  /// No description provided for @builderCustomName.
  ///
  /// In en, this message translates to:
  /// **'Custom instance / group name'**
  String get builderCustomName;

  /// No description provided for @builderRole.
  ///
  /// In en, this message translates to:
  /// **'Battle Points role'**
  String get builderRole;

  /// No description provided for @builderUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown — resolve cost'**
  String get builderUnknown;

  /// No description provided for @builderManualCost.
  ///
  /// In en, this message translates to:
  /// **'Manual unit / party-sized group cost'**
  String get builderManualCost;

  /// No description provided for @builderCostReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for manual cost'**
  String get builderCostReason;

  /// No description provided for @builderManualAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Manual budget adjustment (signed)'**
  String get builderManualAdjustment;

  /// No description provided for @builderAdjustmentReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for budget adjustment'**
  String get builderAdjustmentReason;

  /// No description provided for @builderManualHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter an explanation before entering a manual value. Clear the value to restore standard pricing.'**
  String get builderManualHelp;

  /// No description provided for @builderSummary.
  ///
  /// In en, this message translates to:
  /// **'Battle Points summary'**
  String get builderSummary;

  /// No description provided for @builderBase.
  ///
  /// In en, this message translates to:
  /// **'Base budget: 3 × PCs + 2'**
  String get builderBase;

  /// No description provided for @builderBudget.
  ///
  /// In en, this message translates to:
  /// **'Adjusted budget'**
  String get builderBudget;

  /// No description provided for @builderSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get builderSpent;

  /// No description provided for @builderRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get builderRemaining;

  /// No description provided for @builderIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete: resolve unknown costs before creating an encounter.'**
  String get builderIncomplete;

  /// No description provided for @builderEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add adversaries from the catalog. Each selection is a separate group.'**
  String get builderEmpty;

  /// No description provided for @builderTierAdvice.
  ///
  /// In en, this message translates to:
  /// **'Tier mismatch: SRD 2.0 p. 93 recommends explicit stat adjustments for other tiers. Review stat blocks; no automatic scaling is applied.'**
  String get builderTierAdvice;

  /// No description provided for @builderMinionHelp.
  ///
  /// In en, this message translates to:
  /// **'Minions cost one BP per party-sized group, rounded up per selection.'**
  String get builderMinionHelp;

  /// No description provided for @builderCreate.
  ///
  /// In en, this message translates to:
  /// **'Create encounter board'**
  String get builderCreate;

  /// No description provided for @builderOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Create above budget?'**
  String get builderOverTitle;

  /// No description provided for @builderOverBody.
  ///
  /// In en, this message translates to:
  /// **'This encounter spends more Battle Points than its adjusted budget. Confirm this deliberate GM choice.'**
  String get builderOverBody;

  /// No description provided for @builderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Create above budget'**
  String get builderConfirm;

  /// No description provided for @builderCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get builderCancel;

  /// No description provided for @builderRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove selection'**
  String get builderRemove;

  /// No description provided for @builderSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get builderSaved;

  /// No description provided for @builderSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving draft…'**
  String get builderSaving;

  /// No description provided for @builderError.
  ///
  /// In en, this message translates to:
  /// **'Could not save or create this encounter. Check the draft and catalog selections, then retry.'**
  String get builderError;

  /// No description provided for @builderRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get builderRetry;

  /// No description provided for @builderDraftError.
  ///
  /// In en, this message translates to:
  /// **'This draft is missing, belongs to another campaign, or cannot be read.'**
  String get builderDraftError;

  /// No description provided for @builderResume.
  ///
  /// In en, this message translates to:
  /// **'Resume draft'**
  String get builderResume;

  /// No description provided for @builderNew.
  ///
  /// In en, this message translates to:
  /// **'Build with Battle Points'**
  String get builderNew;

  /// No description provided for @builderSoloAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Two or more Solos'**
  String get builderSoloAdjustment;

  /// No description provided for @builderLowerAdjustment.
  ///
  /// In en, this message translates to:
  /// **'At least one lower-tier adversary'**
  String get builderLowerAdjustment;

  /// No description provided for @builderHeavyAdjustment.
  ///
  /// In en, this message translates to:
  /// **'No Bruisers, Hordes, Leaders or Solos'**
  String get builderHeavyAdjustment;

  /// No description provided for @builderManualLabel.
  ///
  /// In en, this message translates to:
  /// **'Manual adjustment'**
  String get builderManualLabel;

  /// No description provided for @builderSourceRole.
  ///
  /// In en, this message translates to:
  /// **'Original source role'**
  String get builderSourceRole;

  /// No description provided for @builderSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get builderSource;

  /// No description provided for @builderNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching adversaries'**
  String get builderNoResults;

  /// No description provided for @builderInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number within the supported range.'**
  String get builderInvalid;

  /// No description provided for @builderRoleMinion.
  ///
  /// In en, this message translates to:
  /// **'Minion'**
  String get builderRoleMinion;

  /// No description provided for @builderRoleSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get builderRoleSocial;

  /// No description provided for @builderRoleSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get builderRoleSupport;

  /// No description provided for @builderRoleHorde.
  ///
  /// In en, this message translates to:
  /// **'Horde'**
  String get builderRoleHorde;

  /// No description provided for @builderRoleRanged.
  ///
  /// In en, this message translates to:
  /// **'Ranged'**
  String get builderRoleRanged;

  /// No description provided for @builderRoleSkulk.
  ///
  /// In en, this message translates to:
  /// **'Skulk'**
  String get builderRoleSkulk;

  /// No description provided for @builderRoleStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get builderRoleStandard;

  /// No description provided for @builderRoleLeader.
  ///
  /// In en, this message translates to:
  /// **'Leader'**
  String get builderRoleLeader;

  /// No description provided for @builderRoleBruiser.
  ///
  /// In en, this message translates to:
  /// **'Bruiser'**
  String get builderRoleBruiser;

  /// No description provided for @builderRoleSolo.
  ///
  /// In en, this message translates to:
  /// **'Solo'**
  String get builderRoleSolo;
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
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
