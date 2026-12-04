[English](ADR-006-bundling-daggerheart-srd.md) | **Italiano**

# ADR-006: Includere l'SRD di Daggerheart come contenuto predefinito

## Stato
Accettata (sostituisce l'impostazione predefinita "mai includere contenuti di Daggerheart" del
brief originale, per esplicita decisione dell'utente — vedi sotto).
La localizzazione di Avversari/Ambienti e la pipeline di import sono state
riprogettate in seguito dall'ADR-008; dove i due differiscono, prevale l'ADR-008.

## Contesto
Le Milestone 0-3 sono state rilasciate deliberatamente *senza* contenuti di Daggerheart: il brief
che ha dato il via al progetto diceva di non includere materiale protetto da copyright per
impostazione predefinita e di progettare invece per l'inserimento manuale / una successiva importazione autorizzata.

Per la Milestone 4 (Libreria di Avversari/Ambienti, Incontri), l'utente ha
fornito due cose: una collezione personale di materiali Daggerheart acquistati/scaricati
(`Documents/GDR/Daggerheart` — PDF completi dei manuali base a pagamento, homebrew
di terze parti con licenza individuale poco chiara, credenziali private
estranee a questo progetto) e un dataset JSON strutturato, mantenuto dalla community, del
**System Reference Document** di Daggerheart in
un repo GitHub pubblico, che copre
avversari, ambienti, classi, sottoclassi, domini, origini,
comunità, abilità, armi, armature, oggetti, consumabili, trasformazioni —
in inglese e (parzialmente) in italiano.

Alla domanda esplicita se (a) supportare solo l'*importazione* locale di questi dati
(tenendoli fuori dal repo/bundle dell'app, coerentemente con la posizione originale
di non includerli) oppure (b) includerli come contenuto predefinito distribuito con l'app,
l'utente ha scelto **(b)**, dopo che il compromesso e la sua tensione con il brief originale
gli erano stati segnalati direttamente.

## Decisione
Includere **solo il dataset JSON dell'SRD** come asset Flutter
in `assets/srd/`, importato nel database locale al primo avvio. Nulla
di `Documents/GDR/Daggerheart` (PDF dei manuali a pagamento, homebrew di terze parti,
credenziali) viene usato — quella cartella era contesto di riferimento, non una fonte per
l'app.

Questa scelta ha un fondamento legale, non è solo una deroga a una preferenza: l'SRD di Daggerheart
è rilasciato da Darrington Press con la **Darrington Press Community
Gaming License (DPCGL)**, che permette esplicitamente di riprodurre le meccaniche di gioco/gli stat block
dell'SRD (non arte, mappe o loghi proprietari) in strumenti di terze parti,
anche a scopo commerciale, purché sia data l'attribuzione e l'app
non usi "Daggerheart" nel titolo/branding principale (verificato — l'app
si chiama "Embervault"). Vedi https://darringtonpress.com/license/.

**Attribuzione obbligatoria** (deve restare visibile nell'app, ad es. Libreria >
Informazioni): "This product includes materials from the Daggerheart System
Reference Document, © Critical Role, LLC, under the terms of the Darrington
Press Community Gaming License. More information at www.daggerheart.com."

## Conseguenze
- `Adversaries` ed `Environments` (Avversari e Ambienti) hanno tabelle Drift di prima classe (richiedono
  uno stato a runtime — tracciamento di PF/Stress negli incontri), popolate dal JSON incluso
  con `source = builtin` (con ID canonici deterministici dall'ADR-008). Le voci create dall'utente usano `source = homebrew`
  e non vengono mai sovrascritte da un nuovo seeding.
- Ogni altra categoria (classi, sottoclassi, domini, origini,
  comunità, abilità, armi, armature, oggetti, consumabili,
  trasformazioni) confluisce in un'unica tabella generica `SrdReferenceEntries`
  (`category`, `locale`, `name`, `dataJson`) invece di una tabella dedicata per
  categoria — oggi sono contenuti di riferimento solo da consultare, non stato
  di gioco attivo; una tabella dedicata per categoria sarebbe molta struttura per
  contenuti che per ora nulla legge programmaticamente oltre alla visualizzazione.
- L'importatore è idempotente (upsert con chiave category+locale+name), quindi
  rieseguirlo (ad es. dopo aver aggiornato il JSON incluso in una release futura)
  non duplica mai righe né sovrascrive i contenuti homebrew.
- Il dataset è fornito in inglese e italiano (`assets/srd/*.json` e
  `*-it.json`, ogni categoria). Dall'ADR-008, Avversari e Ambienti salvano i
  testi localizzati in `AdversaryTranslations`/`EnvironmentTranslations` e le
  altre categorie hanno una riga `SrdReferenceEntries` per locale; la Libreria
  ripiega sull'inglese per ogni voce priva di traduzione per il locale
  corrente.
- L'SRD 2.0 è stato fornito anche come PDF, ma solo come documento (nessuna struttura
  leggibile da macchina, e in questa sessione non erano disponibili strumenti di
  estrazione del testo dai PDF). Il dataset incluso riflette l'SRD 1.x. Da rivalutare se/quando
  sarà disponibile una fonte strutturata dell'SRD 2.0.
