# Spaans (Mexico)

De taalkiezer toont **Español (México)**. De app bewaart `es-MX` en gebruikt dezelfde code voor de appbundel, winkelpagina, kloknotatie, atlasdatum en voorkeursstem. Ontbrekende spelteksten vallen terug op `es` en daarna `en`. De voorleesfunctie kiest bij afwezigheid van een Mexicaanse stem een andere Spaanstalige stem. Zonder Spaanstalige stem blijft de geschreven vraag beschikbaar. [Apple over winkelcodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Apple over voorleesstemmen](https://developer.apple.com/documentation/avfaudio/avspeechsynthesisvoice/language)

## Klokkijkles

Vóór en op het halve uur begint de leerling met het huidige uur. Vanaf :31 telt de leerling hoeveel minuten nog ontbreken tot het volgende uur. De minutenkaart komt dan vóór de urenkaart, zoals in *cuarto para las ocho*. De pijl loopt naar de 12 en de uitleg noemt hetzelfde uur als de kaart. De Mexicaanse SEP gebruikt in haar basisschoolmateriaal zowel deze spreekvorm als de volledige vorm met uren en minuten. In de woordkaartopgave oefent de leerling de getoonde constructie. Bij het kiezen of instellen van een klok gaat het om het tijdstip. Zo verwijzen *cuarto para las ocho*, *las siete y cuarenta y cinco* en *las ocho menos cuarto* allemaal naar 07:45. [Nueva Escuela Mexicana over kloklezen](https://nuevaescuelamexicana.sep.gob.mx/contenido/coleccion/como-medimos-el-tiempo-2/) · [Nueva Escuela Mexicana over terugtellen](https://nuevaescuelamexicana.sep.gob.mx/contenido/coleccion/el-tiempo-y-sus-problemas-4/) · [RAE en ASALE over tijd uitspreken](https://www.rae.es/dpd/hora)

Rekenvragen gebruiken *El reloj marca…* bij het tonen van de begintijd. Die zin past bij zowel *la una* als *las dos*, ook als er minuten bij komen. [RAE en ASALE over de tijd zeggen](https://www.rae.es/dpd/hora)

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
| 07:31 | veintinueve para las ocho | 8, 31 → 00 |
| 07:35 | veinticinco para las ocho | 8, 35 → 00 |
| 07:40 | veinte para las ocho | 8, 40 → 00 |
| 07:44 | dieciséis para las ocho | 8, 44 → 00 |
| 07:45 | cuarto para las ocho | 8, 45 → 00 |
| 07:46 | catorce para las ocho | 8, 46 → 00 |
| 07:55 | cinco para las ocho | 8, 55 → 00 |
| 07:59 | un minuto para las ocho | 8, 59 → 00 |
| 08:00 | las ocho en punto | 8, op 00 |

De digitale klok gebruikt cijfers 0–9, een dubbele punt en twee cijfers voor de minuten. De 12-uursstand zet *a. m.* of *p. m.* achter de cijfers. De 24-uursstand toont bijvoorbeeld `0:05` en `17:05`, en in de bijbehorende oefening worden uren en minuten volledig uitgesproken. De standaarddagdelen zijn *madrugada* (00:00–05:59), *mañana* (06:00–11:59), *tarde* (12:00–17:59) en *noche* (18:00–23:59). De grenzen zijn aanpasbaar in **Configuración**. Een gesprek over 12:05 kan *las doce y cinco del mediodía* gebruiken. [Unicode CLDR over tijdpatronen](https://unicode.org/reports/tr35/tr35-dates.html) · [Nueva Escuela Mexicana over de 12- en 24-uursklok](https://nuevaescuelamexicana.sep.gob.mx/contenido/coleccion/4544/)

| Tijdstip | Gesproken 24-uurslezing | Standaard dagdeel |
| --- | --- | --- |
| 00:00 | las cero horas | madrugada |
| 00:05 | las cero horas con cinco minutos | madrugada |
| 12:00 | las doce horas | tarde |
| 12:05 | las doce horas con cinco minutos | tarde |
| 17:05 | las diecisiete horas con cinco minutos | tarde |
| 23:59 | las veintitrés horas con cincuenta y nueve minutos | noche |

Duur gebruikt `h` en `min` met vaste spaties. Een halfuur in het tijdzoneverschil verschijnt als `0.5 h`. De gesproken duur van 61 minuten is *una hora y un minuto*. Tien minuten na 23:55 is het 00:05 van de volgende dag. Tien minuten vóór 00:05 is het 23:55 van de vorige dag.

De tijdzoneles vertrekt uit **Ciudad de México** (`America/Mexico_City`, UTC−6). Cancún ligt één uur voor en Hermosillo één uur achter. Tijuana ligt in januari twee uur achter en in juli één uur. New Delhi ligt het hele jaar elf en een half uur voor en kan op een passend minutenrooster worden gekozen. [Mexicaanse tijdzonewet](https://dof.gob.mx/nota_detalle.php?codigo=5670045&fecha=28/10/2022)

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dino y el reloj |
| Ondertitel | Aprende a leer la hora |
| Zoekwoorden | horas,minutos,manecillas,digital,análogo,primaria,matemáticas,ejercicios,tiempo |
| Promotietekst | ¡Explora diez mundos con Dino! Lee las manecillas, ajusta los relojes y descubre la hora en otras ciudades. |
| Versietekst | ¡Dino ya habla español de México! Arma frases como «cuarto para las ocho» y explora los husos horarios desde Ciudad de México. |

**Beschrijving**

Aprende a leer la hora con Dino en 100 niveles repartidos en 10 mundos. Lee relojes de manecillas y digitales, ajústalos y usa fichas para decir la hora con palabras.

Calcula cuánto tiempo pasó, averigua a qué hora llega un tren o un avión y descubre qué hora es en otras ciudades desde Ciudad de México.

Escoge qué quieres practicar, mira un ejemplo y juega a tu ritmo. Personaliza a tu Dino y tus relojes con tus colores favoritos.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Aprende a leer las manecillas |
| Woordkaarten | Arma la hora con fichas |
| Klok instellen | Ajusta tus relojes |
| Wereldkaart | Explora 10 mundos con Dino |
| Oefenmenu | Practica a tu ritmo |
| Tijdzonekaart | Descubre la hora en otras ciudades |

De conceptteksten voor 16 achievements en 25 ranglijsten staan bij hun bestaande Game Center-ID’s. De app opent de Engelstalige contact- en privacypagina’s. Beide pagina’s gaven HTTP 200 en bieden Nederlands en Engels. Mexicaans-Spaanse webteksten staan open. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Contact](https://www.hakketjak.com/dino-time/contact/#en) · [Privacy](https://www.hakketjak.com/dino-time/privacy/#en) · [Apple over veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- `Tools/test-dino.sh --mexican-spanish-localization` slaagt met 12.962 controles. Die omvatten alle 1.440 kloktijden, de twintig vraagtypen in alle zes tijdsoorten, de stemkeuze en tijdzonevragen over twaalf maanden.
- De volledige kernsuite slaagde met 2.623.799 controles in een geoptimaliseerde Swift-build.
- Xcode 27 bouwde de app voor iOS 27. De Mexicaanse appbundel bevat 589 spelteksten en drie systeemteksten. Alle waarden komen overeen met de catalogi. De Mexicaanse teksten gebruiken dezelfde formaatargumenten als de gedeelde Spaanse basis.
- Vier schermtests slaagden op zowel iPhone 18 Pro als iPad Pro 13-inch (M5). Ze controleren de eerste start, taalwissel, bewaarde voorkeur en terugkeer naar de systeemtaal, de volgorde en feedback van de woordkaarten, de 24-uurslezing en vertrek uit Mexico-Stad in portret en landscape. De woordkaarten zijn ook visueel gecontroleerd op beide schermformaten.
- De iOS-stem Paulina (`es-MX`) genereerde audio voor een voorbeeldvraag op de simulator.

Laat vóór de release een moedertaalspreker uit Mexico de formuleringen rond :31 en de 24-uurslezing beoordelen. Controle van VoiceOver, grote tekst, uitspraak op een fysiek toestel, een upgrade met bestaande voortgang en definitieve winkelscreenshots staat open.
