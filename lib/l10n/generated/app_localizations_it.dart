// Flutter's gen-l10n still emits the deprecated SDK localization delegates.
// Remove this workaround when the generator supports material_ui/cupertino_ui.
// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get create => 'Crea';

  @override
  String get edit => 'Modifica';

  @override
  String get delete => 'Elimina';

  @override
  String get campaignsNavLabel => 'Campagne';

  @override
  String get libraryNavLabel => 'Libreria';

  @override
  String get settingsNavLabel => 'Impostazioni';

  @override
  String get campaignsTitle => 'Campagne';

  @override
  String get newCampaignTooltip => 'Nuova campagna';

  @override
  String failedToLoadCampaigns(String error) {
    return 'Impossibile caricare le campagne: $error';
  }

  @override
  String get noCampaignsYetTitle => 'Nessuna campagna';

  @override
  String get noCampaignsYetSubtitle =>
      'Crea la tua prima campagna per iniziare';

  @override
  String get deleteCampaignTitle => 'Eliminare la campagna?';

  @override
  String deleteCampaignContent(String name) {
    return 'Questo elimina definitivamente \"$name\" e tutto ciò che contiene (sessioni, note e ogni altro dato della campagna). L\'operazione non può essere annullata.';
  }

  @override
  String get activeBadge => 'Attiva';

  @override
  String get noDescription => 'Nessuna descrizione';

  @override
  String sessionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioni',
      one: '$count sessione',
    );
    return '$_temp0';
  }

  @override
  String updatedOn(String date) {
    return 'Aggiornata il $date';
  }

  @override
  String get editCampaignTitle => 'Modifica campagna';

  @override
  String get newCampaignTitle => 'Nuova campagna';

  @override
  String get editCampaignTooltip => 'Modifica campagna';

  @override
  String get nameLabel => 'Nome';

  @override
  String get nameRequired => 'Il nome è obbligatorio';

  @override
  String get descriptionLabel => 'Descrizione';

  @override
  String failedToLoadCampaign(String error) {
    return 'Impossibile caricare la campagna: $error';
  }

  @override
  String get campaignNoLongerExists => 'Questa campagna non esiste più.';

  @override
  String get noDescriptionYet => 'Ancora nessuna descrizione.';

  @override
  String get overviewTitle => 'Panoramica';

  @override
  String get createdLabel => 'Creata il';

  @override
  String get lastUpdatedLabel => 'Ultimo aggiornamento';

  @override
  String get npcsTitle => 'PNG';

  @override
  String get placesTitle => 'Luoghi';

  @override
  String get factionsTitle => 'Fazioni';

  @override
  String get newWorldEntryTooltip => 'Nuovo';

  @override
  String get noWorldEntriesYet => 'Ancora nulla qui.';

  @override
  String get deleteWorldEntryTitle => 'Eliminare l\'elemento?';

  @override
  String get loadingEllipsis => 'Caricamento…';

  @override
  String noteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count note',
      one: '$count nota',
    );
    return '$_temp0';
  }

  @override
  String get notesTitle => 'Note';

  @override
  String get newNoteTooltip => 'Nuova nota';

  @override
  String get searchNotesHint => 'Cerca nelle note';

  @override
  String failedToLoadNotes(String error) {
    return 'Impossibile caricare le note: $error';
  }

  @override
  String get noNotesYet => 'Ancora nessuna nota — creane una per iniziare.';

  @override
  String noNotesMatch(String query) {
    return 'Nessuna nota corrisponde a \"$query\".';
  }

  @override
  String get untitledNote => 'Nota senza titolo';

  @override
  String get pinTooltip => 'Fissa';

  @override
  String get unpinTooltip => 'Rimuovi fissaggio';

  @override
  String get favoriteTooltip => 'Aggiungi ai preferiti';

  @override
  String get unfavoriteTooltip => 'Rimuovi dai preferiti';

  @override
  String get previewTooltip => 'Anteprima';

  @override
  String get editTooltip => 'Modifica';

  @override
  String get deleteNoteTooltip => 'Elimina nota';

  @override
  String get writeMarkdownHint =>
      'Scrivi in Markdown. Usa [[Titolo Nota]] per creare un collegamento.';

  @override
  String get deleteNoteTitle => 'Eliminare la nota?';

  @override
  String get deleteNoteContent =>
      'Va nel cestino e viene eliminata definitivamente dopo 30 giorni.';

  @override
  String get noteNoLongerExists => 'Questa nota non esiste più.';

  @override
  String failedToLoadNote(String error) {
    return 'Impossibile caricare la nota: $error';
  }

  @override
  String get linkedFromTitle => 'Collegata da';

  @override
  String get nothingHereYet => 'Ancora nulla da mostrare.';

  @override
  String get addTagAction => 'Aggiungi tag';

  @override
  String get tagNameHint => 'Nome del tag';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get windowSectionTitle => 'Finestra';

  @override
  String get windowNotSupported =>
      'La gestione della finestra è disponibile solo su desktop.';

  @override
  String get fullscreenWindowedLabel => 'Schermo intero / finestra';

  @override
  String get toggleFullscreenButton => 'Attiva/disattiva schermo intero';

  @override
  String get windowSizePresetLabel => 'Dimensione finestra predefinita';

  @override
  String get presetCompact => 'Compatta';

  @override
  String get presetMedium => 'Media';

  @override
  String get presetLarge => 'Grande';

  @override
  String get presetUltrawide => 'Ultrawide';

  @override
  String get presetCustom => 'Personalizzata';

  @override
  String get languageSectionTitle => 'Lingua';

  @override
  String get languageSettingSubtitle => 'Scegli la lingua dell\'app.';

  @override
  String get chooseLanguageTitle => 'Scegli la lingua';

  @override
  String get chooseLanguageSubtitle =>
      'Potrai cambiarla in seguito dalle Impostazioni.';

  @override
  String get charactersTitle => 'Personaggi';

  @override
  String get newCharacterTooltip => 'Nuovo personaggio';

  @override
  String get newCharacterTitle => 'Nuovo personaggio';

  @override
  String get editCharacterTitle => 'Modifica personaggio';

  @override
  String failedToLoadCharacters(String error) {
    return 'Impossibile caricare i personaggi: $error';
  }

  @override
  String get noCharactersYet => 'Ancora nessun personaggio.';

  @override
  String get classLabel => 'Classe';

  @override
  String get levelLabel => 'Livello';

  @override
  String get hpMaxLabel => 'PF massimi';

  @override
  String get stressMaxLabel => 'Stress massimo';

  @override
  String get armorMaxLabel => 'Armatura massima';

  @override
  String get hopeLabel => 'Speranza';

  @override
  String get hpLabel => 'PF';

  @override
  String get stressLabel => 'Stress';

  @override
  String get armorLabel => 'Armatura';

  @override
  String levelLine(int level) {
    return 'Livello $level';
  }

  @override
  String classAndLevelLine(String className, int level) {
    return '$className · Livello $level';
  }

  @override
  String get deleteCharacterTitle => 'Eliminare il personaggio?';

  @override
  String deleteCharacterContent(String name) {
    return 'Questo elimina definitivamente \"$name\". L\'operazione non può essere annullata.';
  }

  @override
  String characterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaggi',
      one: '$count personaggio',
    );
    return '$_temp0';
  }

  @override
  String get fearTitle => 'Paura';

  @override
  String get resetAction => 'Azzera';

  @override
  String get completeAction => 'Completa';

  @override
  String get reopenAction => 'Riapri';

  @override
  String get newCountdownTitle => 'Nuovo countdown';

  @override
  String get newCountdownTooltip => 'Nuovo countdown';

  @override
  String get countdownTypeLabel => 'Tipo';

  @override
  String get countdownTypeNumeric => 'Numerico';

  @override
  String get countdownTypeSegmented => 'A segmenti';

  @override
  String get countdownMaxLabel => 'Massimo';

  @override
  String get countdownMaxInvalid => 'Deve essere almeno 1';

  @override
  String get countdownsTitle => 'Countdown';

  @override
  String get noCountdownsYet => 'Ancora nessun countdown.';

  @override
  String get sessionCardTitle => 'Sessione';

  @override
  String get noActiveSession => 'Nessuna sessione attiva';

  @override
  String sessionInProgress(int number) {
    return 'Sessione $number in corso';
  }

  @override
  String get startSessionAction => 'Avvia sessione';

  @override
  String get resumeSessionAction => 'Riprendi sessione';

  @override
  String sessionAppBarTitle(int number) {
    return 'Sessione $number';
  }

  @override
  String get endSessionAction => 'Termina sessione';

  @override
  String get endSessionTitle => 'Terminare questa sessione?';

  @override
  String get endSessionContent =>
      'Puoi salvare gli appunti come nota permanente, oppure scartarli.';

  @override
  String get endSessionWithoutSaving => 'Scarta';

  @override
  String get endSessionSaveAsNote => 'Salva come nota';

  @override
  String sessionRecapNoteTitle(int number) {
    return 'Resoconto sessione $number';
  }

  @override
  String get sessionScratchpadTitle => 'Appunti di sessione';

  @override
  String get sessionScratchpadHint =>
      'Appunti rapidi per questa sessione — alla fine ti verrà proposto di salvarli come nota permanente.';

  @override
  String get libraryTitle => 'Libreria';

  @override
  String get adversariesTabLabel => 'Avversari';

  @override
  String get environmentsTabLabel => 'Ambienti';

  @override
  String get aboutTabLabel => 'Info';

  @override
  String get roleLabel => 'Ruolo';

  @override
  String get tierLabel => 'Livello';

  @override
  String get typeLabel => 'Tipo';

  @override
  String get difficultyLabel => 'Difficoltà';

  @override
  String get thresholdsLabel => 'Soglie';

  @override
  String get attackLabel => 'Attacco';

  @override
  String get motivesAndTacticsLabel => 'Motivazioni e tattiche';

  @override
  String get impulsesLabel => 'Impulsi';

  @override
  String get potentialAdversariesLabel => 'Possibili avversari';

  @override
  String get newAdversaryTooltip => 'Nuovo avversario';

  @override
  String get newAdversaryTitle => 'Nuovo avversario';

  @override
  String get editAdversaryTitle => 'Modifica avversario';

  @override
  String get searchAdversariesHint => 'Cerca avversari';

  @override
  String get noAdversariesFound => 'Nessun avversario trovato.';

  @override
  String tierLine(int tier) {
    return 'Livello $tier';
  }

  @override
  String tierAndRoleLine(int tier, String role) {
    return 'Livello $tier · $role';
  }

  @override
  String get newEnvironmentTooltip => 'Nuovo ambiente';

  @override
  String get newEnvironmentTitle => 'Nuovo ambiente';

  @override
  String get editEnvironmentTitle => 'Modifica ambiente';

  @override
  String get searchEnvironmentsHint => 'Cerca ambienti';

  @override
  String get noEnvironmentsFound => 'Nessun ambiente trovato.';

  @override
  String tierAndTypeLine(int tier, String type) {
    return 'Livello $tier · $type';
  }

  @override
  String get searchReferenceHint => 'Cerca nel riferimento';

  @override
  String get noReferenceResults => 'Nessun risultato.';

  @override
  String get categoryClass => 'Classi';

  @override
  String get categorySubclass => 'Sottoclassi';

  @override
  String get categoryDomain => 'Domini';

  @override
  String get categoryAncestry => 'Origini';

  @override
  String get categoryCommunity => 'Comunità';

  @override
  String get categoryAbility => 'Abilità';

  @override
  String get categoryWeapon => 'Armi';

  @override
  String get categoryArmor => 'Armature';

  @override
  String get categoryItem => 'Oggetti';

  @override
  String get categoryConsumable => 'Consumabili';

  @override
  String get categoryTransformation => 'Trasformazioni';

  @override
  String get categoryMotherboardAugment => 'Potenziamenti Scheda Madre';

  @override
  String get aboutSrdTitle => 'Daggerheart SRD';

  @override
  String get aboutSrdBody =>
      'I contenuti di Avversari, Ambienti e Riferimento in questa Libreria provengono dal System Reference Document di Daggerheart, usato su licenza — vedi l\'attribuzione qui sotto. I contenuti che crei tu (homebrew) sono contrassegnati separatamente e non vengono mai sovrascritti dagli aggiornamenti dell\'app.';

  @override
  String get fieldCharacterDescription => 'Descrizione del personaggio';

  @override
  String get fieldClothes => 'Abiti';

  @override
  String get fieldEyes => 'Occhi';

  @override
  String get fieldBody => 'Corporatura';

  @override
  String get fieldSkin => 'Pelle';

  @override
  String get fieldAttitude => 'Atteggiamento';

  @override
  String get fieldDomain1 => 'Dominio 1';

  @override
  String get fieldDomain2 => 'Dominio 2';

  @override
  String get fieldEvasion => 'Schivata';

  @override
  String get fieldStartingItems => 'Oggetti iniziali';

  @override
  String get fieldSubclass1 => 'Sottoclasse 1';

  @override
  String get fieldSubclass2 => 'Sottoclasse 2';

  @override
  String get fieldSuggestedTraits => 'Caratteristiche suggerite';

  @override
  String get fieldSuggestedPrimary => 'Arma primaria suggerita';

  @override
  String get fieldSuggestedSecondary => 'Arma secondaria suggerita';

  @override
  String get fieldSuggestedArmor => 'Armatura suggerita';

  @override
  String get fieldClassFeats => 'Tratti di classe';

  @override
  String get fieldBackgrounds => 'Background';

  @override
  String get fieldFeats => 'Tratti';

  @override
  String get fieldFoundations => 'Fondamenta';

  @override
  String get fieldSpecializations => 'Specializzazioni';

  @override
  String get fieldSpellcastTrait => 'Caratteristica d\'incantesimo';

  @override
  String get fieldRecall => 'Costo di richiamo';

  @override
  String get fieldPrimaryOrSecondary => 'Primaria/Secondaria';

  @override
  String get fieldPhysicalOrMagical => 'Fisico/Magico';

  @override
  String get fieldTrait => 'Caratteristica';

  @override
  String get fieldRange => 'Gittata';

  @override
  String get fieldDamage => 'Danno';

  @override
  String get fieldBurden => 'Ingombro';

  @override
  String get fieldBaseThresholds => 'Soglie base';

  @override
  String get fieldBaseScore => 'Punteggio armatura base';

  @override
  String get fieldRoll => 'Tiro';

  @override
  String get fieldSource => 'Fonte';

  @override
  String get fieldCredits => 'Crediti';

  @override
  String get fieldEffect => 'Effetto';

  @override
  String get fieldMaterials => 'Materiali';

  @override
  String get fieldActions => 'Azioni';

  @override
  String get encountersTitle => 'Encounter';

  @override
  String get newEncounterTooltip => 'Nuovo encounter';

  @override
  String get newEncounterTitle => 'Nuovo encounter';

  @override
  String get noEncountersYet => 'Ancora nessun encounter.';

  @override
  String encounterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count encounter',
      one: '$count encounter',
    );
    return '$_temp0';
  }

  @override
  String get encounterStatusPrepared => 'In preparazione';

  @override
  String get encounterStatusActive => 'Attivo';

  @override
  String get encounterStatusCompleted => 'Completato';

  @override
  String get encounterNoLongerExists => 'Questo encounter non esiste più.';

  @override
  String get environmentLabel => 'Ambiente';

  @override
  String get noEnvironmentSelected => 'Nessun ambiente selezionato';

  @override
  String get selectAction => 'Seleziona';

  @override
  String get selectEnvironmentTitle => 'Seleziona ambiente';

  @override
  String get clearSelectionAction => 'Rimuovi selezione';

  @override
  String get addAdversaryTitle => 'Aggiungi avversario';

  @override
  String get doneAction => 'Fatto';

  @override
  String get objectivesLabel => 'Obiettivi';

  @override
  String get notesLabel => 'Note';

  @override
  String get rewardsLabel => 'Ricompense';

  @override
  String get deleteEncounterTitle => 'Eliminare l\'encounter?';

  @override
  String get deleteEncounterContent =>
      'L\'operazione non può essere annullata.';

  @override
  String get startEncounterAction => 'Avvia encounter';

  @override
  String get completeEncounterAction => 'Completa encounter';

  @override
  String get duplicateAction => 'Duplica';

  @override
  String get removeAction => 'Rimuovi';

  @override
  String get defeatedLabel => 'Sconfitto';

  @override
  String get commandPaletteTooltip => 'Tavolozza comandi';

  @override
  String get commandPaletteHint => 'Cerca o digita un comando...';

  @override
  String get commandGoToCampaigns => 'Vai a Campagne';

  @override
  String get commandGoToLibrary => 'Vai a Libreria';

  @override
  String get commandGoToSettings => 'Vai a Impostazioni';

  @override
  String get commandToggleFullscreen => 'Attiva/disattiva schermo intero';

  @override
  String get noCommandResults => 'Nessun risultato.';

  @override
  String get shortcutsSectionTitle => 'Scorciatoie';

  @override
  String get shortcutCommandPaletteLabel => 'Apri tavolozza comandi';

  @override
  String get shortcutToggleFullscreenLabel => 'Attiva/disattiva schermo intero';

  @override
  String get changeShortcutAction => 'Cambia';

  @override
  String get recordShortcutTitle => 'Premi una combinazione di tasti';

  @override
  String get pressKeysHint =>
      'Premi ora la nuova combinazione di tasti, oppure Annulla per mantenere quella attuale.';

  @override
  String get shortcutConflict =>
      'Questa combinazione è già usata da un\'altra scorciatoia.';

  @override
  String get graphViewTitle => 'Grafo della Conoscenza';

  @override
  String get localGraphTitle => 'Grafo Locale';

  @override
  String get showFullGraphAction => 'Mostra grafo completo';

  @override
  String get noGraphDataYet =>
      'Ancora nessun collegamento — collega alcune entità per vederle qui.';

  @override
  String get viewInGraphAction => 'Vedi nel grafo';

  @override
  String linkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count collegamenti',
      one: '$count collegamento',
    );
    return '$_temp0';
  }

  @override
  String get storyCanvasTitle => 'Story Canvas';

  @override
  String get addStickyNoteAction => 'Aggiungi nota adesiva';

  @override
  String get addEntityToCanvasAction => 'Aggiungi entità';

  @override
  String get emptyCanvasHint =>
      'Bacheca vuota — aggiungi un\'entità o una nota adesiva per iniziare.';

  @override
  String get removeFromCanvasAction => 'Rimuovi dalla bacheca';

  @override
  String get stickyNoteHint => 'Scrivi una nota...';

  @override
  String canvasNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi',
      one: '$count elemento',
    );
    return '$_temp0';
  }

  @override
  String get linksSectionTitle => 'Collegamenti';

  @override
  String get addLinkAction => 'Aggiungi collegamento';

  @override
  String get linkToEntityTitle => 'Collega a...';

  @override
  String get searchToLinkHint => 'Cerca per collegare';

  @override
  String get typeToSearchHint => 'Digita per cercare';

  @override
  String get noOutgoingLinks => 'Nessun collegamento in uscita.';

  @override
  String get noBacklinksYet => 'Ancora nessun collegamento verso qui.';

  @override
  String get removeLinkTooltip => 'Rimuovi collegamento';

  @override
  String get exportCampaignAction => 'Esporta campagna...';

  @override
  String get exportCampaignSuccess => 'Campagna esportata.';

  @override
  String get exportCampaignFailed =>
      'Impossibile esportare la campagna — controlla i log.';

  @override
  String get importCampaignTooltip => 'Importa campagna...';

  @override
  String importCampaignSuccess(String name) {
    return '\"$name\" importata.';
  }

  @override
  String importCampaignAlreadyExists(String name) {
    return '\"$name\" è già stata importata.';
  }

  @override
  String get importCampaignInvalidFile =>
      'Questo non sembra un file .dhcampaign valido.';

  @override
  String get importCampaignUnsupportedFormat =>
      'Questo file campagna è stato esportato da una versione più recente di Embervault.';

  @override
  String get backupsSectionTitle => 'Backup';

  @override
  String get backupNowAction => 'Esegui backup ora';

  @override
  String get backupCreated => 'Backup creato.';

  @override
  String get backupFailed => 'Backup non riuscito — controlla i log.';

  @override
  String get noBackupsYet => 'Ancora nessun backup.';

  @override
  String get restoreAction => 'Ripristina';

  @override
  String get deleteBackupTooltip => 'Elimina backup';

  @override
  String get restoreConfirmTitle => 'Ripristinare questo backup?';

  @override
  String get restoreConfirmContent =>
      'Questo sostituirà tutto con lo stato di questo backup, ma solo dopo aver riavviato l\'app — fino ad allora non perdi nulla.';

  @override
  String get restoreStagedTitle => 'Riavvio necessario';

  @override
  String get restoreStagedContent =>
      'Chiudi e riapri Embervault per completare il ripristino di questo backup.';

  @override
  String get closeAppAction => 'Chiudi l\'app ora';

  @override
  String get syncSectionTitle => 'Sincronizzazione';

  @override
  String get syncLocalOnlyExplanation =>
      'Embervault salva tutto solo su questo dispositivo. La sincronizzazione cloud e una Player View per altri dispositivi sono previste in un futuro aggiornamento — vedi ADR-007.';

  @override
  String get syncStatusLocalOnly => 'Solo locale';

  @override
  String get syncStatusConnected => 'Connesso';

  @override
  String get syncStatusSyncing => 'Sincronizzazione...';

  @override
  String get syncStatusError => 'Errore di sincronizzazione';

  @override
  String get playerViewTitle => 'Player View';

  @override
  String get playerViewEntryTitle => 'Player View';

  @override
  String get dataSectionTitle => 'Dati';

  @override
  String get refreshSrdContentAction => 'Aggiorna contenuti SRD';

  @override
  String get refreshSrdContentSubtitle =>
      'Rilegge dal disco i file SRD inclusi nell\'app — usalo dopo aver modificato un file di traduzione, senza aspettare un aggiornamento dell\'app. Non tocca mai i tuoi contenuti homebrew.';

  @override
  String get srdContentRefreshed => 'Contenuti SRD aggiornati.';

  @override
  String get srdContentRefreshFailed =>
      'Impossibile aggiornare i contenuti SRD — controlla i log.';

  @override
  String get srdCleanupTitle => 'Pulisci voci SRD duplicate';

  @override
  String srdCleanupSubtitle(int count) {
    return 'Rilevate $count voci SRD duplicate da una versione precedente dell\'app. La pulizia sposta i riferimenti (incontri, canvas, tag) sulla voce corretta e rimuove i duplicati. I tuoi contenuti homebrew non vengono toccati.';
  }

  @override
  String get srdCleanupAction => 'Pulisci duplicati';

  @override
  String get srdCleanupConfirmTitle => 'Pulire le voci SRD duplicate?';

  @override
  String srdCleanupConfirmMessage(int count) {
    return 'Verranno rimosse $count voci SRD duplicate. I riferimenti in incontri, canvas e tag vengono migrati automaticamente. I tuoi contenuti homebrew non vengono toccati.';
  }

  @override
  String srdCleanupDone(int count) {
    return 'Rimosse $count voci SRD duplicate.';
  }

  @override
  String get decreaseValue => 'Diminuisci valore';

  @override
  String get increaseValue => 'Aumenta valore';

  @override
  String get workspaceTitle => 'Workspace';

  @override
  String get workspaceOpen => 'Apri workspace';

  @override
  String get workspaceNewCard => 'Nuova scheda';

  @override
  String get workspaceOpenBeside => 'Apri affiancato';

  @override
  String get workspaceCloseTab => 'Chiudi tab';

  @override
  String get workspaceMaximize => 'Concentra sul pannello';

  @override
  String get workspaceRestore => 'Ripristina pannelli';

  @override
  String get workspaceSidebar => 'Esplora schede';

  @override
  String get workspaceSearchHint => 'Cerca schede';

  @override
  String get workspaceAllTypes => 'Tutti i tipi';

  @override
  String get workspaceSortName => 'Nome';

  @override
  String get workspaceSortRecent => 'Ultima modifica';

  @override
  String get workspaceNewFolder => 'Nuova cartella';

  @override
  String get workspaceFolderName => 'Nome cartella';

  @override
  String get workspaceParentFolder => 'Cartella superiore';

  @override
  String get workspaceRootFolder => 'Senza cartella';

  @override
  String get workspaceMoveSelection => 'Sposta selezione';

  @override
  String workspaceSelectedCount(int count) {
    return '$count selezionati';
  }

  @override
  String get workspaceResizePane => 'Ridimensiona pannelli';

  @override
  String get workspaceNoResults => 'Nessuna scheda corrisponde alla ricerca.';

  @override
  String get workspaceRecent => 'Recenti';

  @override
  String get workspaceCreateError => 'Impossibile creare la scheda. Riprova.';

  @override
  String get workspaceLimit => 'Chiudi un tab prima di aprirne un altro.';

  @override
  String get workspaceDeleteFolder => 'Rimuovi cartella, conserva schede';

  @override
  String get workspaceOpenSelection => 'Apri selezionati';

  @override
  String get workspaceClearSelection => 'Annulla selezione';

  @override
  String get workspaceNotFound => 'Questa scheda non è più disponibile.';

  @override
  String get workspaceFolderInvalid => 'Scegli una cartella superiore diversa.';

  @override
  String get worldPropertiesTitle => 'Proprietà';

  @override
  String get worldAddProperty => 'Aggiungi proprietà';

  @override
  String get worldPropertyName => 'Nome proprietà';

  @override
  String get worldPropertyType => 'Tipo';

  @override
  String get worldPropertyValue => 'Valore';

  @override
  String get worldInvalidValue => 'Inserisci un valore valido per questo tipo.';

  @override
  String get worldPropertyText => 'Testo';

  @override
  String get worldPropertyNumber => 'Numero';

  @override
  String get worldPropertyFlag => 'Sì / No';

  @override
  String get worldPropertyDate => 'Data';

  @override
  String get worldValueYes => 'Sì';

  @override
  String get worldValueNo => 'No';

  @override
  String get worldBlocksTitle => 'Sezioni';

  @override
  String get worldAddBlock => 'Aggiungi sezione';

  @override
  String get worldBlockTitle => 'Titolo sezione';

  @override
  String get worldBlockContent => 'Contenuto';

  @override
  String get worldMoveUp => 'Sposta in alto';

  @override
  String get worldMoveDown => 'Sposta in basso';

  @override
  String worldDeleteField(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get peekOpen => 'Apri scheda';

  @override
  String get peekPreview => 'Anteprima scheda';

  @override
  String get appearanceTitle => 'Aspetto';

  @override
  String get appearanceSubtitle =>
      'Scegli il tema pergamena chiaro, inchiostro scuro oppure segui il sistema.';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get reduceTransparencyTitle => 'Riduci trasparenze';

  @override
  String get reduceTransparencySubtitle =>
      'Usa pannelli opachi. Sempre attivo su schermi piccoli, con movimento ridotto o contrasto elevato.';

  @override
  String get componentGalleryTitle => 'Galleria componenti';

  @override
  String get componentGallerySubtitle =>
      'Colori, tipografia, controlli e superfici condivisi nel tema attuale.';

  @override
  String get attachmentChoose => 'Scegli immagine';

  @override
  String get attachmentRemove => 'Rimuovi immagine';

  @override
  String get attachmentCropTitle => 'Ritaglia immagine';

  @override
  String get attachmentInvalid =>
      'Impossibile usare questa immagine (PNG, JPG, WebP o GIF, fino a 10 MB).';

  @override
  String get mapsTitle => 'Mappe';

  @override
  String get newMapTooltip => 'Nuova mappa';

  @override
  String get noMapsYet => 'Nessuna mappa. Aggiungine una da un\'immagine.';

  @override
  String get mapNameTitle => 'Nome della mappa';

  @override
  String get pinLabelTitle => 'Pin';

  @override
  String get pinLabel => 'Etichetta';

  @override
  String get pinLinkLabel => 'Card collegata';

  @override
  String get pinNoLink => 'Nessun collegamento';

  @override
  String get pinColor => 'Colore';

  @override
  String get pinIcon => 'Icona';

  @override
  String get mapHint =>
      'Tieni premuto (o clic destro) sulla mappa per aggiungere un pin.';

  @override
  String mapPinsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pin',
      one: '1 pin',
      zero: 'Nessun pin',
    );
    return '$_temp0';
  }

  @override
  String get openCard => 'Apri la card';

  @override
  String get undoAction => 'Annulla';

  @override
  String get redoAction => 'Ripristina';

  @override
  String get fitViewAction => 'Adatta alla vista';

  @override
  String get addImageNodeAction => 'Aggiungi immagine';

  @override
  String get addGroupAction => 'Aggiungi gruppo';

  @override
  String get groupDefaultTitle => 'Gruppo';

  @override
  String get timelineTitle => 'Cronologia';

  @override
  String get addTrackAction => 'Aggiungi traccia';

  @override
  String get noTracksYet =>
      'Nessuna traccia. Aggiungine una per iniziare la cronologia.';

  @override
  String get trackTitle => 'Traccia';

  @override
  String get eventTitle => 'Evento';

  @override
  String get eventStartDay => 'Giorno di inizio';

  @override
  String get eventEndDay => 'Giorno di fine (facoltativo)';

  @override
  String get eventInvalid => 'Inserisci un titolo e giorni interi.';

  @override
  String get timelineHint =>
      'Tieni premuto (o clic destro) su una riga per aggiungere un evento.';

  @override
  String get trashTitle => 'Cestino';

  @override
  String get trashEmpty => 'Il cestino è vuoto.';

  @override
  String trashDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restano $count giorni',
      one: 'Resta 1 giorno',
      zero: 'Eliminato oggi',
    );
    return '$_temp0';
  }

  @override
  String get restoreFromTrash => 'Ripristina';

  @override
  String get deleteForever => 'Elimina definitivamente';

  @override
  String get deleteForeverTitle => 'Eliminare definitivamente?';

  @override
  String deleteForeverContent(String title) {
    return '\"$title\" verrà rimosso in modo permanente, con i suoi collegamenti e la cronologia.';
  }

  @override
  String get historyTitle => 'Cronologia';

  @override
  String get historyEmpty => 'Nessuna versione precedente.';

  @override
  String get historyRestore => 'Ripristina questa versione';

  @override
  String get historyRestored => 'Versione ripristinata.';

  @override
  String get historyIdentical => 'Identica al testo attuale.';

  @override
  String get subpageAdd => 'Nuova sottopagina';

  @override
  String get subpagesTitle => 'Sottopagine';

  @override
  String get noteMove => 'Sposta sotto…';

  @override
  String get noteMoveToTop => 'Primo livello';

  @override
  String get noteMoveInvalid =>
      'Una nota non può essere spostata sotto sé stessa né oltre 5 livelli.';

  @override
  String get revisionDiffHint =>
      'Le righe verdi tornano se ripristini, quelle rosse vengono rimosse.';

  @override
  String get exportMarkdownAction => 'Esporta Markdown per i giocatori...';

  @override
  String get exportWikiAction => 'Esporta wiki HTML per i giocatori...';

  @override
  String get publishSuccess =>
      'Esportato. Le pagine solo GM e quelle nel cestino sono state escluse.';

  @override
  String get publishAll => 'Tutto';

  @override
  String get publishSearch => 'Cerca';

  @override
  String get gmOnlyMark => 'Segna come solo GM (esclusa dagli export)';

  @override
  String get gmOnlyUnmark => 'Solo GM: includi negli export';

  @override
  String get toolsSectionTitle => 'Strumenti';

  @override
  String get tourSkip => 'Salta';

  @override
  String get tourBack => 'Indietro';

  @override
  String get tourNext => 'Avanti';

  @override
  String get tourDone => 'Inizia';

  @override
  String get tourCampaignsTitle => 'Campagne';

  @override
  String get tourCampaignsBody =>
      'Ogni campagna è un mondo a sé: sessioni, personaggi, note, mappe e altro vivono al suo interno.';

  @override
  String get tourKnowledgeTitle => 'Collega la tua storia';

  @override
  String get tourKnowledgeBody =>
      'Collega note, PNG, luoghi e fazioni con i [[wikilink]]; guarda come si relazionano nel grafo e nel canvas.';

  @override
  String get tourSpaceTitle => 'Fallo tuo';

  @override
  String get tourSpaceBody =>
      'Fissa i luoghi sulle mappe, ordina la storia su una cronologia e disattiva gli strumenti che non usi in Impostazioni > Strumenti.';

  @override
  String get tourSafetyTitle => 'I tuoi dati al sicuro';

  @override
  String get tourSafetyBody =>
      'Gli elementi eliminati restano nel cestino per 30 giorni, le note hanno una cronologia e gli export possono escludere i contenuti solo GM.';

  @override
  String get fearTrendLabel => 'Andamento della Paura';

  @override
  String get encounterBoardTitle => 'Lavagna incontri';

  @override
  String get encounterBoardActionFailed =>
      'Impossibile completare l’azione. Riprova.';

  @override
  String get encounterBoardArrange => 'Disponi le schede';

  @override
  String get encounterBoardDrag => 'Sposta la scheda dalla maniglia';

  @override
  String get encounterBoardResize => 'Ridimensiona la scheda';

  @override
  String get encounterBoardRoster => 'Partecipanti';

  @override
  String get encounterBoardCanvas => 'Lavagna';

  @override
  String get encounterBoardPlaceAll => 'Posiziona i partecipanti mancanti';

  @override
  String get encounterBoardPlace => 'Posiziona sulla lavagna';

  @override
  String get encounterBoardPlaced => 'Posizionato sulla lavagna';

  @override
  String get encounterBoardCardActions => 'Azioni della scheda';

  @override
  String get encounterBoardExpand => 'Espandi scheda';

  @override
  String get encounterBoardCollapse => 'Comprimi scheda';

  @override
  String get encounterBoardLock => 'Blocca posizione';

  @override
  String get encounterBoardUnlock => 'Sblocca posizione';

  @override
  String get encounterBoardRemovePlacement => 'Rimuovi dalla lavagna';

  @override
  String get encounterBoardRemoveInstance => 'Rimuovi dall’incontro';

  @override
  String get encounterBoardRemoveInstanceConfirm =>
      'Rimuovere questa istanza di avversario dall’incontro?';

  @override
  String get encounterBoardDamage => 'Danni';

  @override
  String get encounterBoardExperience => 'Esperienze';

  @override
  String get encounterBoardMinions => 'Gruppo di servitori';

  @override
  String get encounterBoardDetails => 'Scheda completa';

  @override
  String get encounterBoardInitialComposition => 'Composizione iniziale';

  @override
  String encounterBoardDamageReminder(String bonus) {
    return 'Bonus ai danni: $bonus per tutti gli avversari; applicazione manuale del GM.';
  }

  @override
  String get encounterBoardAllRoles => 'Tutti i ruoli';

  @override
  String get encounterBoardAllTiers => 'Tutti i ranghi';

  @override
  String get encounterBoardAllSources => 'Tutte le fonti';

  @override
  String encounterBoardMemberCount(int count) {
    return '$count membri indipendenti';
  }

  @override
  String encounterBoardBudgetSummary(int spent, int budget) {
    return '$spent/$budget PB';
  }

  @override
  String get encounterBoardTemplateInUse =>
      'Questo avversario è usato in un incontro. Rimuovi le sue istanze dagli incontri prima di eliminare il modello.';

  @override
  String get encounterBoardTemplateWarning =>
      'Le modifiche al modello aggiornano la meccanica mostrata negli incontri esistenti. PF e Stress correnti vengono conservati.';

  @override
  String get encounterBoardTemplateEditWarning =>
      'Le modifiche al modello aggiornano anche le meccaniche negli incontri esistenti. PF attuali, Stress e condizioni vengono mantenuti.';

  @override
  String get builderTitle => 'Compositore di incontri';

  @override
  String get builderCatalog => 'Catalogo avversari';

  @override
  String get builderDeck => 'Avversari selezionati';

  @override
  String get builderSearch => 'Cerca nomi e descrizioni';

  @override
  String get builderAllRoles => 'Tutti i ruoli';

  @override
  String get builderAllTiers => 'Tutti i ranghi';

  @override
  String get builderAllSources => 'Tutte le fonti';

  @override
  String get builderName => 'Nome dell\'incontro';

  @override
  String get builderPcCount => 'PG partecipanti';

  @override
  String get builderTier => 'Rango dell\'incontro';

  @override
  String get builderEnvironment => 'Ambiente (facoltativo)';

  @override
  String get builderNoEnvironment => 'Nessun ambiente';

  @override
  String get builderNormal => 'Normale';

  @override
  String get builderEasier => 'Più facile / breve (−1)';

  @override
  String get builderHarder => 'Più difficile / lungo (+2)';

  @override
  String get builderDifficulty => 'Difficoltà';

  @override
  String get builderDamage => 'Bonus ai danni di tutti gli avversari';

  @override
  String get builderNoDamage => 'Nessun bonus ai danni';

  @override
  String get builderDamageD4 => '+1d4 danni (−2 PB)';

  @override
  String get builderDamage2 => '+2 danni (−2 PB)';

  @override
  String get builderDamageHelp =>
      'Registra la scelta del GM. Applica il bonus quando tiri i danni.';

  @override
  String get builderAdd => 'Aggiungi selezione';

  @override
  String get builderPreview => 'Anteprima';

  @override
  String get builderQuantity => 'Quantità';

  @override
  String get builderCustomName => 'Nome personalizzato dell\'istanza / gruppo';

  @override
  String get builderRole => 'Ruolo per i Punti Battaglia';

  @override
  String get builderUnknown => 'Sconosciuto — definisci il costo';

  @override
  String get builderManualCost => 'Costo manuale per unità / gruppo pari ai PG';

  @override
  String get builderCostReason => 'Motivo del costo manuale';

  @override
  String get builderManualAdjustment =>
      'Modifica manuale al budget (con segno)';

  @override
  String get builderAdjustmentReason => 'Motivo della modifica al budget';

  @override
  String get builderManualHelp =>
      'Inserisci una spiegazione prima del valore manuale. Cancella il valore per ripristinare il costo standard.';

  @override
  String get builderSummary => 'Riepilogo Punti Battaglia';

  @override
  String get builderBase => 'Budget base: 3 × PG + 2';

  @override
  String get builderBudget => 'Budget modificato';

  @override
  String get builderSpent => 'Spesi';

  @override
  String get builderRemaining => 'Rimanenti';

  @override
  String get builderIncomplete =>
      'Incompleto: definisci i costi sconosciuti prima di creare l\'incontro.';

  @override
  String get builderEmpty =>
      'Aggiungi avversari dal catalogo. Ogni selezione è un gruppo separato.';

  @override
  String get builderTierAdvice =>
      'Ranghi diversi: il SRD 2.0 p. 93 raccomanda modifiche esplicite alle statistiche. Controlla le schede; non viene applicata alcuna modifica automatica.';

  @override
  String get builderMinionHelp =>
      'Gli scagnozzi costano un PB per gruppo pari ai PG, arrotondato per eccesso per selezione.';

  @override
  String get builderCreate => 'Crea la plancia dell\'incontro';

  @override
  String get builderOverTitle => 'Creare oltre il budget?';

  @override
  String get builderOverBody =>
      'Questo incontro spende più Punti Battaglia del budget modificato. Conferma questa scelta deliberata del GM.';

  @override
  String get builderConfirm => 'Crea oltre il budget';

  @override
  String get builderCancel => 'Annulla';

  @override
  String get builderRemove => 'Rimuovi selezione';

  @override
  String get builderSaved => 'Bozza salvata';

  @override
  String get builderSaving => 'Salvataggio bozza…';

  @override
  String get builderError =>
      'Impossibile salvare o creare l\'incontro. Controlla la bozza e gli avversari selezionati, poi riprova.';

  @override
  String get builderRetry => 'Riprova';

  @override
  String get builderDraftError =>
      'La bozza è assente, appartiene a un\'altra campagna o non è leggibile.';

  @override
  String get builderResume => 'Riprendi bozza';

  @override
  String get builderNew => 'Componi con i Punti Battaglia';

  @override
  String get builderSoloAdjustment => 'Due o più Solitari';

  @override
  String get builderLowerAdjustment =>
      'Almeno un avversario di rango inferiore';

  @override
  String get builderHeavyAdjustment =>
      'Nessun Bruto, Orda, Condottiero o Solitario';

  @override
  String get builderManualLabel => 'Modifica manuale';

  @override
  String get builderSourceRole => 'Ruolo originale nella fonte';

  @override
  String get builderSource => 'Fonte';

  @override
  String get builderNoResults => 'Nessun avversario corrispondente';

  @override
  String get builderInvalid =>
      'Inserisci un numero intero nell\'intervallo consentito.';

  @override
  String get builderRoleMinion => 'Scagnozzo';

  @override
  String get builderRoleSocial => 'Controparte';

  @override
  String get builderRoleSupport => 'Supporto';

  @override
  String get builderRoleHorde => 'Orda';

  @override
  String get builderRoleRanged => 'Tiratore';

  @override
  String get builderRoleSkulk => 'Sicario';

  @override
  String get builderRoleStandard => 'Avversario base';

  @override
  String get builderRoleLeader => 'Condottiero';

  @override
  String get builderRoleBruiser => 'Bruto';

  @override
  String get builderRoleSolo => 'Solitario';
}
