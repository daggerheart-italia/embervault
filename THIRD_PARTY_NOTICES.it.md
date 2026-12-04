[English](THIRD_PARTY_NOTICES.md) | **Italiano**

# Note di terze parti

Il codice sorgente di Embervault è sotto licenza MIT (vedi `LICENSE`). Questo
file riguarda tutto il resto di ciò che l'app include o da cui dipende.

## Daggerheart System Reference Document

`assets/srd/` include contenuti di gioco (Avversari, Ambienti, Classi,
Sottoclassi, Domini, Origini, Comunità, Abilità, Armi, Armature, Oggetti,
Consumabili, Trasformazioni, Potenziamenti Motherboard) del **Daggerheart
System Reference Document**, in inglese e italiano.

Questi contenuti sono usati secondo la **Darrington Press Community Gaming
License (DPCGL)**, non secondo la licenza MIT di cui sopra. Termini completi:
<https://darringtonpress.com/license/>.

Attribuzione obbligatoria (mostrata anche nell'app in Libreria >
Informazioni; il testo resta in inglese perché è la formulazione richiesta
dalla licenza):

> This product includes materials from the Daggerheart System Reference
> Document, © Critical Role, LLC, under the terms of the Darrington Press
> Community Gaming License. More information at www.daggerheart.com.

Vedi `docs/decisions/ADR-006-bundling-daggerheart-srd.it.md` per le
motivazioni complete dell'inclusione di questi contenuti.

## Marchio Embervault

Il nome Embervault, il logo e le grafiche in `assets/branding/` non sono
coperti dalla licenza MIT e non sono concessi in licenza per il riutilizzo.

## Dipendenze open source

Embervault è costruito con Flutter e Dart e dipende da diversi pacchetti
open source, ciascuno con la propria licenza (MIT, BSD, Apache 2.0, ecc.).
Vedi `pubspec.yaml` per l'elenco completo e [pub.dev](https://pub.dev) per la
licenza di ciascun pacchetto, oppure esegui:

```
flutter pub deps
```

per elencare l'intero albero delle dipendenze.
