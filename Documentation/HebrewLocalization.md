# Hebreeuws in Dino Klokkijken

De taalkiezer toont **עברית** en de app heet **השעון של דינו** op het beginscherm. Xcode en App Store Connect gebruiken `he`. Israël is de basis voor de vertaling, datum en tijd (`he-IL`) en voor de voorleesstem (`he-IL`, indien geïnstalleerd). De interface en woordkaarten lezen van rechts naar links. Wijzerstanden, de volgorde van uren en minuten op de digitale klok en de geografische kaart volgen hun gebruikelijke richting. De geschreven vraag blijft beschikbaar als er geen geschikte stem is. [App Store-talen](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Taal van voorleesstemmen](https://developer.apple.com/documentation/avfaudio/avspeechsynthesisvoice/language)

## Klokles

Het Israëlische lesprogramma behandelt de wijzerklok eerst met hele en halve uren. Lesmateriaal breidt dat uit met kwartieren. In dit spel noemen de woordkaarten tot en met minuut 30 het huidige uur. Na het halfuur noemen ze eerst de resterende minuten en dan het volgende uur. Het uur krijgt dan het voorvoegsel **ל**. Bij kwartieren en halve uren gebruikt de les **ורבע**, **וחצי** en **רבע ל־**. De andere kaarten schrijven **דקה אחת**, **שתי דקות** of het vrouwelijke telwoord met **דקות**. [Israëlisch lesprogramma voor meten en tijd](https://meyda.education.gov.il/files/Tochniyot_Limudim/Math/Yesodi/Mevoeret/B.Medidot.pdf) · [Lesmateriaal voor kwartieren en halve uren](https://school.kotar.cet.ac.il/kotarapp/index/Page.aspx?nBookID=102764705&nPageID=102765771&nTocEntryID=102766019) · [Israëlisch lesmateriaal voor telwoorden](https://meyda.education.gov.il/files/Pop/0files/ivrit_habaah_lashon/pedagogia/shem-mispar.pdf)

| Tijd | Woordkaarten | Uur en aanwijzing op de klok |
| --- | --- | --- |
| 07:00 | שבע | 7 · heel uur |
| 07:01 | שבע ודקה אחת | 7 · 1 minuut vanaf 12 |
| 07:05 | שבע וחמש דקות | 7 · 5 minuten vanaf 12 |
| 07:14 | שבע וארבע עשרה דקות | 7 · 14 minuten vanaf 12 |
| 07:15 | שבע ורבע | 7 · 15 minuten vanaf 12 |
| 07:16 | שבע ושש עשרה דקות | 7 · 16 minuten vanaf 12 |
| 07:20 | שבע ועשרים דקות | 7 · 20 minuten vanaf 12 |
| 07:25 | שבע ועשרים וחמש דקות | 7 · 25 minuten vanaf 12 |
| 07:29 | שבע ועשרים ותשע דקות | 7 · 29 minuten vanaf 12 |
| 07:30 | שבע וחצי | 7 · 30 minuten vanaf 12 |
| 07:31 | עשרים ותשע דקות לשמונה | 8 · nog 29 minuten tot 12 |
| 07:35 | עשרים וחמש דקות לשמונה | 8 · nog 25 minuten tot 12 |
| 07:40 | עשרים דקות לשמונה | 8 · nog 20 minuten tot 12 |
| 07:44 | שש עשרה דקות לשמונה | 8 · nog 16 minuten tot 12 |
| 07:45 | רבע לשמונה | 8 · nog 15 minuten tot 12 |
| 07:46 | ארבע עשרה דקות לשמונה | 8 · nog 14 minuten tot 12 |
| 07:55 | חמש דקות לשמונה | 8 · nog 5 minuten tot 12 |
| 07:59 | דקה אחת לשמונה | 8 · nog 1 minuut tot 12 |
| 08:00 | שמונה | 8 · heel uur |

**שבע וחמישה** is een korte spreekvariant van **שבע וחמש דקות**. **שבע ארבעים וחמש** en **רבע לשמונה** duiden hetzelfde tijdstip aan. De woordkaarten bieden één oefenzin per tijdstip. Bij een klok kiezen of instellen bepaalt het tijdstip de score. De voorleesknop leest in de woordkaartenoefening de opdracht.

## Digitale klok en tijdzones

De digitale klok gebruikt cijfers 0–9, een dubbele punt en twee cijfers voor de minuten. In 12-uursnotatie geeft de systeemformatter het dagdeel na de kloktijd. In 24-uursnotatie leest de les het volledige uur. Het voorbeeld laat zien hoe je bij een uur boven twaalf 12 aftrekt om de bijbehorende 12-uursweergave te begrijpen. De aparte dagdeeloefening gebruikt vier instelbare vakken met standaardgrenzen om 00:00, 06:00, 12:00 en 18:00. Duur verschijnt compact als **1 ש׳ 5 דק׳** en gesproken met onder meer **שעה אחת**, **שעתיים**, **דקה אחת** en **שתי דקות**. [Hebreeuwse localegegevens in Unicode CLDR](https://unicode.org/cldr/charts/42/summary/he.html) · [Meervoudsvormen in Unicode CLDR](https://unicode.org/cldr/charts/50/supplemental/language_plural_rules.html)

| Tijdstip | Uur in 12-uursnotatie | Voluit in de 24-uursles | Apart dagdeel |
| --- | --- | --- | --- |
| 00:00 | 12:00 | חצות | לילה |
| 00:05 | 12:05 | אפס וחמש דקות | לילה |
| 12:00 | 12:00 | שתים עשרה בדיוק | אחר הצהריים |
| 12:05 | 12:05 | שתים עשרה וחמש דקות | אחר הצהריים |
| 17:05 | 5:05 | שבע עשרה וחמש דקות | אחר הצהריים |
| 23:59 | 11:59 | עשרים ושלוש וחמישים ותשע דקות | ערב |

Om 23:55 plus 10 minuten is het 00:05 op de volgende dag. Om 00:05 min 10 minuten is het 23:55 op de vorige dag. Tijdzonevragen vertrekken uit **ירושלים**. Vanuit Jeruzalem ligt Riyad in januari een uur vooruit en in juli op dezelfde tijd. New Delhi ligt in juli tweeënhalf uur vooruit. Londen ligt normaal twee uur achter en tijdelijk drie uur achter wanneer de zomertijd in Israël eerder begint. Voor datum, berekening en animatie gebruikt het spel dezelfde peildatum. [IANA-tijdzones voor Azië](https://data.iana.org/time-zones/tzdb/asia) · [IANA-tijdzones voor Europa](https://data.iana.org/time-zones/tzdb/europe)

## App Store-concept voor Israël

| Veld | Voorstel |
| --- | --- |
| Appnaam | השעון של דינו |
| Ondertitel | לומדים לקרוא שעון |
| Promotietekst | יוצאים להרפתקה עם דינו! מזיזים את מחוגי השעון, מרכיבים את השעה מכרטיסים ומגלים מה השעה בערים ברחבי העולם. |
| Zoekwoorden | מחוגים,שעות,דקות,חשבון,ילדים,זמן,שעון דיגיטלי |
| Versietekst | עכשיו אפשר לשחק בעברית! מרכיבים את השעה בכרטיסים ויוצאים מירושלים לגלות אזורי זמן ברחבי העולם. |

**Beschrijving**

על איזו ספרה מצביע המחוג הארוך? יוצאים עם דינו להרפתקה בעשרה עולמות ומתרגלים קריאת שעון מחוגים ושעון דיגיטלי במאה שלבים.

מזיזים את המחוגים, מחברים בין שעון לשעה המתאימה ומרכיבים את השעה מכרטיסים. בהמשך מחשבים כמה זמן עבר, מתי רכבת או מטוס יגיעו ומה השעה בערים אחרות בעולם.

במצב תרגול אפשר לבחור את סוג השאלה ואת השעות, לראות דוגמה ולשחק בקצב שלך. אפשר גם לבחור צבעים לדינו שלך ולעצב את השעונים.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | קוראים את מחוגי השעון |
| Woordkaarten | מרכיבים את השעה במילים |
| Klok instellen | מזיזים את המחוגים לשעה הנכונה |
| Wereldkaart | יוצאים להרפתקה בעשרה עולמות |
| Oefenmenu | מתרגלים בקצב שלך |
| Tijdzonekaart | יוצאים מירושלים לגלות אזורי זמן |

De conceptteksten voor 16 achievements en 25 ranglijsten staan bij de bestaande Game Center-identifiers. De game verwijst naar de Engelstalige ondersteunings- en privacypagina’s. Beide projectpagina’s gaven HTTP 200. Hebreeuwse webteksten en definitieve screenshots staan open voor de winkelreview. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Game Center-metadata](https://developer.apple.com/documentation/appstoreconnectapi/game-center) · [Ondersteuning](https://www.hakketjak.com/dino-time/contact/#en) · [Privacyverklaring](https://www.hakketjak.com/dino-time/privacy/#en) · [App Store-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- `Tools/test-dino.sh --hebrew-localization` slaagde met 19.236 controles. De test dekt alle 1.440 kloktijden, alle twintig vraagsoorten over zes tijdsoorten, een volledig jaar aan tijdzonevragen en de terugval wanneer alleen een stem in een andere taal beschikbaar is. De volledige kernsuite slaagde met 2.569.280 controles.
- De iOS-build bevat 582 spelteksten en drie systeemteksten in `he.lproj`. De gebouwde waarden komen overeen met de catalogi. De App Store-naam en ondertitel tellen 13 en 17 tekens. De zoekwoorden beslaan 83 UTF-8-bytes.
- Op iPhone 18 Pro en iPad Pro 13-inch met iOS 27 slaagden vier schermtests per toestel. Ze controleren de eerste start, taalwissel en bewaarde taalkeuze, de woordkaarten met goede en foute feedback, de 24-uursles en Jeruzalem als vertrekpunt in portret en landscape. Op beide schermformaten zijn de woordkaarten visueel gecontroleerd.
- Laat een moedertaalspreker uit Israël de zin rond 07:31, de uitspraak van **שתים עשרה** en **רבע לשמונה**, de ouder- en privacyteksten en de winkeltekst beoordelen. Controleer op een toestel de hoorbare uitspraak, VoiceOver, grote tekst en een upgrade vanaf een uitgebrachte versie.
