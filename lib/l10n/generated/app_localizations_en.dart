// Flutter's gen-l10n still emits the deprecated SDK localization delegates.
// Remove this workaround when the generator supports material_ui/cupertino_ui.
// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get create => 'Create';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get campaignsNavLabel => 'Campaigns';

  @override
  String get libraryNavLabel => 'Library';

  @override
  String get settingsNavLabel => 'Settings';

  @override
  String get campaignsTitle => 'Campaigns';

  @override
  String get newCampaignTooltip => 'New campaign';

  @override
  String failedToLoadCampaigns(String error) {
    return 'Failed to load campaigns: $error';
  }

  @override
  String get noCampaignsYetTitle => 'No campaigns yet';

  @override
  String get noCampaignsYetSubtitle =>
      'Create your first campaign to get started';

  @override
  String get deleteCampaignTitle => 'Delete campaign?';

  @override
  String deleteCampaignContent(String name) {
    return 'This permanently deletes \"$name\" and everything in it (sessions, notes, and any other campaign data). This cannot be undone.';
  }

  @override
  String get activeBadge => 'Active';

  @override
  String get noDescription => 'No description';

  @override
  String sessionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '$count session',
    );
    return '$_temp0';
  }

  @override
  String updatedOn(String date) {
    return 'Updated $date';
  }

  @override
  String get editCampaignTitle => 'Edit campaign';

  @override
  String get newCampaignTitle => 'New campaign';

  @override
  String get editCampaignTooltip => 'Edit campaign';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get descriptionLabel => 'Description';

  @override
  String failedToLoadCampaign(String error) {
    return 'Failed to load campaign: $error';
  }

  @override
  String get campaignNoLongerExists => 'This campaign no longer exists.';

  @override
  String get noDescriptionYet => 'No description yet.';

  @override
  String get overviewTitle => 'Overview';

  @override
  String get createdLabel => 'Created';

  @override
  String get lastUpdatedLabel => 'Last updated';

  @override
  String get npcsTitle => 'NPCs';

  @override
  String get placesTitle => 'Places';

  @override
  String get factionsTitle => 'Factions';

  @override
  String get newWorldEntryTooltip => 'New';

  @override
  String get noWorldEntriesYet => 'Nothing here yet.';

  @override
  String get deleteWorldEntryTitle => 'Delete entry?';

  @override
  String get loadingEllipsis => 'Loading…';

  @override
  String noteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '$count note',
    );
    return '$_temp0';
  }

  @override
  String get notesTitle => 'Notes';

  @override
  String get newNoteTooltip => 'New note';

  @override
  String get searchNotesHint => 'Search notes';

  @override
  String failedToLoadNotes(String error) {
    return 'Failed to load notes: $error';
  }

  @override
  String get noNotesYet => 'No notes yet — create one to get started.';

  @override
  String noNotesMatch(String query) {
    return 'No notes match \"$query\".';
  }

  @override
  String get untitledNote => 'Untitled note';

  @override
  String get pinTooltip => 'Pin';

  @override
  String get unpinTooltip => 'Unpin';

  @override
  String get favoriteTooltip => 'Favorite';

  @override
  String get unfavoriteTooltip => 'Unfavorite';

  @override
  String get previewTooltip => 'Preview';

  @override
  String get editTooltip => 'Edit';

  @override
  String get deleteNoteTooltip => 'Delete note';

  @override
  String get writeMarkdownHint =>
      'Write in Markdown. Use [[Note Title]] to link.';

  @override
  String get deleteNoteTitle => 'Delete note?';

  @override
  String get deleteNoteContent =>
      'It moves to the trash and is deleted for good after 30 days.';

  @override
  String get noteNoLongerExists => 'This note no longer exists.';

  @override
  String failedToLoadNote(String error) {
    return 'Failed to load note: $error';
  }

  @override
  String get linkedFromTitle => 'Linked from';

  @override
  String get nothingHereYet => 'Nothing here yet.';

  @override
  String get addTagAction => 'Add tag';

  @override
  String get tagNameHint => 'Tag name';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get windowSectionTitle => 'Window';

  @override
  String get windowNotSupported =>
      'Window management is only available on desktop.';

  @override
  String get fullscreenWindowedLabel => 'Fullscreen / windowed';

  @override
  String get toggleFullscreenButton => 'Toggle fullscreen';

  @override
  String get windowSizePresetLabel => 'Window size preset';

  @override
  String get presetCompact => 'Compact';

  @override
  String get presetMedium => 'Medium';

  @override
  String get presetLarge => 'Large';

  @override
  String get presetUltrawide => 'Ultrawide';

  @override
  String get presetCustom => 'Custom';

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get languageSettingSubtitle => 'Choose the app\'s display language.';

  @override
  String get chooseLanguageTitle => 'Choose your language';

  @override
  String get chooseLanguageSubtitle =>
      'You can change this later from Settings.';

  @override
  String get charactersTitle => 'Characters';

  @override
  String get newCharacterTooltip => 'New character';

  @override
  String get newCharacterTitle => 'New character';

  @override
  String get editCharacterTitle => 'Edit character';

  @override
  String failedToLoadCharacters(String error) {
    return 'Failed to load characters: $error';
  }

  @override
  String get noCharactersYet => 'No characters yet.';

  @override
  String get classLabel => 'Class';

  @override
  String get levelLabel => 'Level';

  @override
  String get hpMaxLabel => 'HP max';

  @override
  String get stressMaxLabel => 'Stress max';

  @override
  String get armorMaxLabel => 'Armor max';

  @override
  String get hopeLabel => 'Hope';

  @override
  String get hpLabel => 'HP';

  @override
  String get stressLabel => 'Stress';

  @override
  String get armorLabel => 'Armor';

  @override
  String levelLine(int level) {
    return 'Level $level';
  }

  @override
  String classAndLevelLine(String className, int level) {
    return '$className · Level $level';
  }

  @override
  String get deleteCharacterTitle => 'Delete character?';

  @override
  String deleteCharacterContent(String name) {
    return 'This permanently deletes \"$name\". This cannot be undone.';
  }

  @override
  String characterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters',
      one: '$count character',
    );
    return '$_temp0';
  }

  @override
  String get fearTitle => 'Fear';

  @override
  String get resetAction => 'Reset';

  @override
  String get completeAction => 'Complete';

  @override
  String get reopenAction => 'Reopen';

  @override
  String get newCountdownTitle => 'New countdown';

  @override
  String get newCountdownTooltip => 'New countdown';

  @override
  String get countdownTypeLabel => 'Type';

  @override
  String get countdownTypeNumeric => 'Numeric';

  @override
  String get countdownTypeSegmented => 'Segmented';

  @override
  String get countdownMaxLabel => 'Max';

  @override
  String get countdownMaxInvalid => 'Must be at least 1';

  @override
  String get countdownsTitle => 'Countdowns';

  @override
  String get noCountdownsYet => 'No countdowns yet.';

  @override
  String get sessionCardTitle => 'Session';

  @override
  String get noActiveSession => 'No active session';

  @override
  String sessionInProgress(int number) {
    return 'Session $number in progress';
  }

  @override
  String get startSessionAction => 'Start session';

  @override
  String get resumeSessionAction => 'Resume session';

  @override
  String sessionAppBarTitle(int number) {
    return 'Session $number';
  }

  @override
  String get endSessionAction => 'End session';

  @override
  String get endSessionTitle => 'End this session?';

  @override
  String get endSessionContent =>
      'You can save the scratchpad as a permanent note, or discard it.';

  @override
  String get endSessionWithoutSaving => 'Discard';

  @override
  String get endSessionSaveAsNote => 'Save as note';

  @override
  String sessionRecapNoteTitle(int number) {
    return 'Session $number recap';
  }

  @override
  String get sessionScratchpadTitle => 'Session notes';

  @override
  String get sessionScratchpadHint =>
      'Quick notes for this session — you\'ll be offered to save these as a permanent note when you end the session.';

  @override
  String get libraryTitle => 'Library';

  @override
  String get adversariesTabLabel => 'Adversaries';

  @override
  String get environmentsTabLabel => 'Environments';

  @override
  String get aboutTabLabel => 'About';

  @override
  String get roleLabel => 'Role';

  @override
  String get tierLabel => 'Tier';

  @override
  String get typeLabel => 'Type';

  @override
  String get difficultyLabel => 'Difficulty';

  @override
  String get thresholdsLabel => 'Thresholds';

  @override
  String get attackLabel => 'Attack';

  @override
  String get motivesAndTacticsLabel => 'Motives & Tactics';

  @override
  String get impulsesLabel => 'Impulses';

  @override
  String get potentialAdversariesLabel => 'Potential adversaries';

  @override
  String get newAdversaryTooltip => 'New adversary';

  @override
  String get newAdversaryTitle => 'New adversary';

  @override
  String get editAdversaryTitle => 'Edit adversary';

  @override
  String get searchAdversariesHint => 'Search adversaries';

  @override
  String get noAdversariesFound => 'No adversaries found.';

  @override
  String tierLine(int tier) {
    return 'Tier $tier';
  }

  @override
  String tierAndRoleLine(int tier, String role) {
    return 'Tier $tier · $role';
  }

  @override
  String get newEnvironmentTooltip => 'New environment';

  @override
  String get newEnvironmentTitle => 'New environment';

  @override
  String get editEnvironmentTitle => 'Edit environment';

  @override
  String get searchEnvironmentsHint => 'Search environments';

  @override
  String get noEnvironmentsFound => 'No environments found.';

  @override
  String tierAndTypeLine(int tier, String type) {
    return 'Tier $tier · $type';
  }

  @override
  String get searchReferenceHint => 'Search reference';

  @override
  String get noReferenceResults => 'No results.';

  @override
  String get categoryClass => 'Classes';

  @override
  String get categorySubclass => 'Subclasses';

  @override
  String get categoryDomain => 'Domains';

  @override
  String get categoryAncestry => 'Ancestries';

  @override
  String get categoryCommunity => 'Communities';

  @override
  String get categoryAbility => 'Abilities';

  @override
  String get categoryWeapon => 'Weapons';

  @override
  String get categoryArmor => 'Armor';

  @override
  String get categoryItem => 'Items';

  @override
  String get categoryConsumable => 'Consumables';

  @override
  String get categoryTransformation => 'Transformations';

  @override
  String get categoryMotherboardAugment => 'Motherboard Augments';

  @override
  String get aboutSrdTitle => 'Daggerheart SRD';

  @override
  String get aboutSrdBody =>
      'The Adversaries, Environments and Reference content in this Library come from the Daggerheart System Reference Document, used under license — see the attribution below. Content you create yourself (homebrew) is marked separately and is never overwritten by app updates.';

  @override
  String get fieldCharacterDescription => 'Character description';

  @override
  String get fieldClothes => 'Clothes';

  @override
  String get fieldEyes => 'Eyes';

  @override
  String get fieldBody => 'Body';

  @override
  String get fieldSkin => 'Skin';

  @override
  String get fieldAttitude => 'Attitude';

  @override
  String get fieldDomain1 => 'Domain 1';

  @override
  String get fieldDomain2 => 'Domain 2';

  @override
  String get fieldEvasion => 'Evasion';

  @override
  String get fieldStartingItems => 'Starting items';

  @override
  String get fieldSubclass1 => 'Subclass 1';

  @override
  String get fieldSubclass2 => 'Subclass 2';

  @override
  String get fieldSuggestedTraits => 'Suggested traits';

  @override
  String get fieldSuggestedPrimary => 'Suggested primary weapon';

  @override
  String get fieldSuggestedSecondary => 'Suggested secondary weapon';

  @override
  String get fieldSuggestedArmor => 'Suggested armor';

  @override
  String get fieldClassFeats => 'Class feats';

  @override
  String get fieldBackgrounds => 'Backgrounds';

  @override
  String get fieldFeats => 'Feats';

  @override
  String get fieldFoundations => 'Foundations';

  @override
  String get fieldSpecializations => 'Specializations';

  @override
  String get fieldSpellcastTrait => 'Spellcast trait';

  @override
  String get fieldRecall => 'Recall cost';

  @override
  String get fieldPrimaryOrSecondary => 'Primary/Secondary';

  @override
  String get fieldPhysicalOrMagical => 'Physical/Magical';

  @override
  String get fieldTrait => 'Trait';

  @override
  String get fieldRange => 'Range';

  @override
  String get fieldDamage => 'Damage';

  @override
  String get fieldBurden => 'Burden';

  @override
  String get fieldBaseThresholds => 'Base thresholds';

  @override
  String get fieldBaseScore => 'Base armor score';

  @override
  String get fieldRoll => 'Roll';

  @override
  String get fieldSource => 'Source';

  @override
  String get fieldCredits => 'Credits';

  @override
  String get fieldEffect => 'Effect';

  @override
  String get fieldMaterials => 'Materials';

  @override
  String get fieldActions => 'Actions';

  @override
  String get encountersTitle => 'Encounters';

  @override
  String get newEncounterTooltip => 'New encounter';

  @override
  String get newEncounterTitle => 'New encounter';

  @override
  String get noEncountersYet => 'No encounters yet.';

  @override
  String encounterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count encounters',
      one: '$count encounter',
    );
    return '$_temp0';
  }

  @override
  String get encounterStatusPrepared => 'Prepared';

  @override
  String get encounterStatusActive => 'Active';

  @override
  String get encounterStatusCompleted => 'Completed';

  @override
  String get encounterNoLongerExists => 'This encounter no longer exists.';

  @override
  String get environmentLabel => 'Environment';

  @override
  String get noEnvironmentSelected => 'No environment selected';

  @override
  String get selectAction => 'Select';

  @override
  String get selectEnvironmentTitle => 'Select environment';

  @override
  String get clearSelectionAction => 'Clear selection';

  @override
  String get addAdversaryTitle => 'Add adversary';

  @override
  String get doneAction => 'Done';

  @override
  String get objectivesLabel => 'Objectives';

  @override
  String get notesLabel => 'Notes';

  @override
  String get rewardsLabel => 'Rewards';

  @override
  String get deleteEncounterTitle => 'Delete encounter?';

  @override
  String get deleteEncounterContent => 'This cannot be undone.';

  @override
  String get startEncounterAction => 'Start encounter';

  @override
  String get completeEncounterAction => 'Complete encounter';

  @override
  String get duplicateAction => 'Duplicate';

  @override
  String get removeAction => 'Remove';

  @override
  String get defeatedLabel => 'Defeated';

  @override
  String get commandPaletteTooltip => 'Command palette';

  @override
  String get commandPaletteHint => 'Search or type a command...';

  @override
  String get commandGoToCampaigns => 'Go to Campaigns';

  @override
  String get commandGoToLibrary => 'Go to Library';

  @override
  String get commandGoToSettings => 'Go to Settings';

  @override
  String get commandToggleFullscreen => 'Toggle fullscreen';

  @override
  String get noCommandResults => 'No matches.';

  @override
  String get shortcutsSectionTitle => 'Shortcuts';

  @override
  String get shortcutCommandPaletteLabel => 'Open command palette';

  @override
  String get shortcutToggleFullscreenLabel => 'Toggle fullscreen';

  @override
  String get changeShortcutAction => 'Change';

  @override
  String get recordShortcutTitle => 'Press a key combination';

  @override
  String get pressKeysHint =>
      'Press the new key combination now, or Cancel to keep the current one.';

  @override
  String get shortcutConflict =>
      'That combination is already used by another shortcut.';

  @override
  String get graphViewTitle => 'Knowledge Graph';

  @override
  String get localGraphTitle => 'Local Graph';

  @override
  String get showFullGraphAction => 'Show full graph';

  @override
  String get noGraphDataYet =>
      'No connections yet — link some entities to see them here.';

  @override
  String get viewInGraphAction => 'View in graph';

  @override
  String linkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count connections',
      one: '$count connection',
    );
    return '$_temp0';
  }

  @override
  String get storyCanvasTitle => 'Story Canvas';

  @override
  String get addStickyNoteAction => 'Add sticky note';

  @override
  String get addEntityToCanvasAction => 'Add entity';

  @override
  String get emptyCanvasHint =>
      'Empty canvas — add an entity or a sticky note to get started.';

  @override
  String get removeFromCanvasAction => 'Remove from canvas';

  @override
  String get stickyNoteHint => 'Write a note...';

  @override
  String canvasNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get linksSectionTitle => 'Links';

  @override
  String get addLinkAction => 'Add link';

  @override
  String get linkToEntityTitle => 'Link to...';

  @override
  String get searchToLinkHint => 'Search to link';

  @override
  String get typeToSearchHint => 'Type to search';

  @override
  String get noOutgoingLinks => 'No outgoing links.';

  @override
  String get noBacklinksYet => 'Nothing links here yet.';

  @override
  String get removeLinkTooltip => 'Remove link';

  @override
  String get exportCampaignAction => 'Export campaign...';

  @override
  String get exportCampaignSuccess => 'Campaign exported.';

  @override
  String get exportCampaignFailed =>
      'Couldn\'t export the campaign — check the logs.';

  @override
  String get importCampaignTooltip => 'Import campaign...';

  @override
  String importCampaignSuccess(String name) {
    return 'Imported \"$name\".';
  }

  @override
  String importCampaignAlreadyExists(String name) {
    return '\"$name\" is already imported.';
  }

  @override
  String get importCampaignInvalidFile =>
      'That doesn\'t look like a valid .dhcampaign file.';

  @override
  String get importCampaignUnsupportedFormat =>
      'This campaign file was exported by a newer version of Embervault.';

  @override
  String get backupsSectionTitle => 'Backups';

  @override
  String get backupNowAction => 'Back up now';

  @override
  String get backupCreated => 'Backup created.';

  @override
  String get backupFailed => 'Backup failed — check the logs.';

  @override
  String get noBackupsYet => 'No backups yet.';

  @override
  String get restoreAction => 'Restore';

  @override
  String get deleteBackupTooltip => 'Delete backup';

  @override
  String get restoreConfirmTitle => 'Restore this backup?';

  @override
  String get restoreConfirmContent =>
      'This replaces everything with the state from this backup, but only after you restart the app — nothing is lost until then.';

  @override
  String get restoreStagedTitle => 'Restart required';

  @override
  String get restoreStagedContent =>
      'Close and reopen Embervault to finish restoring this backup.';

  @override
  String get closeAppAction => 'Close app now';

  @override
  String get syncSectionTitle => 'Sync';

  @override
  String get syncLocalOnlyExplanation =>
      'Embervault stores everything on this device only. Cloud sync and a Player View for other devices are planned for a future update — see ADR-007.';

  @override
  String get syncStatusLocalOnly => 'Local only';

  @override
  String get syncStatusConnected => 'Connected';

  @override
  String get syncStatusSyncing => 'Syncing...';

  @override
  String get syncStatusError => 'Sync error';

  @override
  String get playerViewTitle => 'Player View';

  @override
  String get playerViewEntryTitle => 'Player View';

  @override
  String get dataSectionTitle => 'Data';

  @override
  String get refreshSrdContentAction => 'Refresh SRD content';

  @override
  String get refreshSrdContentSubtitle =>
      'Re-reads the bundled SRD files from disk — use this after editing a translation file, without waiting for an app update. Never affects your own homebrew content.';

  @override
  String get srdContentRefreshed => 'SRD content refreshed.';

  @override
  String get srdContentRefreshFailed =>
      'Couldn\'t refresh SRD content — check the logs.';

  @override
  String get srdCleanupTitle => 'Clean up duplicate SRD entries';

  @override
  String srdCleanupSubtitle(int count) {
    return 'Found $count duplicate SRD entries left over from an older version of the app. Cleaning up re-points their references (encounters, canvas, tags) to the correct entry and removes the duplicates. Your homebrew content is never touched.';
  }

  @override
  String get srdCleanupAction => 'Clean up duplicates';

  @override
  String get srdCleanupConfirmTitle => 'Clean up duplicate SRD entries?';

  @override
  String srdCleanupConfirmMessage(int count) {
    return 'This will remove $count duplicate SRD entries. References in encounters, the canvas, and tags are migrated automatically. Your homebrew content is not affected.';
  }

  @override
  String srdCleanupDone(int count) {
    return 'Removed $count duplicate SRD entries.';
  }

  @override
  String get decreaseValue => 'Decrease value';

  @override
  String get increaseValue => 'Increase value';

  @override
  String get workspaceTitle => 'Workspace';

  @override
  String get workspaceOpen => 'Open workspace';

  @override
  String get workspaceNewCard => 'New card';

  @override
  String get workspaceOpenBeside => 'Open beside';

  @override
  String get workspaceCloseTab => 'Close tab';

  @override
  String get workspaceMaximize => 'Focus pane';

  @override
  String get workspaceRestore => 'Restore panes';

  @override
  String get workspaceSidebar => 'Browse cards';

  @override
  String get workspaceSearchHint => 'Search cards';

  @override
  String get workspaceAllTypes => 'All types';

  @override
  String get workspaceSortName => 'Name';

  @override
  String get workspaceSortRecent => 'Recently updated';

  @override
  String get workspaceNewFolder => 'New folder';

  @override
  String get workspaceFolderName => 'Folder name';

  @override
  String get workspaceParentFolder => 'Parent folder';

  @override
  String get workspaceRootFolder => 'Unfiled';

  @override
  String get workspaceMoveSelection => 'Move selected';

  @override
  String workspaceSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get workspaceResizePane => 'Resize panes';

  @override
  String get workspaceNoResults => 'No cards match this search.';

  @override
  String get workspaceRecent => 'Recent';

  @override
  String get workspaceCreateError => 'Could not create the card. Try again.';

  @override
  String get workspaceLimit => 'Close a tab before opening another.';

  @override
  String get workspaceDeleteFolder => 'Remove folder, keep cards';

  @override
  String get workspaceOpenSelection => 'Open selected';

  @override
  String get workspaceClearSelection => 'Clear selection';

  @override
  String get workspaceNotFound => 'This card is no longer available.';

  @override
  String get workspaceFolderInvalid => 'Choose a different parent folder.';

  @override
  String get worldPropertiesTitle => 'Properties';

  @override
  String get worldAddProperty => 'Add property';

  @override
  String get worldPropertyName => 'Property name';

  @override
  String get worldPropertyType => 'Type';

  @override
  String get worldPropertyValue => 'Value';

  @override
  String get worldInvalidValue => 'Enter a valid value for this type.';

  @override
  String get worldPropertyText => 'Text';

  @override
  String get worldPropertyNumber => 'Number';

  @override
  String get worldPropertyFlag => 'Yes / No';

  @override
  String get worldPropertyDate => 'Date';

  @override
  String get worldValueYes => 'Yes';

  @override
  String get worldValueNo => 'No';

  @override
  String get worldBlocksTitle => 'Sections';

  @override
  String get worldAddBlock => 'Add section';

  @override
  String get worldBlockTitle => 'Section title';

  @override
  String get worldBlockContent => 'Content';

  @override
  String get worldMoveUp => 'Move up';

  @override
  String get worldMoveDown => 'Move down';

  @override
  String worldDeleteField(String name) {
    return 'Delete $name?';
  }

  @override
  String get peekOpen => 'Open card';

  @override
  String get peekPreview => 'Card preview';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceSubtitle =>
      'Choose the light parchment or dark ink theme, or follow your system.';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get reduceTransparencyTitle => 'Reduce transparency';

  @override
  String get reduceTransparencySubtitle =>
      'Use opaque panels. Always enabled on small screens and with reduced motion or high contrast.';

  @override
  String get componentGalleryTitle => 'Component gallery';

  @override
  String get componentGallerySubtitle =>
      'Shared colors, typography, controls and surfaces in your current theme.';

  @override
  String get attachmentChoose => 'Choose image';

  @override
  String get attachmentRemove => 'Remove image';

  @override
  String get attachmentCropTitle => 'Crop image';

  @override
  String get attachmentInvalid =>
      'This image can\'t be used (PNG, JPG, WebP or GIF, up to 10 MB).';

  @override
  String get mapsTitle => 'Maps';

  @override
  String get newMapTooltip => 'New map';

  @override
  String get noMapsYet => 'No maps yet. Add one from an image.';

  @override
  String get mapNameTitle => 'Map name';

  @override
  String get pinLabelTitle => 'Pin';

  @override
  String get pinLabel => 'Label';

  @override
  String get pinLinkLabel => 'Linked card';

  @override
  String get pinNoLink => 'No link';

  @override
  String get pinColor => 'Color';

  @override
  String get pinIcon => 'Icon';

  @override
  String get mapHint => 'Long-press (or right-click) the map to add a pin.';

  @override
  String mapPinsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pins',
      one: '1 pin',
      zero: 'No pins',
    );
    return '$_temp0';
  }

  @override
  String get openCard => 'Open card';

  @override
  String get undoAction => 'Undo';

  @override
  String get redoAction => 'Redo';

  @override
  String get fitViewAction => 'Fit to view';

  @override
  String get addImageNodeAction => 'Add image';

  @override
  String get addGroupAction => 'Add group';

  @override
  String get groupDefaultTitle => 'Group';

  @override
  String get timelineTitle => 'Timeline';

  @override
  String get addTrackAction => 'Add track';

  @override
  String get noTracksYet => 'No tracks yet. Add one to start the timeline.';

  @override
  String get trackTitle => 'Track';

  @override
  String get eventTitle => 'Event';

  @override
  String get eventStartDay => 'Start day';

  @override
  String get eventEndDay => 'End day (optional)';

  @override
  String get eventInvalid => 'Enter a title and whole-number days.';

  @override
  String get timelineHint =>
      'Long-press (or right-click) a row to add an event.';

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashEmpty => 'The trash is empty.';

  @override
  String trashDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Deleted today',
    );
    return '$_temp0';
  }

  @override
  String get restoreFromTrash => 'Restore';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get deleteForeverTitle => 'Delete forever?';

  @override
  String deleteForeverContent(String title) {
    return '\"$title\" will be removed permanently, with its links and history.';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No earlier versions yet.';

  @override
  String get historyRestore => 'Restore this version';

  @override
  String get historyRestored => 'Version restored.';

  @override
  String get historyIdentical => 'Identical to the current text.';

  @override
  String get subpageAdd => 'New subpage';

  @override
  String get subpagesTitle => 'Subpages';

  @override
  String get noteMove => 'Move under…';

  @override
  String get noteMoveToTop => 'Top level';

  @override
  String get noteMoveInvalid =>
      'A note cannot be moved under itself or deeper than 5 levels.';

  @override
  String get revisionDiffHint =>
      'Green lines come back if you restore, red lines are removed.';

  @override
  String get exportMarkdownAction => 'Export Markdown for players...';

  @override
  String get exportWikiAction => 'Export HTML wiki for players...';

  @override
  String get publishSuccess =>
      'Exported. GM-only and trashed pages were left out.';

  @override
  String get publishAll => 'All';

  @override
  String get publishSearch => 'Search';

  @override
  String get gmOnlyMark => 'Mark as GM only (hidden from exports)';

  @override
  String get gmOnlyUnmark => 'GM only: include in exports';

  @override
  String get toolsSectionTitle => 'Tools';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourBack => 'Back';

  @override
  String get tourNext => 'Next';

  @override
  String get tourDone => 'Start';

  @override
  String get tourCampaignsTitle => 'Campaigns';

  @override
  String get tourCampaignsBody =>
      'Each campaign is a separate world: sessions, characters, notes, maps and more live inside it.';

  @override
  String get tourKnowledgeTitle => 'Connect your lore';

  @override
  String get tourKnowledgeBody =>
      'Link notes, NPCs, places and factions with [[wikilinks]]; see how they relate in the graph and on the canvas.';

  @override
  String get tourSpaceTitle => 'Make it yours';

  @override
  String get tourSpaceBody =>
      'Pin places on maps, lay out the story on a timeline, and switch off the tools you do not use in Settings > Tools.';

  @override
  String get tourSafetyTitle => 'Your data stays safe';

  @override
  String get tourSafetyBody =>
      'Deleted items go to the trash for 30 days, notes keep a history, and exports can leave out GM-only content.';

  @override
  String get fearTrendLabel => 'Fear trend';

  @override
  String get encounterBoardTitle => 'Encounter board';

  @override
  String get encounterBoardActionFailed =>
      'Could not complete the action. Try again.';

  @override
  String get encounterBoardArrange => 'Arrange cards';

  @override
  String get encounterBoardDrag => 'Move card using its handle';

  @override
  String get encounterBoardResize => 'Resize card';

  @override
  String get encounterBoardRoster => 'Participants';

  @override
  String get encounterBoardCanvas => 'Board';

  @override
  String get encounterBoardPlaceAll => 'Place unplaced participants';

  @override
  String get encounterBoardPlace => 'Place on board';

  @override
  String get encounterBoardPlaced => 'Placed on board';

  @override
  String get encounterBoardCardActions => 'Card actions';

  @override
  String get encounterBoardExpand => 'Expand card';

  @override
  String get encounterBoardCollapse => 'Collapse card';

  @override
  String get encounterBoardLock => 'Lock position';

  @override
  String get encounterBoardUnlock => 'Unlock position';

  @override
  String get encounterBoardRemovePlacement => 'Remove from board';

  @override
  String get encounterBoardRemoveInstance => 'Remove from encounter';

  @override
  String get encounterBoardRemoveInstanceConfirm =>
      'Remove this adversary instance from the encounter?';

  @override
  String get encounterBoardDamage => 'Damage';

  @override
  String get encounterBoardExperience => 'Experience';

  @override
  String get encounterBoardMinions => 'Minion group';

  @override
  String get encounterBoardDetails => 'Full stat block';

  @override
  String get encounterBoardInitialComposition => 'Initial composition';

  @override
  String encounterBoardDamageReminder(String bonus) {
    return 'Damage bonus: $bonus on all adversaries; the GM applies it.';
  }

  @override
  String get encounterBoardAllRoles => 'All roles';

  @override
  String get encounterBoardAllTiers => 'All tiers';

  @override
  String get encounterBoardAllSources => 'All sources';

  @override
  String encounterBoardMemberCount(int count) {
    return '$count independent members';
  }

  @override
  String encounterBoardBudgetSummary(int spent, int budget) {
    return '$spent/$budget BP';
  }

  @override
  String get encounterBoardTemplateInUse =>
      'This adversary is used by an encounter. Remove its encounter instances before deleting the template.';

  @override
  String get encounterBoardTemplateWarning =>
      'Template edits update mechanics shown by existing encounters. Their current HP and Stress remain unchanged.';

  @override
  String get encounterBoardTemplateEditWarning =>
      'Template changes also update mechanics in existing encounters. Current HP, Stress and conditions are preserved.';

  @override
  String get builderTitle => 'Encounter builder';

  @override
  String get builderCatalog => 'Adversary catalog';

  @override
  String get builderDeck => 'Selected adversaries';

  @override
  String get builderSearch => 'Search names and descriptions';

  @override
  String get builderAllRoles => 'All roles';

  @override
  String get builderAllTiers => 'All tiers';

  @override
  String get builderAllSources => 'All sources';

  @override
  String get builderName => 'Encounter name';

  @override
  String get builderPcCount => 'Participating PCs';

  @override
  String get builderTier => 'Encounter tier';

  @override
  String get builderEnvironment => 'Environment (optional)';

  @override
  String get builderNoEnvironment => 'No environment';

  @override
  String get builderNormal => 'Normal';

  @override
  String get builderEasier => 'Easier / shorter (−1)';

  @override
  String get builderHarder => 'Harder / longer (+2)';

  @override
  String get builderDifficulty => 'Difficulty';

  @override
  String get builderDamage => 'All-adversary damage boost';

  @override
  String get builderNoDamage => 'No damage boost';

  @override
  String get builderDamageD4 => '+1d4 damage (−2 BP)';

  @override
  String get builderDamage2 => '+2 damage (−2 BP)';

  @override
  String get builderDamageHelp =>
      'Records GM intent. Apply the bonus when rolling damage.';

  @override
  String get builderAdd => 'Add selection';

  @override
  String get builderPreview => 'Preview';

  @override
  String get builderQuantity => 'Quantity';

  @override
  String get builderCustomName => 'Custom instance / group name';

  @override
  String get builderRole => 'Battle Points role';

  @override
  String get builderUnknown => 'Unknown — resolve cost';

  @override
  String get builderManualCost => 'Manual unit / party-sized group cost';

  @override
  String get builderCostReason => 'Reason for manual cost';

  @override
  String get builderManualAdjustment => 'Manual budget adjustment (signed)';

  @override
  String get builderAdjustmentReason => 'Reason for budget adjustment';

  @override
  String get builderManualHelp =>
      'Enter an explanation before entering a manual value. Clear the value to restore standard pricing.';

  @override
  String get builderSummary => 'Battle Points summary';

  @override
  String get builderBase => 'Base budget: 3 × PCs + 2';

  @override
  String get builderBudget => 'Adjusted budget';

  @override
  String get builderSpent => 'Spent';

  @override
  String get builderRemaining => 'Remaining';

  @override
  String get builderIncomplete =>
      'Incomplete: resolve unknown costs before creating an encounter.';

  @override
  String get builderEmpty =>
      'Add adversaries from the catalog. Each selection is a separate group.';

  @override
  String get builderTierAdvice =>
      'Tier mismatch: SRD 2.0 p. 93 recommends explicit stat adjustments for other tiers. Review stat blocks; no automatic scaling is applied.';

  @override
  String get builderMinionHelp =>
      'Minions cost one BP per party-sized group, rounded up per selection.';

  @override
  String get builderCreate => 'Create encounter board';

  @override
  String get builderOverTitle => 'Create above budget?';

  @override
  String get builderOverBody =>
      'This encounter spends more Battle Points than its adjusted budget. Confirm this deliberate GM choice.';

  @override
  String get builderConfirm => 'Create above budget';

  @override
  String get builderCancel => 'Cancel';

  @override
  String get builderRemove => 'Remove selection';

  @override
  String get builderSaved => 'Draft saved';

  @override
  String get builderSaving => 'Saving draft…';

  @override
  String get builderError =>
      'Could not save or create this encounter. Check the draft and catalog selections, then retry.';

  @override
  String get builderRetry => 'Retry';

  @override
  String get builderDraftError =>
      'This draft is missing, belongs to another campaign, or cannot be read.';

  @override
  String get builderResume => 'Resume draft';

  @override
  String get builderNew => 'Build with Battle Points';

  @override
  String get builderSoloAdjustment => 'Two or more Solos';

  @override
  String get builderLowerAdjustment => 'At least one lower-tier adversary';

  @override
  String get builderHeavyAdjustment => 'No Bruisers, Hordes, Leaders or Solos';

  @override
  String get builderManualLabel => 'Manual adjustment';

  @override
  String get builderSourceRole => 'Original source role';

  @override
  String get builderSource => 'Source';

  @override
  String get builderNoResults => 'No matching adversaries';

  @override
  String get builderInvalid =>
      'Enter a whole number within the supported range.';

  @override
  String get builderRoleMinion => 'Minion';

  @override
  String get builderRoleSocial => 'Social';

  @override
  String get builderRoleSupport => 'Support';

  @override
  String get builderRoleHorde => 'Horde';

  @override
  String get builderRoleRanged => 'Ranged';

  @override
  String get builderRoleSkulk => 'Skulk';

  @override
  String get builderRoleStandard => 'Standard';

  @override
  String get builderRoleLeader => 'Leader';

  @override
  String get builderRoleBruiser => 'Bruiser';

  @override
  String get builderRoleSolo => 'Solo';
}
