# Zweeds voor Zweden

Spelers kunnen **Svenska** kiezen in de app. Op een Zweedstalig iOS-apparaat heet de app **Dino lär sig klockan**. De spelcatalogus bevat 599 Zweedse sleutels, waaronder het stadslabel Stockholm. De systeemcatalogus bevat drie Zweedse teksten. De taalkeuze en App Store Connect gebruiken `sv`. Klok, datum en voorkeursstem gebruiken `sv-SE`. [Spelcatalogus](../Localizable.xcstrings) · [Systeemcatalogus](../InfoPlist.xcstrings)

## Klokles

Zweeds lesmateriaal gebruikt *kvart över* bij :15 en *kvart i* bij :45. Bij *halv* noemt de wijzerles het komende hele uur. Het materiaal geeft bij :20 *tjugo över* en bij :40 *tjugo i*. Voor losse minuten gebruikt de les van :21 tot en met :39 het halve uur als referentie. De kaartjes volgen de volgorde minuten, richting, eventueel *halv* en het uur. De minuutboog loopt tussen de getoonde minuut en het referentiepunt in de tabel. [Sanoma Utbildning, Koll på matematik](https://www.sanomautbildning.se/4a0e14/globalassets/forskola-ak-6/koll-pa-matematik-f-3/pdfer/facit/kpm3bgrundbok_facit.pdf#page=71) · [Opetushallitus over Zweedse kloktaal](https://www.oph.fi/fi/oppimateriaali/hej-ruotsin-oppimateriaalin-opettajan-opas/7-luokka/aanitekasikirjoitukset/3-vad-ar)

| Tijd | Wijzerlezing in het spel | Genoemd uur | Referentieminuut |
| --- | --- | --- | --- |
| 07:00 | sju | 7 | :00 |
| 07:01 | en minut över sju | 7 | :00 |
| 07:05 | fem minuter över sju | 7 | :00 |
| 07:14 | fjorton minuter över sju | 7 | :00 |
| 07:15 | kvart över sju | 7 | :00 |
| 07:16 | sexton minuter över sju | 7 | :00 |
| 07:20 | tjugo minuter över sju | 7 | :00 |
| 07:21 | nio minuter i halv åtta | 8 | :30 |
| 07:25 | fem minuter i halv åtta | 8 | :30 |
| 07:29 | en minut i halv åtta | 8 | :30 |
| 07:30 | halv åtta | 8 | :30 |
| 07:31 | en minut över halv åtta | 8 | :30 |
| 07:35 | fem minuter över halv åtta | 8 | :30 |
| 07:39 | nio minuter över halv åtta | 8 | :30 |
| 07:40 | tjugo minuter i åtta | 8 | :00 van het volgende uur |
| 07:44 | sexton minuter i åtta | 8 | :00 van het volgende uur |
| 07:45 | kvart i åtta | 8 | :00 van het volgende uur |
| 07:46 | fjorton minuter i åtta | 8 | :00 van het volgende uur |
| 07:55 | fem minuter i åtta | 8 | :00 van het volgende uur |
| 07:59 | en minut i åtta | 8 | :00 van het volgende uur |
| 08:00 | åtta | 8 | :00 |

In het dagelijks taalgebruik kun je bijvoorbeeld *fem i halv åtta* zeggen voor 07:25. Op de kaartjes staat bij exacte aantallen *minut* of *minuter*. Bij hele uren is alleen het uurkaartje nodig. Bij :30 zijn dat *halv* en het volgende uur. Voor een duur gebruikt de les *en timme och en minut* bij 61 minuten. De compacte eenheden zijn `h` en `min`. Eén ster is *en stjärna*, meerdere zijn *stjärnor*. [Unicode CLDR voor Zweedse eenheden](https://www.unicode.org/cldr/charts/44/grammar/sv.html)

De digitale 24-uursles gebruikt `HH:mm` en leest het uurgetal volledig. De expliciete 12-uursweergave geeft bijvoorbeeld `5:05 em` bij 17:05, met een smalle vaste spatie vóór `em`. Zweeds gebruikt ook punten in geschreven kloktijden. [Zweedse schrijfregels](https://frageladan.isof.se/faqs/22011) · [Unicode CLDR voor Zweedse tijden](https://unicode.org/cldr/charts/49/verify/dates/sv.html)

| Tijd | 24-uurslezing in het spel | Standaard dagdeel in het spel |
| --- | --- | --- |
| 00:00 | noll | natt |
| 00:05 | noll noll fem | natt |
| 12:00 | tolv | eftermiddag |
| 12:05 | tolv noll fem | eftermiddag |
| 17:05 | sjutton noll fem | eftermiddag |
| 23:59 | tjugotre femtionio | kväll |

Tien minuten na 23:55 is 00:05 op de volgende dag. Tien minuten vóór 00:05 is 23:55 op de vorige dag. Voor de tijdzonevragen is Stockholm (`Europe/Stockholm`) het vertrekpunt. Op 15 januari is het in New Delhi 4,5 uur later en op 15 juli 3,5 uur later. Londen loopt één uur achter, Helsingfors één uur voor en Berlijn heeft dezelfde tijd.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dino lär sig klockan |
| Ondertitel | Läs av och räkna med tid |
| Zoekwoorden | visare,minuter,kvartar,tid,matte,skola,barn,tidszoner,övningar,tidtabell |
| Promotietekst | Följ med på äventyr i 10 världar! Läs av klockan, sätt ihop tider med ord och upptäck vad klockan är i andra städer. |
| Versietekst | Nu på svenska! Sätt ihop ”halv åtta” med ordkort och upptäck tidszoner med Stockholm som startpunkt. |

**Beschrijving**

Lär dig klockan med Dino på 100 banor i 10 världar. Läs av analoga och digitala klockor, ställ klockan själv och sätt ihop klockslag med ordkort.

Räkna ut när tåget kommer fram eller flyget landar. Res från Stockholm och upptäck varför klockan visar olika tider i olika städer.

Välj vad du vill öva på, titta på ett exempel och spela i din egen takt. Ge din dino och dina klockor dina favoritfärger.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Läs av visarna |
| Woordkaartjes | Bygg tiden med ord |
| Klok instellen | Ställ klockan själv |
| Wereldkaart | Utforska 10 världar |
| Oefenmenu | Öva i din egen takt |
| Tijdzonekaart | Upptäck tidszoner |

De Zweedse Game Center-concepten dekken 16 prestaties en 25 ranglijsten. De bestaande Engelse contact- en privacylinks staan ter controle. Definitieve Zweedse schermafbeeldingen en webteksten staan open. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Contact](https://www.hakketjak.com/dino-time/contact/#en) · [Privacy](https://www.hakketjak.com/dino-time/privacy/#en) · [App Store-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- Xcode 27 compileerde na de tekstcorrecties de 599 spelsleutels en drie systeemteksten, inclusief de meervouden voor sterren en vrienden. Alle bestaande sleutels hebben een Zweedse vertaling met dezelfde opmaakargumenten.
- De conceptnaam telt 20 tekens, de ondertitel 24 en de zoekwoorden 73 bytes. Alle 16 prestaties en 25 ranglijsten hebben een Zweedse tekst. [App Store-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)
- De Zweedse kerntests controleren alle 1.440 kloktijden, de opmaak voor 12 en 24 uur, de stemkeuze en tijdzonevragen vanuit Stockholm in alle moeilijkheidsgraden.
- Op de iPhone 17 Pro- en iPad Air-simulator slaagden vier UI-tests. Ze controleren de eerste start, taalwissel en herstart, goed en fout kiezen met kwartierkaartjes, de 24-uursles en de tijdzonekaart in portret en landscape.
