[English](ADR-015-revisions-trash-subpages.md) | **Italiano**

# ADR-015: Revisioni, cestino e sottopagine

Stato: accettata. Data: 2026-12-11. Ambito: redesign R7.

Schema v13. Riguarda solo note e voci del mondo (le entità con testo libero).

**Revisioni.** `revisions` conserva titoli e testi precedenti con un proprietario
polimorfico (`ownerType`, `ownerId`) e senza foreign key, come l'ADR-003. Le
modifiche entro 5 minuti dalla revisione più recente vengono fuse in essa, così
una sessione di scrittura produce una revisione per finestra e non una per ogni
salvataggio automatico; un contenuto identico non viene mai registrato due
volte; se ne tengono al massimo 50 per entità. La prima modifica di un'entità
salva anche il testo che aveva prima, così l'originale resta recuperabile. La
schermata Cronologia mostra un diff per righe tra il testo attuale e una
versione scelta. Il ripristino riscrive quella versione senza registrare una
revisione, quindi ripristinare due volte la stessa versione non cambia nulla. Le
revisioni sono storia locale e **non** vengono esportate.

**Cestino.** `deletedAt` su `notes` e `world_entries`. Eliminare lo imposta.
Elenchi, risoluzione dei wikilink, catalogo del workspace, lookup delle entità e
indice FTS ignorano le righe nel cestino (i trigger dell'indice hanno la
condizione `deleted_at IS NULL`, quindi un'eliminazione soft toglie il documento
e un ripristino lo reinserisce). `Trash.purge` è l'unica eliminazione
definitiva: rimuove collegamenti, tag, nodi del canvas e revisioni che puntano
all'elemento. Gli elementi vengono eliminati automaticamente 30 giorni dopo, a
ogni apertura del database. Il cestino viaggia con `.dhcampaign` v7, quindi un
import non riporta in vita elementi eliminati.

**Sottopagine.** `parentId` solo sulle note, al massimo 5 livelli, cicli rifiutati
da `setParent`. Eliminare o rimuovere definitivamente una nota fa salire di un
livello le sue figlie invece di mandarle nel cestino con lei, così nulla sparisce
senza che l'utente se ne accorga. L'editor mostra il percorso e le sottopagine;
"Sposta sotto…" cambia il genitore. All'import, un `parentId` mancante nel file o
parte di un ciclo viene scartato.

Migrazione: le colonne si aggiungono solo dove mancano, perché un upgrade a
catena può arrivare a questo passo dopo che un passo precedente ha già creato la
tabella con la definizione attuale (stessa lezione della v12). I trigger FTS
vengono ricreati dopo che le colonne esistono.

Non fatto: revisioni per altre entità, una vista del cestino tra campagne e il
ripristino del vecchio genitore di una nota (una nota ripristinata torna al primo
livello).
