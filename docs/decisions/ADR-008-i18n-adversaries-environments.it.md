[English](ADR-008-i18n-adversaries-environments.md) | **Italiano**

# ADR-008: Architettura di Internazionalizzazione per Dati SRD, Avversari, Ambienti e Homebrew

## Stato
Implementato (schema v6 + v7, import a due passaggi, GC, portabilità v2).

---

## Contesto
Con l'introduzione dei dati del System Reference Document (SRD) di Daggerheart (ADR-006) e del supporto i18n per la UI (ADR-005), l'applicazione gestisce attualmente i dati in due modalità disgiunte:

1. **Voci di consultazione generiche (`SrdReferenceEntries`)**:
   Utilizzano una tabella con colonna `locale` (`category`, `locale`, `name`, `dataJson`). L'importatore carica separatamente `classes.json` (locale `en`) e `classes-it.json` (locale `it`), creando righe duplicate con ID differenti per ciascuna lingua.
2. **Avversari ed Ambienti (`Adversaries`, `Environments`)**:
   Hanno tabelle dedicate per gestire lo stato di gioco e le istanze negli incontri (`Encounters`, `EncounterAdversaries`). Tuttavia, queste tabelle **non possiedono una colonna `locale`** e l'importatore carica esclusivamente i file in lingua inglese (`adversaries.json` ed `environments.json`), ignorando completamente i file tradotti già presenti nel repository (`adversaries-it.json` ed `environments-it.json`).
3. **Integrità degli Incontri e Portabilità**:
   Ogni istanza in un incontro (`EncounterAdversary`) possiede una foreign key obbligatoria verso `Adversaries.id` (`onDelete: KeyAction.cascade`). Allo stesso modo, `Encounter.environmentId` punta a `Environments.id`. Inoltre, gli ID dei record builtin vengono generati casualmente come UUID al primo import; di conseguenza, l'esportazione delle campagne (`CampaignPortabilityService`) deve ricorrere al salvataggio del nome dell'avversario in chiaro (`builtinAdversaryName`) per tentare di riassociarlo per stringa all'importazione.

### Obiettivi del Ripensamento
- **Trasparenza del cambio lingua per l'utente**: Il cambio di lingua nelle impostazioni non deve modificare né corrompere gli incontri preparati o attivi (HP correnti, Stress segnato, condizioni, ordinamento e nomi personalizzati rimangono intatti, mentre le schede informative si mostrano istantaneamente nella lingua attiva).
- **Supporto Homebrew localizzabile**: I contenuti creati dall'utente devono poter funzionare senza attrito (creazione rapida in una singola lingua) e opzionalmente supportare traduzioni multiple.
- **Indipendenza dal formato raw dei JSON**: L'elaborazione di importazione (ETL) deve digerire i JSON attuali senza costringere a modifiche manuali invasive degli asset.
- **Future-proofing & Sezionamento per Fonte**: Predisposizione per distinguere la provenienza dei contenuti (`core`, `hope_and_fear`, `homebrew`, `third_party`).

---

## Analisi dell'Impatto sulla User Experience (UX)

### 1. Cambio Lingua Fluido e "Zero-Surprise"
Nel flusso reale di gioco di un Game Master (GM):
- Un GM prepara un incontro la sera prima con l'app in inglese o in italiano.
- Se il giorno della sessione cambia la lingua dell'interfaccia (o se un GM bilingue alterna le lingue):
  - **Cosa NON deve accadere**: Gli incontri si svuotano, gli avversari si scollegano, o le statistiche segnate (PF rimasti, caselle armatura, tag di status) vengono resettate.
  - **Cosa DEVE accadere**: L'incontro rimane identico al 100%. Il titolo dell'avversario ("Sciogliterra" vs "Acid Burrower"), la descrizione, le mosse e le reazioni si adattano automaticamente alla lingua scelta. Se il GM aveva assegnato un nome personalizzato (es. "Capobranco dei Lupi"), quel nome prevale come alias mantenendo le statistiche tradotte del template sottostante.

### 2. Ricerca Bilingue e Alias Inglese
Nelle community italiane dei giochi di ruolo è estremamente frequente che i GM conoscano i termini o i nomi dei mostri sia in inglese che nella traduzione italiana della community.
- Quando l'app è in italiano, cercare nel selettore avversari "Acid Burrower" o "Sciogliterra" deve restituire lo stesso risultato.
- La scheda dell'avversario può visualizzare discretamente il nome originale inglese accanto al nome tradotto (es. *Sciogliterra — ing. Acid Burrower*), facilitando la consultazione per chi ha manuali fisici o appunti misti.

### 3. Creazione e Gestione Homebrew senza Attriti
- Un GM che improvvisa un mostro durante la sessione non vuole essere forzato a compilare dizionari o configurazioni multilingua.
- **UX di creazione**: Il GM inserisce i dati nella sua lingua abituale (`defaultLocale`). Il sistema salva l'entità associandole tale lingua.
- **UX di visualizzazione in altra lingua**: Se l'app viene impostata su una lingua per cui l'homebrew non ha una traduzione (fallback), l'elemento viene mostrato con i dati della lingua originale anziché scomparire o generare errori.
- **UX avanzata per creatori di moduli**: Nell'editor homebrew viene fornito un selettore facoltativo di lingua/traduzione, permettendo ai creatori che condividono campagne di offrire sia il testo italiano che quello inglese.

### 4. Condivisione Campagne tra Utenti con Lingue Diverse
- Un GM italiano esporta un file `.dhcampaign` di una campagna.
- Un GM straniero (o un giocatore con lingua inglese) importa la campagna.
- Poiché l'incontro fa riferimento all'identità canonica dell'avversario e non alla stringa del nome localizzato, l'incontro caricherà perfettamente lo stesso avversario mostrandolo nella lingua del client di chi lo importa.

---

## Decisione Architetturale

Si adotta il pattern relazionale **Canonical Entity + Dedicated Translations (Parent-Child Normalization)** con **ID Canonici Deterministici**.

```mermaid
erDiagram
    ADVERSARIES ||--o{ ADVERSARY_TRANSLATIONS : "possiede traduzioni"
    ADVERSARIES ||--o{ ENCOUNTER_ADVERSARIES : "istanziato in"
    ENCOUNTERS ||--o{ ENCOUNTER_ADVERSARIES : "contiene"
    ENVIRONMENTS ||--o{ ENVIRONMENT_TRANSLATIONS : "possiede traduzioni"
    ENVIRONMENTS ||--o{ ENCOUNTERS : "ambiente attivo"

    ADVERSARIES {
        string id PK "srd:adv:acid-burrower o UUID"
        string campaignId FK "null se globale/srd"
        enum source "builtin | homebrew"
        string sourceBook "core | hope_and_fear | homebrew"
        int tier
        int difficulty
        string thresholds
        int hpMax
        int stressMax
        string attackModifier
        string damage
        string defaultLocale "es. en"
        bool isFavorite
    }

    ADVERSARY_TRANSLATIONS {
        string adversaryId PK,FK
        string locale PK "en | it"
        string name "Acid Burrower / Sciogliterra"
        string originalName "Acid Burrower"
        string role "Solo / Solitario"
        string description
        string motivesAndTactics
        string attackName "Claws / Artigli"
        string attackRange "Very Close / Prossima"
        string experience
        text featsJson "Mosse e reazioni tradotte"
    }

    ENVIRONMENTS {
        string id PK "srd:env:abandoned-grove o UUID"
        string campaignId FK
        enum source "builtin | homebrew"
        string sourceBook "core | hope_and_fear | homebrew"
        int tier
        string difficulty
        string defaultLocale
        bool isFavorite
    }

    ENVIRONMENT_TRANSLATIONS {
        string environmentId PK,FK
        string locale PK "en | it"
        string name "Abandoned Grove / Bosco Abbandonato"
        string originalName "Abandoned Grove"
        string type "Exploration / Esplorazione"
        string description
        string impulses
        string potentialAdversaries
        text featsJson
    }
```

### 1. Separazione tra Meccanica e Presentazione Testuale
- **Entità Genitore (`Adversaries`, `Environments`)**:
  Contiene tutti i dati matematici, di gioco e di relazione che **non cambiano con la lingua**:
  - Punti Ferita massimi (`hpMax`), Stress massimo (`stressMax`), Soglie ferita (`thresholds`), Difficoltà (`difficulty`), Tier (`tier`), Modificatore d'attacco (`attackModifier`), Danno base (`damage`).
  - Flag di sistema: `source` (`builtin` o `homebrew`), `campaignId` (null per SRD, valorizzato per homebrew di campagna), `sourceBook` (es. `core`, `hope_and_fear`, `homebrew`).
  - `defaultLocale`: indica la lingua nativa dell'entità (fondamentale per il fallback degli homebrew).
- **Entità Figlio (`AdversaryTranslations`, `EnvironmentTranslations`)**:
  Contiene i campi testuali specifici per ogni lingua:
  - Chiave primaria composita: `(adversaryId, locale)` e `(environmentId, locale)`.
  - Campi: `name`, `originalName`, `role`/`type`, `description`, `motivesAndTactics`, `attackName`, `attackRange`, `experience`, `featsJson`.

### 2. ID Canonici Deterministici per l'SRD
Per risolvere definitivamente la volatilità degli UUID casuali generati al primo avvio:
- I contenuti builtin dell'SRD ricevono un ID fisso calcolato dallo slug del nome originale inglese:
  - Esempio Avversario: `srd:adversary:acid-burrower`
  - Esempio Ambiente: `srd:environment:abandoned-grove`
- Gli Homebrew creati dagli utenti continuano a generare un UUID standard v4 (`uuid.v4()`).
- **Conseguenza**: Qualsiasi installazione di Embervault su qualsiasi dispositivo (desktop, mobile, sync futuro) riconosce l'ID `srd:adversary:acid-burrower`. L'esportazione/importazione di campagne non richiede più lookup per nome stringa.

### 3. Pipeline di Ingestion ETL (Idempotenza, Versioning e Mappatura)
I JSON attuali in `assets/srd/` rimangono intatti e vengono processati in due passaggi ordinati:
1. **Passo 1 (Inglese - Sorgente di Verità e Struttura Meccanica)**:
   - Legge `adversaries.json` ed `environments.json`.
   - Genera l'ID canonico deterministico dallo slug del campo `name` (es. `srd:adversary:acid-burrower`).
   - Esegue l'upsert (`insertOnConflictUpdate`) nella tabella genitore (`Adversaries` / `Environments`) impostando `sourceBook = 'core'`, `defaultLocale = 'en'`, e aggiornando le statistiche numeriche.
   - Esegue l'upsert nella tabella traduzioni (`AdversaryTranslations`) con `locale = 'en'`, `originalName = name`.
2. **Passo 2 (Italiano - Traduzioni)**:
   - Legge `adversaries-it.json` ed `environments-it.json`.
   - Per ogni record, recupera l'ID canonico ricavato dal campo `"original"` (che in `adversaries-it.json` riporta il nome inglese originale).
   - Esegue l'upsert nella tabella traduzioni con `locale = 'it'`, associando `adversaryId` corrispondente, `name = "Sciogliterra"`, `originalName = "Acid Burrower"`.
3. **Idempotenza Garantita**:
   L'intero processo di importazione è idempotente: lanciarlo una o cento volte produce il medesimo stato finale. Gli aggiornamenti agiscono unicamente sui record `source = builtin`, garantendo che i contenuti `source = homebrew` non vengano mai sovrascritti o alterati.

### 4. Garbage Collection (GC) e Impatto sugli Incontri Salvati
Quando il dataset SRD viene aggiornato nel bundle dell'app, possono verificarsi due casistiche critiche:
- Uno slug viene **modificato/rinominato** (ad es. per correzione di un refuso nel JSON o errata ufficiale Darrington Press, es. `srd:adversary:dire-wolf-typo` -> `srd:adversary:dire-wolf`).
- Un'entità viene **rimossa** dal dataset SRD.

Se il database eseguisse una rimozione a cascata cieca (`DELETE FROM adversaries WHERE id NOT IN (...)`), il vincolo `onDelete: KeyAction.cascade` sulla tabella `encounter_adversaries` **cancellerebbe all'istante l'avversario da tutti gli incontri preparati o attivi del GM**, causando una grave perdita di dati e disorientamento in sessione.

Per evitare qualsiasi rottura della UX, la Garbage Collection adotta una strategia differenziata in 3 livelli:

```mermaid
flowchart TD
    Start["Rilevamento record obsoleti<br/>(Nel DB locale ma non nei nuovi JSON)"] --> CheckAlias{"È presente in una<br/>Mappa di Alias/Rinonima?"}
    CheckAlias -- Sì --> MigrateRefs["Migra foreign keys verso il nuovo slug<br/>(EncounterAdversaries, EntityLinks, CanvasNodes)"]
    MigrateRefs --> SafeDeleteOld["Elimina il vecchio record orfano"]
    CheckAlias -- No --> CheckUsage{"L'entità è referenziata<br/>in Incontri, Note o Canvas?"}
    CheckUsage -- No --> HardDelete["Hard Delete Immediato<br/>(Pulizia sicura del DB)"]
    CheckUsage -- Sì --> Freeze["Congelamento / Soft Retirement:<br/>- isArchived = true<br/>- Nascosto dalla Library per nuovi incontri<br/>- Preservato negli incontri esistenti"]
```

1. **Livello 1: Rinomina di Slug gestita tramite Mappa di Alias (`_slugAliases`)**:
   - Per gestire correzioni di refusi o cambi di denominazione ufficiali, il servizio di importazione include un dizionario statico di reindirizzamento:
     ```dart
     static const Map<String, String> _slugAliases = {
       'srd:adversary:acid-burrower-errata': 'srd:adversary:acid-burrower',
     };
     ```
   - Prima della cancellazione, le istanze negli incontri (`EncounterAdversary.adversaryId`), i nodi del canvas (`CanvasNode.entityId`) e i link polimorfici (`EntityLink`) che puntano al vecchio slug vengono aggiornati verso il nuovo slug.
   - Il vecchio record viene quindi rimosso in piena sicurezza: l'incontro del GM rimane integro e aggiornato al nuovo mostro.

2. **Livello 2: Pulizia Sicura (Hard Delete per entità non referenziate)**:
   - Se un'entità obsoleta non è presente nella mappa degli alias, il GC verifica se il suo ID compare in `encounter_adversaries`, `encounters.environment_id`, `canvas_nodes` o `entity_links`.
   - Se l'entità **non è mai stata utilizzata** in nessuna campagna o incontro, viene eliminata definitivamente dal DB (con cascata sulle relative traduzioni). Questo evita l'accumulo di record "zombie".

3. **Livello 3: Protezione degli Incontri Esistenti ("Soft Retirement")**:
   - Se un'entità rimossa dall'SRD **è attualmente impiegata** in un incontro o in una nota:
     - **Non viene eliminata fisicamente**, impedendo la distruzione a cascata dello stato di gioco.
     - Viene marcata `is_archived = true` (colonna aggiunta in schema v7), senza cambiare `source` né `campaignId`.
     - **Impatto UX**:
       - L'entità cessa di apparire nella Library pubblica SRD e nei selettori per *nuovi* incontri (le query di libreria filtrano `is_archived = 0`).
       - Negli incontri esistenti, la scheda continua a funzionare perfettamente (PF, stress, attacchi e descrizioni rimangono consultabili) perché `watchById` non filtra gli archiviati.
       - Nota: il chip "SRD deprecato / Archiviato" in UI non è ancora implementato; l'entità resta semplicemente nascosta dalla libreria e operativa negli incontri.

### 5. Query e Risoluzione a Livello Repository
A livello di codice Dart/Drift, i repository (`AdversaryRepositoryDrift`, `EnvironmentRepositoryDrift`) offrono un modello unificato di dominio `Adversary` arricchito con la lingua attiva:
```sql
SELECT a.*, 
       COALESCE(t_active.name, t_def.name) AS resolved_name,
       t_active.original_name,
       COALESCE(t_active.role, t_def.role) AS resolved_role,
       COALESCE(t_active.description, t_def.description) AS resolved_description,
       COALESCE(t_active.motives_and_tactics, t_def.motives_and_tactics) AS resolved_motives,
       COALESCE(t_active.attack_name, t_def.attack_name) AS resolved_attack_name,
       COALESCE(t_active.attack_range, t_def.attack_range) AS resolved_attack_range,
       COALESCE(t_active.feats_json, t_def.feats_json) AS resolved_feats_json
FROM adversaries a
LEFT JOIN adversary_translations t_active 
       ON t_active.adversary_id = a.id AND t_active.locale = :currentLocale
LEFT JOIN adversary_translations t_def 
       ON t_def.adversary_id = a.id AND t_def.locale = a.default_locale
```
- Se la traduzione per la lingua corrente (`:currentLocale`) esiste, viene usata direttamente.
- Se manca (es. un homebrew scritto solo in italiano visualizzato mentre l'app è in inglese, o una nuova lingua aggiunta), il `COALESCE` garantisce il fallback trasparente su `default_locale`.
- L'oggetto di dominio esposto alla UI rimane pulito (`Adversary`), evitando di complicare i widget di presentazione con logiche di fallback o dizionari.

---

## Alternative Considerate

### Alternativa 1: Duplicazione di righe per ogni lingua (Stato attuale di `SrdReferenceEntries`)
- **Descrizione**: Aggiungere semplicemente `locale` su `Adversaries`, salvando una riga completa per "Acid Burrower" e una riga separata per "Sciogliterra".
- **Motivo del rifiuto**:
  - Rompe il vincolo di integrità con `EncounterAdversaries`. Un incontro creato in inglese punta a `id_en`. Se l'utente passa in italiano, l'incontro o mostra la scheda inglese o, peggio, perde il collegamento.
  - Duplica dati numerici (PF, Stress, difficoltà) che non dovrebbero mai essere dissociati.
  - Comporta problemi con l'eventuale modifica o bilanciamento delle statistiche.

### Alternativa 2: Mappe JSON / Document Embedded (`i18n_json`)
- **Descrizione**: Mantenere un'unica tabella con colonne JSON tipo `name_i18n: {"en": "Acid Burrower", "it": "Sciogliterra"}`.
- **Motivo del rifiuto**:
  - Ricerche testuali (`LIKE '%sciogliterra%'`) e ordinamenti alfabetici (`ORDER BY name ASC`) diventano complessi e poco efficienti in SQLite standard senza estensioni json_extract complesse o indici virtuali FTS.
  - Perdita di type-safety sulle colonne relazionali di Drift.

### Alternativa 3: Tabella polimorfica generica `EntityTranslations`
- **Descrizione**: Un'unica tabella globale `(entityType, entityId, locale, field, value)`.
- **Motivo del rifiuto**:
  - Eccessiva frammentazione relazionale (Entity-Attribute-Value pattern) che rallenta drasticamente query di lista e necessita di decine di join per ricostruire un singolo blocco statistiche di un avversario.

---

## Piano di Migrazione e Dettagli di Implementazione

1. **Migrazione Schema SQLite (Drift)**:
   - Bump di `schemaVersion` in `AppDatabase` (da 5 a 6, poi a 7 per la GC).
   - Creazione tabelle `adversary_translations` e `environment_translations`.
   - Aggiunta colonna `source_book` (`default 'core'`) e `default_locale` (`default 'en'`) su `adversaries` ed `environments` (v6).
   - Aggiunta colonna `is_archived` (`default 0`) su `adversaries` ed `environments` per il soft-retirement (v7).
   - Script di migrazione dati: per ogni avversario/ambiente esistente nel DB locale, migra i testi correnti nella rispettiva riga di traduzione (con `locale = 'en'`).
2. **Aggiornamento Ingestion (`SrdImportService`)**:
   - Riscrivere `_importAdversaries()` ed `_importEnvironments()` per eseguire la pipeline a due passaggi (caricamento `en` con ID canonico deterministico, seguito dal merge di `it` tramite matching del campo `"original"`).
   - Bump di `bundledDataVersion = 2` per forzare la rigenerazione pulita dei dati all'avvio.
3. **Estensione della Ricerca Globale e Picker**:
   - Adattare la ricerca in `global_search` e nei dialog degli incontri per effettuare la ricerca matchando sia `name` che `original_name`.
4. **Retrocompatibilità Campagne (`CampaignPortabilityService`)**:
   - Gli export usano il campo `manifest.formatVersion` (attuale: 2) per versionare il file dati; i file più vecchi sono accettati, quelli più recenti rifiutati con `UnsupportedCampaignFormatException`.
   - I builtin references vengono esportati anche come nome in chiaro (`builtinAdversaryName`/`builtinEnvironmentName`) e risolti per nome all'import, così i file v1 (UUID casuali) restano importabili su install con ID canonici.
   - Quando più righe condividono lo stesso nome (duplicato UUID legacy + canonico `srd:...`), il resolver preferisce l'ID canonico invece di fallire sulla corrispondenza ambigua.
5. **Garbage Collection (`SrdImportService._garbageCollectBuiltinAdversariesAndEnvironments`)**:
   - Eseguita dentro la transazione di import, dopo la scrittura del dataset, con strategia a 3 livelli (vedi §4): alias slug con migrazione dei riferimenti + hard delete; hard delete degli orfani non referenziati; soft retirement (`is_archived = 1`) degli orfani ancora referenziati.
   - Le righe di nuovo presenti nel dataset vengono "un-retired" (`is_archived = 0`).
   - Le query di libreria, i picker e la ricerca globale filtrano `is_archived = 0`; `watchById` resta non filtrato così gli incontri salvati continuano a risolvere un avversario ritirato. Il pulsante "SRD cleanup" nelle impostazioni mantiene la migrazione dei duplicati UUID legacy.

---

## Conseguenze

### Positive
- **Esperienza Utente impeccabile**: Gli incontri salvati o attivi rimangono sempre validi e si mostrano automaticamente nella lingua scelta senza interventi manuali.
- **Zero rotture nei JSON originali**: Non è necessario alterare i file di asset della community; l'accoppiamento avviene sfruttando il campo `"original"` già presente.
- **Portabilità robusta**: Esportare e importare campagne tra utenti con lingue diverse funziona nativamente e senza ambiguità.
- **Pronto per espansioni future**: Il campo `sourceBook` permette di aggiungere agevolmente manuali futuri (*Hope and Fear*, espansioni terze parti) e filtrarli nella Library.

### Da Considerare
- Migrazioni Drift v6 (traduzioni + `source_book`/`default_locale`) e v7 (`is_archived`), con snapshot in `drift_schemas/`.
- I test unitari e di integrazione esistenti per `AdversaryRepositoryDrift`, `EnvironmentRepositoryDrift` ed `EncounterRepositoryDrift` verificano il funzionamento con il parametro di lingua attiva.
- La GC non renderizza ancora un badge "Legacy" in UI: la riga ritirata resta nascosta dalla libreria e continua a funzionare negli incontri salvati.

---

## Estensioni Future: Classi, Domini e Scheda del Personaggio (Milestone Successive)

Sebbene questo ADR si concentri prioritariamente su **Avversari ed Ambienti** (in quanto entità già collegate allo stato operativo degli incontri in Milestone 4), l'architettura a **Identità Canonica Deterministica + Tabella Traduzioni** è progettata per essere estesa uniformemente anche a:

1. **Classi e Sottoclassi (`srd:class:*`, `srd:subclass:*`)**:
   - Attualmente la tabella `characters` memorizza `className` come stringa libera.
   - Nelle milestone dedicate alla creazione e gestione del Personaggio (scheda PG, avanzamento di livello), il personaggio punterà a un `classId` canonico (es. `srd:class:bard`).
   - Con questo modello, cambiare lingua dell'app adatterà istantaneamente il nome della classe del PG ("Bardo" / "Bard"), le caratteristiche consigliate e i tratti sul foglio del personaggio senza riscritture.
2. **Domini e Carte Abilità (`srd:domain:*`, `srd:ability:*`)**:
   - I due domini di una classe (es. *Grace* / *Grazia* e *Codex* / *Codice*) e il mazzo di abilità/incantesimi preparati dal giocatore conterranno riferimenti a ID canonici deterministici.
   - Gli slot abilità e l'equipaggiamento assegnati ai personaggi (armi, armature) saranno completamente indipendenti dalla lingua del client: un giocatore che gioca con l'app in italiano e il master con l'app in inglese faranno riferimento alla stessa identica entità logica sottostante.
3. **Evoluzione di `SrdReferenceEntries`**:
   - Nella milestone successiva, `SrdReferenceEntries` potrà essere convertito dalla forma attuale (`category`, `locale`, `name`, `dataJson` duplicato per lingua) alla struttura unificata:
     - `srd_reference_entities`: `(id, category, sourceBook, tier)`
     - `srd_reference_translations`: `(entryId, locale, name, originalName, dataJson)`
   - Questo renderà l'intero ecosistema di dati SRD e Homebrew perfettamente coerente, solido e pronto per qualsiasi funzionalità di sincronizzazione e condivisione.

