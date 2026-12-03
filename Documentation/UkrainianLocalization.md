# Oekraïense lokalisatie

De app heet **Діно і час** onder het iOS-appicoon. In de taalkiezer staat **Українська**. De bundel en App Store Connect gebruiken `uk`. De klok, datum en voorkeursstem gebruiken `uk-UA`. Als er geen Oekraïense stem beschikbaar is, blijft de vraag leesbaar op het scherm. De externe contactpagina en het externe privacybeleid gebruiken de Engelstalige versie. [Apple over lokalisatiecodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md)

## Kloktaal

Op de vraag *Котра година?* volgt een vrouwelijk rangtelwoord, zoals *сьома година*. Van :01 tot en met :30 telt de wijzerles vooruit vanaf :00. Op het kaartje voor het volgende uur staat *на* met de juiste naamval, zoals *на восьму* of *на третю*. Vanaf :31 telt de wijzerles terug vanaf het volgende hele uur. Het minutenkaartje begint dan met *за* en het uur staat in de nominatief. Bij :15, :30 en :45 toont de schaal respectievelijk ¼, ½ en ¼. De kaartjes oefenen één vaste formulering per tijdstip. Gangbare varianten zijn bijvoorbeeld *чверть по сьомій*, *чверть до восьмої* en de exacte lezing *сьома година сорок п’ять хвилин*. [Oekraïens schoolboek, hoofdstuk over tijdsaanduidingen](https://lib.imzo.gov.ua/wa-data/public/site/books2/pidruchnyky-6-klas-2019/01-ukrainska-mova-dlya-nacionalnyh-menshyn-6-klas/babych-ukrmova-6-kl-rumun.pdf#page=181)

| Tijd | Woordkaartjes | Uur in de zin | Hint |
| --- | --- | --- | --- |
| 07:00 | сьома година | 7 | :00 |
| 07:01 | одна хвилина на восьму | 8 | 1 min vanaf :00 |
| 07:05 | п’ять хвилин на восьму | 8 | 5 min vanaf :00 |
| 07:14 | чотирнадцять хвилин на восьму | 8 | 14 min vanaf :00 |
| 07:15 | чверть на восьму | 8 | ¼ vanaf :00 |
| 07:16 | шістнадцять хвилин на восьму | 8 | 16 min vanaf :00 |
| 07:20 | двадцять хвилин на восьму | 8 | 20 min vanaf :00 |
| 07:25 | двадцять п’ять хвилин на восьму | 8 | 25 min vanaf :00 |
| 07:29 | двадцять дев’ять хвилин на восьму | 8 | 29 min vanaf :00 |
| 07:30 | пів на восьму | 8 | ½ vanaf :00 |
| 07:31 | за двадцять дев’ять хвилин восьма | 8 | 29 min tot :00 |
| 07:35 | за двадцять п’ять хвилин восьма | 8 | 25 min tot :00 |
| 07:40 | за двадцять хвилин восьма | 8 | 20 min tot :00 |
| 07:44 | за шістнадцять хвилин восьма | 8 | 16 min tot :00 |
| 07:45 | за чверть восьма | 8 | ¼ tot :00 |
| 07:46 | за чотирнадцять хвилин восьма | 8 | 14 min tot :00 |
| 07:55 | за п’ять хвилин восьма | 8 | 5 min tot :00 |
| 07:59 | за одну хвилину восьма | 8 | 1 min tot :00 |
| 08:00 | восьма година | 8 | :00 |

De digitale klok gebruikt de notatie van de les of de klokinstelling. Het 24-uursformaat gebruikt `HH:mm`. Het 12-uursformaat gebruikt de lokale aanduidingen `дп` en `пп`. Bij een oefening met dagdelen hanteert de app de ingestelde grenzen voor *ніч*, *ранок*, *день* en *вечір*. Een los dagdeellabel hoort bij de afgelezen tijd, ook als de wijzerzin het volgende uur noemt. Zo blijft 23:59 bij de standaardinstelling een minuut van de avond. [CLDR-weergave en dagdelen](https://www.unicode.org/cldr/charts/46/summary/uk.html)

| Digitale tijd | 24-uurslezing | Standaarddagdeel |
| --- | --- | --- |
| 00:00 | північ | ніч |
| 00:05 | нуль годин п’ять хвилин | ніч |
| 12:00 | полудень | день |
| 12:05 | дванадцята година п’ять хвилин | день |
| 17:05 | сімнадцята година п’ять хвилин | день |
| 23:59 | двадцять третя година п’ятдесят дев’ять хвилин | вечір |

Een duur gebruikt telwoorden en de passende eenheden, bijvoorbeeld `1 година 1 хвилина` of `2 години 5 хвилин`. In *через 1 годину 1 хвилину* veranderen beide naamvallen. De sterrenteller gebruikt onder meer `21 зірка`, `22 зірки` en `25 зірок`. Bij rekenen over middernacht geeft 23:55 + 10 minuten 00:05 en 00:05 − 10 minuten 23:55. [CLDR-meervouden](https://unicode.org/cldr/charts/49/supplemental/language_plural_rules.html#uk)

De tijdzonevragen vertrekken uit **Київ** (`Europe/Kyiv`). De kaart toont bijvoorbeeld `15 січня` en gebruikt bij halve uren een decimale komma, zoals `+3,5 год`. New Delhi ligt op 15 januari 2026 drieënhalf uur voor op Kyiv en op 15 juli tweeënhalf uur. [IANA-tijdzonedatabase](https://data.iana.org/time-zones/tzdb/zone1970.tab)

## App Store-concept

| Veld | Tekstvoorstel |
| --- | --- |
| Naam | Діно і час |
| Ondertitel | Вчимося читати годинник |
| Zoekwoorden | годинник,стрілки,хвилини,діти,вправи,школа,пояси |
| Promotietekst | Досліджуй десять світів із Діно! Читай час за стрілками, складай вислови з карток і дізнавайся, котра година в інших містах. |
| Nieuw in deze versie | Тепер можна грати українською! Називай час за стрілками, складай вислови з карток і досліджуй часові пояси, вирушаючи з Києва. |

**Beschrijving**

Вчися визначати час разом із Діно. На тебе чекають 100 рівнів у десяти світах. Читай час на годинниках зі стрілками й цифрових годинниках, встановлюй час і складай вислови з карток.

Дізнайся, коли прибуде потяг або приземлиться літак. Вирушай із Києва й досліджуй, чому годинники в різних містах одночасно показують різний час.

Вибирай завдання, дивись приклади й тренуйся у своєму темпі. Розфарбуй свого динозаврика й годинники улюбленими кольорами.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Визначай час за стрілками |
| Woordkaartjes | Називай час словами |
| Klok instellen | Встановлюй час |
| Wereldkaart | Досліджуй десять світів |
| Oefenmenu | Тренуйся у своєму темпі |
| Tijdzonekaart | Відкривай часові пояси |

De projectconfiguratie verwijst naar de bestaande externe pagina’s. Controleer de bereikbaarheid en de ondersteuningsgegevens vóór plaatsing in de App Store. De daadwerkelijke App Store-screenshots staan nog open. [Contact](https://www.hakketjak.com/dino-time/contact/#en) · [Privacybeleid](https://www.hakketjak.com/dino-time/privacy/#en) · [App Store-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

De Game Center-concepten dekken 16 prestaties en 25 ranglijsten. De taalkeuze voor Game Center moet nog in App Store Connect worden bevestigd. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json)

## Gecontroleerd

- Xcode bundelt 605 spelsleutels en drie iOS-systeemteksten in `uk.lproj`. De meervouden voor sterren en vrienden zijn uit de gebouwde bundel gecontroleerd voor 0, 1, 2, 5, 11, 21, 24 en 112.
- De Oekraïense kerntests slaagden met 5.767 controles. Ze dekken alle 60 minuten op de wijzerklok, digitaal lezen, naamvallen in rekenvragen en opgaven vanuit Kyiv. De gedeelde lokalisatiesuite slaagde met 145.577 controles en de volledige kernsuite met 2.892.888.
- De iPhone-simulator toont de Oekraïense personalisatieteksten. Op de iPad-simulator is de vraag van Kyiv naar Berlijn visueel gecontroleerd. De automatische iPhone-test van de 24-uursles liep tegen een time-out aan bij het wachten op de volgende vraag.
- De eerste iPhone-weergave kapte het lange antwoord bij 15:59 af. De leeskaartjes krijgen nu ruimte om over extra regels te lopen. De aangepaste Xcode-build slaagde.
- De App Store-zoekwoorden gebruiken 90 van de toegestane 100 bytes.

## Review vóór publicatie

- Laat een Oekraïense moedertaalspreker met ervaring in het basisonderwijs het taalgebruik beoordelen, vooral de overgang van *на* naar *за* rond het halve uur en de uitleg van de wijzerhint.
- Controleer de vernieuwde leeskaartjes op een smal scherm. De iPhone-simulator bleef bij de hercontrole op het opstartscherm.
- Controleer de uitspraak op een fysiek toestel met een Oekraïense stem en de toegankelijkheid zonder die stem. Bekijk ook de iOS-appnaam onder het appicoon en de Game Center-toestemmingsmelding op een Oekraïens toestel.
