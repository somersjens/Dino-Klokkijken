# Hongaars voor Hongarije

**Magyar** is de naam in de taalkiezer. **Dinóóra** verschijnt onder het iOS-appicoon. De appbundel en App Store Connect gebruiken `hu`. De klok, datum en voorleesstem gebruiken `hu-HU`. Apple ondersteunt Hongaarse spraak. De app selecteert een passende stem uit de geïnstalleerde stemmen en biedt de geschreven vraag ook zonder die stem aan. [App Store-taalcodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Apple over Hongaarse spraak](https://www.apple.com/hu/ios/feature-availability/)

## Klokles

Een heel uur heet bijvoorbeeld *hét óra*. Bij *negyed*, *fél* en *háromnegyed* noemt de spreker het volgende hele uur. De app oefent bij losse minuten de kortste afstand tot een uur- of kwartiermarkering. De leerling kiest een minuutkaartje met *perc múlva lesz* voor een markering die nog komt, of met *perccel múlt* voor een markering die voorbij is. Uitgang en werkwoord blijven samen op het kaartje. Het kwartier en het genoemde uur staan elk op hun eigen kaartje. De klokuitleg markeert hetzelfde uur en tekent de minutenboog naar de gekozen markering. [Dékány en Csirmaz over Hongaarse tijdsaanduidingen](https://real.mtak.hu/70871/1/DekanyCsirmaz.pdf#page=18) · [Károli-universiteit, leskaartjes voor de klok](https://btk.kre.hu/nyelveszet/images/kovacs_tunde_web_2019.pdf#page=109)

Andere dagelijkse formuleringen zijn bijvoorbeeld *hét óra húsz perc* voor 07:20, of *öt perc múlva fél nyolc* voor 07:25. De kaartjes oefenen één vaste formulering per tijdstip. De digitale les oefent expliciet het volledige uurgetal en de minuten.

| Tijd | Gevraagde wijzerlezing | Referentie minuutboog | Genoemd uur |
| --- | --- | --- | --- |
| 07:00 | hét óra | 07:00 | 7 |
| 07:01 | egy perccel múlt hét óra | 07:00 | 7 |
| 07:05 | öt perccel múlt hét óra | 07:00 | 7 |
| 07:14 | egy perc múlva lesz negyed nyolc | 07:15 | 8 |
| 07:15 | negyed nyolc | 07:15 | 8 |
| 07:16 | egy perccel múlt negyed nyolc | 07:15 | 8 |
| 07:20 | öt perccel múlt negyed nyolc | 07:15 | 8 |
| 07:25 | öt perc múlva lesz fél nyolc | 07:30 | 8 |
| 07:29 | egy perc múlva lesz fél nyolc | 07:30 | 8 |
| 07:30 | fél nyolc | 07:30 | 8 |
| 07:31 | egy perccel múlt fél nyolc | 07:30 | 8 |
| 07:35 | öt perccel múlt fél nyolc | 07:30 | 8 |
| 07:40 | öt perc múlva lesz háromnegyed nyolc | 07:45 | 8 |
| 07:44 | egy perc múlva lesz háromnegyed nyolc | 07:45 | 8 |
| 07:45 | háromnegyed nyolc | 07:45 | 8 |
| 07:46 | egy perccel múlt háromnegyed nyolc | 07:45 | 8 |
| 07:55 | öt perc múlva lesz nyolc óra | 08:00 | 8 |
| 07:59 | egy perc múlva lesz nyolc óra | 08:00 | 8 |
| 08:00 | nyolc óra | 08:00 | 8 |

## Digitale klok, duur en tijdzones

De digitale klok gebruikt een dubbele punt en toont minuten altijd met twee cijfers. Het uur volgt het apparaatpatroon voor `hu-HU`. In 12-uursweergave staat *de.* of *du.* vóór de tijd. De 24-uursvraag leest het volledige uurgetal. Bij een wijzerlezing met dagdeel staan *éjjel*, *reggel*, *délután* en *este* vóór het tijdstip. De dagdelen volgen het instelbare spelrooster. Voor tijdsduur blijven *óra* en *perc* na een getal in het enkelvoud, zoals in *két óra két perc*. In een breuklezing staat het uurgetal zelfstandig, zoals in *negyed kettő* voor 01:15. [Hongaars leerkrachtenboek voor het eerste en tweede leerjaar](https://www.nkp.hu/api/media/file/c21964821d906f9a8dc0833b7db316e870f7ce0f#page=109) · [Hongaarse spellingregels §300](https://helyesiras.mta.hu/helyesiras/default/akh12) · [Unicode CLDR](https://unicode.org/cldr/charts/42/summary/hu.html)

| Tijd | 24-uurslezing | Standaarddagdeel |
| --- | --- | --- |
| 00:00 | nulla óra | éjjel |
| 00:05 | nulla óra öt perc | éjjel |
| 12:00 | tizenkét óra | délután |
| 12:05 | tizenkét óra öt perc | délután |
| 17:05 | tizenhét óra öt perc | délután |
| 23:59 | huszonhárom óra ötvenkilenc perc | este |

Om 23:55 levert tien minuten optellen 00:05 op. Om 00:05 levert tien minuten aftrekken 23:55 op. Tijdzonevragen vertrekken uit **Budapest**. De kaart schrijft bijvoorbeeld *január 15.* en *−1,5 óra*. Athene en Londen bieden voorbeelden van één uur vooruit en achteruit. Voor Újdelhi hangt het verschil af van de zomertijd in Boedapest. In januari is het daar 4,5 uur later en in juli 3,5 uur later.

## Conceptteksten voor de App Store

| Veld | Hongaarse tekst |
| --- | --- |
| Naam | Dinóóra |
| Ondertitel | Tanulj meg órát olvasni |
| Zoekwoorden | óraleolvasás,mutató,perc,napszak,matematika,gyakorlás,időzóna |
| Promotietekst | Kalandra fel tíz világban! Olvasd le az órákat, rakd ki szavakkal az időt, és fedezd fel, mennyi az idő más városokban. |
| Versietekst | A Dinóóra mostantól magyarul is játszható. Rakd ki a „fél nyolc” időpontot szókártyákkal, és fedezd fel az időzónákat Budapestről. |

**Beschrijving**

Tanulj meg órát olvasni Dinóval! Tíz világban száz pálya vár. Olvasd le a mutatós és digitális órákat, állítsd be az időt, és rakd ki szókártyákkal, hogy hány óra van.

Számítsd ki, mikor érkezik meg a vonat vagy a repülő. Indulj Budapestről, és fedezd fel, miért mutatnak eltérő időt az órák más városokban.

Válassz feladatot, próbáld ki a példát, és gyakorolj a saját tempódban. Színezd ki az óráidat és a dinódat a kedvenc színeiddel.

| Screenshot | Hongaarse tekst |
| --- | --- |
| Wijzerklok | Olvasd le a mutatókat |
| Woordkaartjes | Rakd ki szavakkal az időt |
| Klok instellen | Állítsd be az órát |
| Wereldkaart | Fedezz fel 10 világot |
| Oefenmenu | Gyakorolj a saját tempódban |
| Tijdzonekaart | Fedezd fel az időzónákat |

De bestaande links gaan naar de Engelstalige secties op de ontwikkelaarssite. Beschikbaarheid van beide pagina’s en lokale screenshots horen bij de releasecontrole. [Ondersteuning](https://www.hakketjak.com/dino-time/contact/#en) · [Privacybeleid](https://www.hakketjak.com/dino-time/privacy/#en) · [Apple over veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

De 16 prestaties en 25 ranglijsten hebben Hongaarse conceptteksten. Controleer bij publicatie of Hongaars in de Game Center-taalkeuze voor deze records beschikbaar is. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Apple over Game Center-prestaties](https://developer.apple.com/help/app-store-connect/configure-game-center/manage-achievements/)

## Verificatie

Xcode bundelt 603 spelteksten en drie iOS-teksten. De gerichte kernsuite doorloopt alle 1.440 wijzerstanden, de 20 vraagtypen in zes tijdsoorten, datum- en tijdnotatie, tijdsduur en tijdzones. De schermtests zijn geslaagd op iPhone 17 Pro en iPad Air met iOS 27. Ze toetsen de taalkeuze en voorkeursopslag na herstart, de woordkaartjes en antwoordfeedback, de 24-uursles en de tijdzonekaart met Boedapest in portret en landschap.

Open staan moedertaalreview van de kloktaal rond de kwartiergrenzen, voorlezen op een fysiek toestel en de kaartjes bij grote tekst.
