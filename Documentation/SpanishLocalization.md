# Spaans (Spanje)

De taalkiezer toont **Español (España)**. De app bewaart de keuze als `es` en levert de scherm- en systeemteksten in `es.lproj`. De winkelpagina, kloknotatie, atlasdatum en voorkeursstem gebruiken `es-ES`. De voorleesfunctie kiest bij afwezigheid van een Spaanse stem uit Spanje een andere Spaanstalige stem. Als er geen Spaanstalige stem beschikbaar is, blijft de vraag leesbaar. [Apple over Xcode-locales](https://developer.apple.com/documentation/xcode/choosing-localization-regions-and-scripts) · [Apple over winkelcodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md)

## Klokkijkles

De eerste woordkaart zegt *la una* of *las* met het uur. Bij :00 en :30 volgt een vaste uitdrukking zoals *en punto* of *y media*. Op andere minuten kiest het kind apart *y* of *menos* en een hoeveelheid zoals *cinco* of *cuarto*. Bij hele uren staat de minutenwijzer op de 12. Bij :15 en :30 telt de boog vanaf de 12. Vanaf :31 telt de boog naar de volgende 12 en noemt de eerste kaart het volgende uur. De kaarten oefenen één vaste constructie. Bij het kiezen of instellen van een klok geldt de onderliggende tijd, dus *las ocho menos cuarto* en *las siete y cuarenta y cinco* verwijzen allebei naar 07:45. [RAE en ASALE over de tijd zeggen](https://www.rae.es/dpd/hora) · [Lesvideo van EducaMadrid](https://mediateca.educa.madrid.org/video/xcbafy1gpqj8hdsf)

| Klok | Woordkaarten | Genoemd uur en boog |
| --- | --- | --- |
| 07:00 | las siete en punto | 7, op 00 |
| 07:01 | las siete y un minuto | 7, 00 → 01 |
| 07:05 | las siete y cinco | 7, 00 → 05 |
| 07:14 | las siete y catorce | 7, 00 → 14 |
| 07:15 | las siete y cuarto | 7, 00 → 15 |
| 07:16 | las siete y dieciséis | 7, 00 → 16 |
| 07:20 | las siete y veinte | 7, 00 → 20 |
| 07:25 | las siete y veinticinco | 7, 00 → 25 |
| 07:29 | las siete y veintinueve | 7, 00 → 29 |
| 07:30 | las siete y media | 7, 00 → 30 |
| 07:31 | las ocho menos veintinueve | 8, 31 → 00 |
| 07:35 | las ocho menos veinticinco | 8, 35 → 00 |
| 07:40 | las ocho menos veinte | 8, 40 → 00 |
| 07:44 | las ocho menos dieciséis | 8, 44 → 00 |
| 07:45 | las ocho menos cuarto | 8, 45 → 00 |
| 07:46 | las ocho menos catorce | 8, 46 → 00 |
| 07:55 | las ocho menos cinco | 8, 55 → 00 |
| 07:59 | las ocho menos un minuto | 8, 59 → 00 |
| 08:00 | las ocho en punto | 8, op 00 |

De digitale klok volgt de regionale notatie met de cijfers 0–9, een dubbele punt en twee minutencijfers. De 24-uursweergave gebruikt bijvoorbeeld `0:05` en `17:05`. In 12-uursstand staat *a. m.* of *p. m.* achter de tijd. De 24-uursles leest het volledige uur. Het instellingenmenu laat spelers de vier dagdelen zelf afbakenen. In de standaardindeling heet 00:00–05:59 *madrugada*, 06:00–11:59 *mañana*, 12:00–17:59 *tarde* en 18:00–23:59 *noche*. Wanneer een gesproken 12-uurszin de twaalf na de middag noemt, gebruikt de app *del mediodía*. [Unicode CLDR over regionale tijdnotatie](https://cldr.unicode.org/translation/date-time/date-time-patterns) · [RAE en ASALE over tijd- en duurnotatie](https://www.rae.es/dpd/hora)

| Tijdstip | Gesproken 24-uurslezing | Standaard dagdeel |
| --- | --- | --- |
| 00:00 | las cero horas | madrugada |
| 00:05 | las cero horas y cinco | madrugada |
| 12:00 | las doce | tarde |
| 12:05 | las doce y cinco | tarde |
| 17:05 | las diecisiete y cinco | tarde |
| 23:59 | las veintitrés y cincuenta y nueve | noche |

Duur gebruikt *h* en *min* met vaste spaties en een decimale komma in tijdzoneverschillen. 61 minuten wordt *una hora y un minuto*. Tien minuten na 23:55 is het 00:05 van de volgende dag. Tien minuten vóór 00:05 is het 23:55 van de vorige dag.

Tijdzonevragen vertrekken uit Madrid (`Europe/Madrid`). Lissabon ligt één uur achter en Athene één uur voor in januari en juli. Parijs heeft op beide datums dezelfde tijd. Ankara ligt in januari twee uur voor en in juli één uur. New Delhi ligt respectievelijk vier en een half en drie en een half uur voor. Wanneer de gekozen tijdsoort halve uren toelaat, toont de les dat als `+4,5 h` of `+3,5 h`.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dino y el reloj |
| Ondertitel | Aprende a leer la hora |
| Zoekwoorden | horas,minutos,agujas,digital,analógico,primaria,matemáticas,ejercicios,tiempo |
| Promotietekst | ¡Explora diez mundos con Dino! Lee las agujas, pon los relojes en hora y descubre qué hora es en otras ciudades. |
| Versietekst | ¡Dino ya habla español de España! Practica con fichas de palabras y descubre los husos horarios desde Madrid. |

**Beschrijving**

Aprende a leer la hora con Dino en 100 niveles repartidos por 10 mundos. Lee relojes de agujas y digitales, ponlos en hora y une fichas para decir la hora con palabras.

Calcula cuánto tiempo ha pasado, averigua cuándo llega un tren o un avión y descubre qué hora es en otras ciudades partiendo de Madrid.

Elige qué quieres practicar, mira un ejemplo y juega a tu ritmo. Personaliza a tu Dino y tus relojes con tus colores favoritos.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Aprende a leer las agujas |
| Woordkaarten | Forma la hora con fichas |
| Klok instellen | Pon el reloj en hora |
| Wereldkaart | Explora 10 mundos con Dino |
| Oefenmenu | Practica a tu ritmo |
| Tijdzonekaart | Descubre la hora en otras ciudades |

De naam telt 15 tekens, de ondertitel 22 en de zoekwoorden 79 UTF-8-bytes. De conceptteksten voor 16 Game Center-achievements en 25 ranglijsten staan bij hun bestaande ID’s. De app opent voorlopig de Engelstalige contact- en privacypagina’s. Beide URL’s gaven HTTP 200. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Ondersteuning](https://www.hakketjak.com/dino-time/contact/#en) · [Privacyverklaring](https://www.hakketjak.com/dino-time/privacy/#en) · [Apple over veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- `Tools/test-dino.sh --spanish-localization` slaagde met 12.957 controles. De tests doorlopen alle 1.440 kloktijden, de twintig vraagtypen met alle zes tijdsoorten, de stemkeuze en vertrek uit Madrid in alle twaalf maanden.
- De volledige kernsuite slaagde met 2.610.797 controles.
- Xcode bouwde de app voor iOS 27. De appbundel bevat alle 584 spelteksten en drie systeemteksten. De waarden komen overeen met de catalogi en de formaatargumenten komen overeen met de Engelse basis.
- Op iPhone 18 Pro en iPad Pro 13-inch (M5) slaagden de UI-tests voor de eerste start, taalwissel, bewaarde voorkeur en terugkeer naar de systeemtaal. Ook de woordkaarten met goede en foute feedback in 12-uursstand, de volledige 24-uurslezing en de tijdzonekaart vanuit Madrid in portret en landscape slaagden.
- De stem Mónica (`es-ES`) genereerde audio voor een voorbeeldvraag op beide simulators.

Voor de release staan beoordeling door een moedertaalspreker uit Spanje, uitspraak op een fysiek toestel, VoiceOver, grote tekst, een upgrade met bestaande voortgang en definitieve App Store-screenshots open. Laat de reviewer vooral de formuleringen rond :31, 00:05 en het middaguur beoordelen. De Spaanse webteksten voor ondersteuning en privacy staan ook open.
