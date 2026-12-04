# Pools

**Zegar z Dinem** is de Poolse appnaam. De spel- en systeemcatalogi bevatten vertalingen onder `pl`. Apple gebruikt dezelfde code voor de App Store. `pl-PL` is de locale voor cijfers, datums en de voorleesstem. Pools staat in de taalkiezer als **Polski**. De wijzerles gebruikt *po*, *wpół do* en *za*, zoals in de tabel hieronder. [Apple over metadatacodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [CLDR voor Poolse tijden en datums](https://unicode.org/cldr/charts/50/verify/dates/pl.html)

## Kloktaal voor de vertaalreview

| Tijd | Poolse wijzerlezing | Genoemd uur |
| --- | --- | --- |
| 07:00 | siódma | 7 |
| 07:01 | minuta po siódmej | 7 |
| 07:05 | pięć po siódmej | 7 |
| 07:14 | czternaście po siódmej | 7 |
| 07:15 | kwadrans po siódmej | 7 |
| 07:16 | szesnaście po siódmej | 7 |
| 07:20 | dwadzieścia po siódmej | 7 |
| 07:25 | dwadzieścia pięć po siódmej | 7 |
| 07:29 | dwadzieścia dziewięć po siódmej | 7 |
| 07:30 | wpół do ósmej | 8 |
| 07:31 | za dwadzieścia dziewięć ósma | 8 |
| 07:35 | za dwadzieścia pięć ósma | 8 |
| 07:40 | za dwadzieścia ósma | 8 |
| 07:44 | za szesnaście ósma | 8 |
| 07:45 | za kwadrans ósma | 8 |
| 07:46 | za czternaście ósma | 8 |
| 07:55 | za pięć ósma | 8 |
| 07:59 | za minutę ósma | 8 |
| 08:00 | ósma | 8 |

Na *po* staat het uur in de locatief, zoals *po siódmej*. Na *wpół do* staat het in de genitief, zoals *wpół do ósmej*. Na *za* staat het volgende uur in de basisvorm, zoals *za pięć ósma*. Bij één minuut wisselen *minuta po* en *za minutę*. *Siódma piętnaście* en *piętnaście po siódmej* zijn ook gangbare lezingen van 07:15. In een afspraak gebruik je bijvoorbeeld *o siódmej*. [Pools lesmateriaal op gov.pl](https://www.gov.pl/attachment/ca0ccab2-53f0-4050-9c38-c476066ad47e#page=41) · [Po polsku po Polsce over kloktijden](https://popolskupopolsce.edu.pl/lekcja/10/OPOLSKIE) · [Woordenboek van de Poolse Academie van Wetenschappen](https://wsjp.pl/haslo/podglad/38597/siodma)

De vertalingen gebruiken `godz.` en `min` voor korte duur- en tijdzonelabels. De sterrenteller maakt onderscheid tussen *1 gwiazdka*, *2 gwiazdki*, *5 gwiazdek*, *12 gwiazdek* en *22 gwiazdki*. De dagdeelnamen zijn *noc*, *rano*, *popołudnie* en *wieczór*. Bij een gesproken tijd horen *w nocy*, *rano*, *po południu* en *wieczorem*. 00:00 heet *północ*. 12:00 kan *południe* heten. De 24-uurshelptekst leest 17:05 als *siedemnasta zero pięć*. Controleer bij de lesintegratie ook 00:05, 12:05 en 23:59 en beide richtingen over middernacht. [CLDR voor Poolse meervouden en getallen](https://www.unicode.org/cldr/cldr-aux/charts/37/verify/numbers/pl.html) · [Pools lesmateriaal over tijdseenheden](https://zpe.gov.pl/a/slownik/DnPHVQDvd)

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Zegar z Dinem |
| Ondertitel | Naucz się odczytywać godziny |
| Zoekwoorden | wskazówki,minuty,kwadrans,matematyka,dzieci,ćwiczenia,szkoła,strefy |
| Promotietekst | Odkryj z Dinem 10 światów! Odczytuj godziny, ustawiaj wskazówki i sprawdzaj, która jest godzina w innych miastach. |
| Versietekst | Zegar z Dinem jest już po polsku! Układaj godziny ze słów, rozwiązuj zadania z czasem i poznawaj strefy czasowe. |

**Beschrijving**

Odkryj z Dinem 100 poziomów w 10 światach. Odczytuj godziny na zegarach wskazówkowych i cyfrowych, ustawiaj wskazówki i układaj godziny ze słów.

Oblicz, ile minut minęło, sprawdź, o której przyjedzie pociąg, i poznaj strefy czasowe. Wybierz własne tempo ćwiczeń. Gdy potrzebujesz pomocy, zobacz przykład.

Dobierz kolory dinozaura i zaprojektuj własne zegary.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Odczytaj godzinę ze wskazówek |
| Woordkaartjes | Ułóż godzinę ze słów |
| Klok instellen | Ustaw wskazówki zegara |
| Wereldkaart | Odkryj z Dinem 10 światów |
| Oefenmenu | Ćwicz we własnym tempie |
| Tijdzonekaart | Poznaj strefy czasowe |

De winkelteksten beschrijven de beoogde volledige Poolse versie. De concepten voor Game Center omvatten 16 achievements en 25 ranglijsten. Poolse contact- en privacywebteksten, definitieve screenshots en bevestiging van de Poolse Game Center-velden in App Store Connect staan nog open. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [App Store-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- De catalogi dekken alle 602 spelsleutels en drie systeemteksten. De 27 spelsleutels met invulwaarden gebruiken dezelfde argumentnummers en typen als de brontekst.
- Xcode bouwde de simulator-app met de Poolse systeemteksten en de twee meervoudstabellen. Met de gebouwde bundel gaf Foundation *1 gwiazdka*, *2 gwiazdki*, *5 gwiazdek*, *12 gwiazdek* en *22 gwiazdki* terug.
- De algemene lokalisatiesuite slaagde met 110.681 controles en de volledige kernsuite met 2.796.292 controles. De Poolse vertalingen zijn apart op volledigheid, formaatargumenten en compilatie gecontroleerd.

## Review

Laat een Poolstalige reviewer de formuleringen rond 07:29–07:31, 07:45 en 07:59 beoordelen, samen met de toon van de kinderteksten en de tekst voor ouders. De controle in de app omvat straks taalkeuze, schermruimte op iPhone en iPad, uitspraak en VoiceOver. Controleer bij tijdzones het Poolse label *Warszawa* en de plaatsnamen in de volledige vraagzin.
