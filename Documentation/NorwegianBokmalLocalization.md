# Noors Bokmål

De taalkiezer toont **Norsk bokmål**. De app heet **Dino lærer klokka**. De opgeslagen taalkeuze en de appbundel gebruiken `nb`. App Store Connect gebruikt `no`. De taalkeuze herkent ook `no-NO`. De klok, atlasdatum en voorkeursstem gebruiken `nb-NO`. Zonder passende stem blijft de geschreven vraag beschikbaar. [Apple over winkelcodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md)

## Lesprofiel

De wijzerles gebruikt *over* vanaf het hele uur en *på* naar het volgende uur. Van :20 tot en met :40 is :30 het referentiepunt. De tijd in woorden noemt dan het volgende uur. Bij precies :30 kiest het kind *halv* en het uur. Rond :30 komen het aantal minuten en de richting vóór *halv*. Op :15 en :45 vervangt *kvart* het aantal minuten. Bij een heel uur is er alleen een uurkaartje. De minuutboog loopt tussen de wijzerstand en het referentiepunt. [NTNU NoWiN over kloktaal](https://www.ntnu.edu/nowin/2/extras/2.4) · [CyberBook over de volgorde van de wijzerles](https://cdn.cyberbook.no/res/web/npu/metodisk_veiledning_norskpluss_ungdom_bm.pdf#page=17)

| Tijd | Wijzerlezing in het spel | Genoemd uur | Minuutboog |
| --- | --- | --- | --- |
| 07:00 | sju | 7 | :00 |
| 07:01 | ett minutt over sju | 7 | :00 → :01 |
| 07:05 | fem minutter over sju | 7 | :00 → :05 |
| 07:14 | fjorten minutter over sju | 7 | :00 → :14 |
| 07:15 | kvart over sju | 7 | :00 → :15 |
| 07:16 | seksten minutter over sju | 7 | :00 → :16 |
| 07:19 | nitten minutter over sju | 7 | :00 → :19 |
| 07:20 | ti minutter på halv åtte | 8 | :20 → :30 |
| 07:25 | fem minutter på halv åtte | 8 | :25 → :30 |
| 07:29 | ett minutt på halv åtte | 8 | :29 → :30 |
| 07:30 | halv åtte | 8 | :30 |
| 07:31 | ett minutt over halv åtte | 8 | :30 → :31 |
| 07:35 | fem minutter over halv åtte | 8 | :30 → :35 |
| 07:40 | ti minutter over halv åtte | 8 | :30 → :40 |
| 07:41 | nitten minutter på åtte | 8 | :41 → :00 |
| 07:44 | seksten minutter på åtte | 8 | :44 → :00 |
| 07:45 | kvart på åtte | 8 | :45 → :00 |
| 07:46 | fjorten minutter på åtte | 8 | :46 → :00 |
| 07:55 | fem minutter på åtte | 8 | :55 → :00 |
| 07:59 | ett minutt på åtte | 8 | :59 → :00 |
| 08:00 | åtte | 8 | :00 |

In gesprek kun je bijvoorbeeld *fem på halv åtte* voor 07:25 of *sju tjuefem* bij een digitale klok zeggen. Het spel schrijft bij losse minuten *minutt* of *minutter* op het kaartje. De opdracht benoemt de constructie voor een uur of halfuur en geeft per combinatie één passend antwoord. De vorm *ett* hoort bij 01:00 en *ett minutt*. De duur van 61 minuten is *én time og ett minutt*. Een kwartier als duur heet *et kvarter*. De compacte eenheden zijn `t` en `min`, met vaste spaties. De catalogus gebruikt enkelvoud bij 1 en meervoud bij andere gehele aantallen. [NTNU over korte wijzerlezingen](https://www.ntnu.edu/learnnow-pl/4/cecilie/time) · [Unicode CLDR-meervouden](https://www.unicode.org/cldr/charts/48/supplemental/language_plural_rules.html#nb)

De digitale 24-uursklok toont `HH:mm` met cijfers 0–9. Språkrådet staat ook een punt toe in geschreven tijden. De expliciete 12-uursstand toont bijvoorbeeld `5:05 pm` om 17:05, met een smalle vaste spatie vóór het dagdeelteken en zonder voorloopnul bij het uur. In de 24-uursles leest het kind het hele uurgetal en zegt het bij minuten 01–09 eerst *null*. [Unicode CLDR voor Bokmål](https://unicode.org/cldr/charts/42/summary/nb.html) · [Språkrådet over kloknotatie](https://sprakradet.no/godt-og-korrekt-sprak/rettskriving-og-grammatikk/tall-tid-dato/)

| Digitale tijd | 24-uurslezing | Standaard dagdeel in het spel |
| --- | --- | --- |
| 00:00 | null | natt |
| 00:05 | null null fem | natt |
| 12:00 | tolv | ettermiddag |
| 12:05 | tolv null fem | ettermiddag |
| 17:05 | sytten null fem | ettermiddag |
| 23:59 | tjuetre femtini | kveld |

In dagelijkse taal komen ook *formiddag*, *middag* en *midnatt* voor. De vier dagdelen van het spel hebben instelbare grenzen. Tien minuten na 23:55 is 00:05 op de volgende dag. Tien minuten vóór 00:05 is 23:55 op de vorige dag.

De tijdzonekaart vertrekt uit **Oslo** (`Europe/Oslo`). Londen loopt één uur achter, Aten één uur voor en Berlijn heeft dezelfde tijd. New Delhi loopt op 15 januari vier en een half uur voor en op 15 juli drie en een half uur. De kaart toont een verschil van een half uur als `0,5 t`. De tijdsoort en moeilijkheid bepalen welke bestemmingen beschikbaar zijn.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dino lærer klokka |
| Ondertitel | Les klokka og regn med tid |
| Zoekwoorden | visere,minutter,kvarter,matte,skole,tidssoner,oppgaver,barn,øvingsspill |
| Promotietekst | Bli med på eventyr i 10 verdener! Les av klokka, bygg klokkeslett med ord og finn ut hva klokka er i andre byer. |
| Versietekst | Nå på norsk bokmål! Bygg «halv åtte» med ordkort og utforsk tidssoner med Oslo som startpunkt. |

**Beschrijving**

Lær klokka med Dino på 100 baner i 10 verdener. Les av klokker med visere og digitalklokker, still klokka selv og bygg klokkeslett med ordkort.

Regn ut hvor lang tid det er til toget kommer eller flyet lander. Reis fra Oslo og oppdag hvorfor klokka viser ulik tid i forskjellige byer.

Velg hva du vil øve på, se et eksempel og spill i ditt eget tempo. Bruk yndlingsfargene dine på dinoen og klokkene dine.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Les av viserne |
| Woordkaartjes | Bygg klokkeslett med ord |
| Klok instellen | Still klokka selv |
| Wereldkaart | Utforsk 10 verdener |
| Oefenmenu | Øv i ditt eget tempo |
| Tijdzonekaart | Oppdag tidssoner |

De Game Center-concepten omvatten 16 prestaties en 25 ranglijsten. Contact en privacy openen de Engelse pagina’s. Noorse webteksten en definitieve winkelschermafbeeldingen staan open. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Contact](https://www.hakketjak.com/dino-time/contact/#en) · [Privacy](https://www.hakketjak.com/dino-time/privacy/#en) · [App Store-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- De gerichte kernsuite slaagde met 4.335 controles. Ze oefent alle 1.440 wijzertijden, alle twintig vraagtypen in zes tijdsoorten, beide uurcycli en alle tijdzonemoeilijkheden.
- De algemene lokalisatiesuite slaagde met 94.025 controles. De volledige kernsuite slaagde met 2.756.980 controles.
- Xcode 27 bouwde de app en UI-tests. De 598 spelsleutels en drie systeemteksten in `nb.lproj` komen overeen met de catalogi, inclusief de meervouden voor sterren en vrienden.
- Op de iPhone 17 Pro en iPad Air slaagden elk vier UI-tests. Ze controleerden eerste start, taalwissel en herstart, goed en fout kiezen met kwartierkaartjes, de expliciete 24-uursles en de tijdzonekaart vanuit Oslo in portret en landscape. De vraag en alle kaartjes waren zichtbaar op beide portretschermen.
- Stemselectie gebruikt `nb-NO` en laat de vraag op schrift staan wanneer een passende stem ontbreekt. Nora (`nb-NO`) is beschikbaar op de Mac.

## Review voor release

Laat een moedertaalspreker de grensminuten :19–:20 en :40–:41, de digitale lezing bij middernacht, de dagdelen en de ouderteksten beoordelen. Controleer op een fysiek toestel de Noorse voorleesstem, VoiceOver, grote tekst en een upgrade met opgeslagen voortgang.
