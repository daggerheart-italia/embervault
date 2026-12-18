[English](ENCOUNTER_BOARD_RULES.md) | **Italiano**

# Lavagna incontri: regole dei Battle Points e contratto delle fonti

Data: 2026-12-16. Rilascio previsto: 1.0.5. Profilo delle regole:
`daggerheart-srd-battle-points-v1`. Il documento specifica l'implementazione;
non dichiara già distribuiti il calcolatore o i relativi test.

## Fonti verificate

- [SRD 1.0 ufficiale, 26 giugno 2025](https://www.daggerheart.com/wp-content/uploads/2025/06/DH-SRD-1.0-June-26-2025.pdf),
  pagina stampata/PDF 72, “Building Balanced Encounters”. Il file locale
  `daggerheart-srd.pdf` usa pagine affiancate: la pagina PDF 37 contiene le
  pagine stampate 72–73. Il testo è stato confrontato con il PDF ufficiale
  a pagina singola.
- [SRD 2.0 ufficiale, 25 agosto 2026](https://www.daggerheart.com/wp-content/uploads/2026/08/DH_SRD_2_2026_08_25.pdf),
  fornito anche localmente come `daggerheart-srd-2-0.pdf`: la pagina stampata/PDF
  93 descrive ruoli e indicazioni sul rango; i Battle Points seguono subito
  a pagina 94. Formula, modificatori e costi di pagina 94 coincidono con
  pagina 72 dell'SRD 1.0. È la sezione a partire da pagina 93 indicata dall'utente.
- La [pagina SRD ufficiale](https://www.daggerheart.com/srd/) collega il PDF
  2.0 attuale. Entrambe le edizioni indicano i contenuti SRD come Public Game
  Content secondo la [Darrington Press Community Gaming License](https://darringtonpress.com/license/).
  Restano le attribuzioni nelle [note di terze parti](../THIRD_PARTY_NOTICES.it.md).

Le pagine pertinenti sono state estratte come testo e ispezionate visivamente.
PDF e immagini di analisi restano fuori dagli asset distribuiti, nella directory
ignorata `build/` o nella cartella sorgente dell'utente. Il dataset avversari
incluso resta 1.x; confrontare queste regole con la 2.0 non aggiorna tutti i
contenuti inclusi nell'app.

## Calcolo

Per `N` PG partecipanti al combattimento, i Battle Points base sono `3 × N + 2`.
`N` deve essere un intero positivo. Il numero di PG è esplicito; il conteggio
dei personaggi della campagna è soltanto un suggerimento iniziale.

| Modificatore | BP | Applicazione |
|---|---:|---|
| Scontro più facile o breve | -1 | Scelta di difficoltà del GM |
| Due o più avversari Solitari | -2 | Derivato dalle quantità selezionate |
| +1d4 o +2 fisso ai danni di tutti gli avversari | -2 | Scelta del GM sui danni, applicata una volta per una delle due opzioni |
| Scelta di un avversario di rango inferiore | +1 | Derivato quando almeno un avversario scelto ha rango inferiore a quello dell'incontro |
| Nessun ruolo `bruiser`, `horde`, `leader` o `solo` | +1 | Derivato dai ruoli selezionati |
| Scontro più difficile o lungo | +2 | Scelta di difficoltà del GM |

Ogni modificatore si applica una volta per incontro. Facile/normale/difficile
è una scelta singola: facile e difficile non possono essere attivi insieme.
Più di due Solitari applicano comunque un solo -2; diversi nemici di rango
inferiore applicano un solo +1. Queste politiche di input, senza ripetizioni
o contraddizioni, rendono deterministici i modificatori elencati nell'SRD;
il testo non definisce una cumulabilità ripetuta.

I modificatori derivati dalla composizione si aggiornano quando cambiano ruoli,
quantità o ranghi, con spiegazione visibile. Una bozza vuota può mostrare il
+1 per assenza dei ruoli pesanti, come nel flusso pubblico di Fresh Cut Grass
osservato dall'analisi UI, ma non può creare un incontro vuoto. Le correzioni
manuali devono restare separate e conservare importo con segno e motivazione.

L'opzione dei danni registra l'intento del GM e viene mostrata nell'incontro.
Non deve riscrivere modelli della libreria o modificare implicitamente le
espressioni testuali dei danni. In questo rilascio i tiri restano un'operazione
del GM.

## Costi degli avversari

| Ruolo canonico | Costo in BP |
|---|---:|
| `minion` | 1 per gruppo grande quanto il numero dei PG |
| `social`, `support` | 1 per istanza |
| `horde`, `ranged`, `skulk`, `standard` | 2 per istanza |
| `leader` | 3 per istanza |
| `bruiser` | 4 per istanza |
| `solo` | 5 per istanza |

Per un gruppo di servitori selezionato con quantità `Q`, Embervault addebita
`ceil(Q / N)` BP; quantità zero costa zero e viene esclusa alla creazione.
Ogni gruppo esplicito viene conteggiato separatamente, conservando gli ID dei
membri. L'SRD dice che un gruppo grande quanto il gruppo di PG costa un punto,
ma non specifica il costo di un gruppo incompleto. Arrotondare per eccesso
un gruppo incompleto è una politica prudenziale esplicita del prodotto,
non un'ulteriore regola citata dall'SRD.

I codici dei ruoli sono identificatori inglesi stabili; le etichette tradotte
sono testo da visualizzare. Ruoli homebrew sconosciuti richiedono associazione
esplicita o costo unitario manuale. Un costo sconosciuto non diventa zero
implicitamente. Le quantità devono essere intere e non negative; il compositore
crea soltanto le righe selezionate con quantità positiva.

`budgetModificato = base + modificatori + correzioneManualeEsplicita`;
`spesi = somma(costi delle righe selezionate)`; `residui = budgetModificato - spesi`.
I residui negativi vengono conservati e mostrati come avviso di superamento
del budget. Creare oltre budget richiede conferma esplicita, senza costi inventati.

## Rango e semantica durante il gioco

Pagina 93 dell'SRD 2.0 indica di adattare le statistiche degli avversari di
rango diverso. La sezione Battle Points aggiunge +1 per un rango inferiore,
ma non fornisce una formula universale per scalare una scheda. Mostrare un
avviso di rango diverso e mantenere esplicite le modifiche: il budget non
implica potenziamenti automatici. Il modificatore di rango inferiore confronta
il rango dell'incontro scelto, non etichette tradotte o livelli medi presunti.

Ogni scheda di combattimento punta a un'istanza dell'incontro. `currentHp`
esistente conserva PF rimanenti; `currentStress` conserva Stress segnato.
Una nuova istanza o una duplicata parte dai PF massimi del modello e da zero
Stress segnato, mantenendo la convenzione del repository. Danni, condizioni
e stato sconfitto non cambiano il costo della composizione e non si azzerano
riaprendo budget o layout.

L'appartenenza ai gruppi di servitori è esplicita e ogni membro conserva il
proprio stato. La capacità Minion dell'SRD descrive la sconfitta quando si
subiscono danni e possibili sconfitte aggiuntive; il rilascio fornisce controlli
manuali, senza inventare un sistema automatico di assegnazione dei danni ai
servitori. Le Orde restano un'unica istanza e sono distinte dai gruppi di
servitori tracciati indipendentemente.

## Esempi obbligatori per i test

| Input | Risultato atteso |
|---|---|
| 1 / 4 / 6 PG, prima dei modificatori | Base 5 / 14 / 20 BP |
| 4 PG, bozza vuota | Base 14, assenza di ruoli pesanti +1, budget 15; creazione rifiutata |
| 4 PG, un Bruiser dello stesso rango | Budget 14, spesi 4, residui 10 |
| 4 PG, due Solo dello stesso rango | Budget 12, spesi 10, residui 2 |
| 4 PG, tre Solo dello stesso rango | Budget 12, spesi 15, residui -3; conferma esplicita oltre budget |
| 4 PG, un Bruiser di rango inferiore | Budget 15, spesi 4, residui 11 |
| 4 PG, due Bruiser di rango inferiore | Budget 15, spesi 8, residui 7; bonus applicato una volta |
| 4 PG, uno Standard e un Support dello stesso rango, più 4 Minion in un gruppo | Budget 15, spesi 4, residui 11 |
| 4 PG, un gruppo di servitori con quantità 0 / 1 / 4 / 5 / 8 / 9 | Costi 0 / 1 / 1 / 2 / 2 / 3 |
| 6 PG, Bruiser dello stesso rango e 6 Minion in un gruppo | Budget 20, spesi 5, residui 15 |
| 4 PG, Bruiser dello stesso rango, difficile e aumento danni | Budget 14 + 2 - 2 = 14; opzione registrata, modello invariato |
| 0 PG; quantità negativa/frazionaria; ruolo sconosciuto senza associazione/costo | Errore di validazione; nessun incontro inserito |

I test del calcolatore devono coprire rimozione dei modificatori, validazione
degli interi, localizzazione, ruoli sconosciuti e correzioni. I test transazionali
devono verificare creazione sicura in caso di ripetizione, rollback degli errori
parziali e conservazione dello stato delle istanze esistenti.

## Confine del riferimento funzionale

Il [gestore incontri pubblico di Fresh Cut Grass](https://freshcutgrass.app/encounter-manager)
è un riferimento funzionale, non la fonte delle regole. È stato letto l'HTML
pubblico; le osservazioni interattive sono registrate dall'analisi UI separata.
Embervault implementa i propri widget e usa il proprio SRD locale autorizzato;
non servono codice dell'app di riferimento, API private, account o scritture remote.
