# Kroatische lokalisatie

De app heet **Dinov sat**. De taalkeuze toont **Hrvatski** en gebruikt `hr` voor de appbundel en App Store. `hr-HR` bepaalt de klok- en datumnotatie en heeft de voorkeur bij het kiezen van een voorleesstem. Als er geen Kroatische stem beschikbaar is, blijft de geschreven vraag beschikbaar. [Apple-locales](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes) · [Unicode CLDR](https://unicode.org/cldr/charts/47/summary/hr.html)

## Kloktaal

Op de wijzerklok oefenen kinderen hele uren met *sat*, *sata* of *sati*. Bij de meeste exacte minuten noemen ze het huidige uur en het aantal verstreken minuten. Op :30 gebruiken ze *pola* met het volgende uur. Vanaf :45 oefenen ze hoeveel minuten het nog duurt tot het volgende uur. Het halve uur en de aftelvorm staan voor het uurkaartje. De verstreken minuten staan erachter. Het Kroatische onderwijsprogramma geeft zowel *pola deset* als *devet i trideset* als voorbeelden. Kroatisch lesmateriaal gebruikt *petnaest minuta do osam* voor 07:45. De kaartjes oefenen telkens één constructie. [Kroatisch onderwijsprogramma](https://sredisnjikatalogrh.gov.hr/srce-arhiva/263/128973/narodne-novine.nn.hr/clanci/sluzbeni/2014_12_154_2920.html) · [Basisschoolmateriaal](https://kabinet.alfa.hr/storage/fc6012f3-381c-431e-aa18-ad19aa0509a4.pdf#page=18) · [Lesmateriaal uit Zagreb](https://www.scp.hr/file/Njema%C4%8Dki%20jezik%201_r%20TL%C5%A0-2_strani%20jezik.pdf#page=6)

| Tijd | Lezing in het spel | Genoemd uur | Referentie op de klok |
| --- | --- | --- | --- |
| 07:00 | sedam sati | 7 | :00 |
| 07:01 | sedam sati i jedna minuta | 7 | :00 |
| 07:05 | sedam sati i pet minuta | 7 | :00 |
| 07:14 | sedam sati i četrnaest minuta | 7 | :00 |
| 07:15 | sedam sati i petnaest minuta | 7 | :00 |
| 07:16 | sedam sati i šesnaest minuta | 7 | :00 |
| 07:20 | sedam sati i dvadeset minuta | 7 | :00 |
| 07:25 | sedam sati i dvadeset pet minuta | 7 | :00 |
| 07:29 | sedam sati i dvadeset devet minuta | 7 | :00 |
| 07:30 | pola osam | 8 | :30 |
| 07:31 | sedam sati i trideset jedna minuta | 7 | :00 |
| 07:35 | sedam sati i trideset pet minuta | 7 | :00 |
| 07:40 | sedam sati i četrdeset minuta | 7 | :00 |
| 07:44 | sedam sati i četrdeset četiri minute | 7 | :00 |
| 07:45 | petnaest minuta do osam | 8 | :60 |
| 07:46 | četrnaest minuta do osam | 8 | :60 |
| 07:55 | pet minuta do osam | 8 | :60 |
| 07:59 | jedna minuta do osam | 8 | :60 |
| 08:00 | osam sati | 8 | :00 |

De 24-uursles gebruikt `HH:mm` en noemt het volledige uur. De expliciete 12-uursinstelling gebruikt de systeemnotatie van `hr-HR`, bijvoorbeeld `05:05 PM` voor 17:05. De uitleg noemt 00:00 ook *ponoć*. De dagdelen in de speeloefening zijn *noć*, *jutro*, *poslijepodne* en *večer*. Als een dagdeel achter de gesproken tijd volgt, gebruikt het spel *noću*, *ujutro*, *poslijepodne* of *navečer*. [Hrvatski pravopis](https://pravopis.hr/pravilo/znak-za-odjeljivanje-sati-i-minuta/77/) · [Unicode CLDR](https://unicode.org/cldr/charts/47/summary/hr.html)

| Tijd | 24-uurslezing | Standaard dagdeel |
| --- | --- | --- |
| 00:00 | nula sati | noć |
| 00:05 | nula sati i pet minuta | noć |
| 12:00 | dvanaest sati | poslijepodne |
| 12:05 | dvanaest sati i pet minuta | poslijepodne |
| 17:05 | sedamnaest sati i pet minuta | poslijepodne |
| 23:59 | dvadeset tri sata i pedeset devet minuta | večer |

De gesproken les verbuigt telwoorden en eenheden, bijvoorbeeld *jedan sat i dvije minute*, *dvadeset jedan sat* en *dvanaest minuta*. De klok toont compacte eenheden `h` en `min`. De catalogus gebruikt drie meervoudsvormen voor aantallen sterren en vrienden. [Kroatische eenheden](https://unicode.org/cldr/charts/48/grammar/hr.html) · [Kroatische meervouden](https://www.unicode.org/cldr/cldr-aux/charts/29/supplemental/language_plural_rules.html)

Tien minuten na 23:55 is het 00:05. Tien minuten vóór 00:05 is het 23:55 op de vorige dag. Zagreb (`Europe/Zagreb`) is het vertrekpunt voor tijdzonevragen. Op 15 januari is het in New Delhi 4,5 uur later en op 15 juli 3,5 uur later. Londen loopt één uur achter, Athene één uur voor en Berlijn toont hetzelfde tijdstip.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dinov sat |
| Ondertitel | Nauči gledati na sat |
| Zoekwoorden | kazaljke,minute,sati,vrijeme,djeca,matematika,škola,vježbe,vremenske zone |
| Promotietekst | Kreni s Dinom u 10 svjetova! Očitaj kazaljke, složi vrijeme riječima i otkrij koliko je sati u drugim gradovima. |
| Versietekst | Igra je sada dostupna na hrvatskom. Složi „pola osam” od kartica i kreni iz Zagreba u istraživanje vremenskih zona. |

**Beschrijving**

Nauči gledati na sat uz Dina kroz 100 razina u 10 svjetova. Očitaj satove s kazaljkama i digitalne satove, namjesti vrijeme i složi rečenice od kartica.

Izračunaj kada stiže vlak ili kada slijeće avion. Kreni iz Zagreba i otkrij zašto satovi u različitim gradovima pokazuju različito vrijeme.

Odaberi što želiš vježbati, pogledaj primjer i igraj svojim tempom. Uredi svog Dina i satove omiljenim bojama.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Očitaj kazaljke |
| Woordkaartjes | Složi vrijeme riječima |
| Klok instellen | Namjesti vrijeme na satu |
| Wereldkaart | Istraži 10 svjetova |
| Oefenmenu | Vježbaj svojim tempom |
| Tijdzonekaart | Otkrij vremenske zone |

De Kroatische Game Center-concepten dekken 16 prestaties en 25 ranglijsten. De app verwijst naar de bestaande Engelse contact- en privacytekst. Kroatische webteksten, definitieve schermafbeeldingen en publicatie staan open. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Contact](https://www.hakketjak.com/dino-time/contact/#en) · [Privacy](https://www.hakketjak.com/dino-time/privacy/#en) · [Apple-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Controles

- Xcode bouwde de simulatorapp met 602 Kroatische spelsleutels en drie systeemteksten. De catalogussen dekken de opmaakargumenten en de drie Kroatische meervoudsvormen.
- De gerichte kernsuite slaagde met 12.721 controles via `Tools/test-dino.sh --croatian-localization`. Ze controleert alle 1.440 tijdstippen, de juiste en foute woordkaartjes, digitale notatie, alle oefenvraagtypen en de tijdzonevragen vanuit Zagreb.
- De volledige kernsuite slaagde met 2.796.292 controles via `Tools/test-dino.sh`.
- Op de iPhone-simulator slaagden de controles voor taalkeuze, herstart met opgeslagen voorkeur, terugkeer naar de systeemtaal, kwartierkaartjes, antwoordfeedback en de 24-uursles. De tijdzonekaart vanuit Zagreb slaagde staand en liggend op zowel iPhone als iPad.

Laat een Kroatische moedertaalspreker de precieze overgang naar *do* bij :45, de dagdelen, de ouderteksten en de uitspraak op een fysiek toestel nalopen.
