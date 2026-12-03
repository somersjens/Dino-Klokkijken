# Catalaans

De taalkiezer toont **Català**. De appbundel, bewaarde taalkeuze en App Store-pagina gebruiken `ca`. De klok, datums en voorkeursstem gebruiken `ca-ES`. De app heet **L’hora amb el Dino**. Als er geen Catalaanse stem beschikbaar is, blijft de geschreven vraag zichtbaar. De contact- en privacyknoppen openen de Engelse webteksten. Beide links gaven HTTP 200. [Apple over App Store-codes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Apple over taalondersteuning](https://www.apple.com/ios/feature-availability/) · [Contact](https://www.hakketjak.com/dino-time/contact/#en) · [Privacy](https://www.hakketjak.com/dino-time/privacy/#en)

## Lesprofiel

De wijzerles volgt het *sistema de campanar*, gangbaar in onder meer centraal Catalonië. Tot :14 noemt het kind het huidige uur met *en punt* of de verstreken minuten. Vanaf :15 telt het kind volledige kwartieren en eventuele extra minuten, gevolgd door het volgende uur. De uitleg markeert het uur dat in de zin voorkomt en tekent de verstreken minuten vanaf :00. De digitale oefening leest het uur en de minuten als getallen. [Optimot over regionale kloklezingen](https://aplicacions.llengua.gencat.cat/llc/AppJava/index.html?action=Principal&clickLink=detall&database=FITXES_PUB&idFont=15472&idHit=15472) · [Lesmateriaal van Escola Els Planells](https://agora.xtec.cat/escolaelsplanells/wp-content/uploads/usu303/2020/04/Rellotge.pdf) · [Gramàtica de la llengua catalana, §31.2.5](https://llengua.gencat.cat/web/.content/documents/altres/arxius/20160929_GIEC.pdf)

Bij 07:35 kiest het kind **dos quarts** + **i cinc minuts** + **de vuit**. De rij voor extra minuten verschijnt alleen als er minuten overblijven na het laatste kwartier. Het voorzetsel staat bij het uurkaartje, zodat vormen zoals *d’una* en *d’onze* intact blijven. De opdracht vraagt vanaf :15 expliciet om kwartieren. In het dagelijks taalgebruik kunnen onder meer *les set i mitja*, *les vuit menys quart* en een digitale lezing dezelfde tijden aangeven. Ook halve kwartieren komen voor. Het spel biedt kaartjes met hele minuten aan en controleert één samenstelling per vraag.

| Tijd | Wijzerlezing | Genoemd uur | Boog |
| --- | --- | --- | --- |
| 07:00 | les set en punt | 7 | :00 |
| 07:01 | les set i un minut | 7 | :00 → :01 |
| 07:05 | les set i cinc minuts | 7 | :00 → :05 |
| 07:14 | les set i catorze minuts | 7 | :00 → :14 |
| 07:15 | un quart de vuit | 8 | :00 → :15 |
| 07:16 | un quart i un minut de vuit | 8 | :00 → :16 |
| 07:20 | un quart i cinc minuts de vuit | 8 | :00 → :20 |
| 07:25 | un quart i deu minuts de vuit | 8 | :00 → :25 |
| 07:29 | un quart i catorze minuts de vuit | 8 | :00 → :29 |
| 07:30 | dos quarts de vuit | 8 | :00 → :30 |
| 07:31 | dos quarts i un minut de vuit | 8 | :00 → :31 |
| 07:35 | dos quarts i cinc minuts de vuit | 8 | :00 → :35 |
| 07:40 | dos quarts i deu minuts de vuit | 8 | :00 → :40 |
| 07:44 | dos quarts i catorze minuts de vuit | 8 | :00 → :44 |
| 07:45 | tres quarts de vuit | 8 | :00 → :45 |
| 07:46 | tres quarts i un minut de vuit | 8 | :00 → :46 |
| 07:55 | tres quarts i deu minuts de vuit | 8 | :00 → :55 |
| 07:59 | tres quarts i catorze minuts de vuit | 8 | :00 → :59 |
| 08:00 | les vuit en punt | 8 | :00 |

De digitale klok gebruikt 0–9, een dubbele punt en een voorloopnul bij de minuten. Het uur toont geen voorloopnul, zoals bij `0:05` en `7:05`. In de 12-uursstand volgen *a. m.* en *p. m.* op de cijfers. In de aparte 24-uursles noemt het kind het volledige uur. De vier dagdelen zijn de instelbare categorieën van het spel. In dagelijks gebruik zijn ook *mitjanit*, *migdia* en *nit* gangbaar. De 24-uurslezing gebruikt vrouwelijke telwoorden bij uren (*vint-i-dues hores*) en mannelijke bij minuten (*vint-i-un minuts*). [Unicode CLDR voor Catalaans](https://unicode.org/cldr/charts/49/summary/ca.html)

| Tijd | Gesproken 24-uurslezing | Standaard dagdeel |
| --- | --- | --- |
| 00:00 | les zero hores | matinada |
| 00:05 | les zero hores i cinc minuts | matinada |
| 12:00 | les dotze hores | tarda |
| 12:05 | les dotze hores i cinc minuts | tarda |
| 17:05 | les disset hores i cinc minuts | tarda |
| 23:59 | les vint-i-tres hores i cinquanta-nou minuts | vespre |

Een duur van 61 minuten heet *una hora i un minut*. Verkorte eenheden zijn `h` en `min`, met vaste spaties. Bij een verschil van een halfuur verschijnt `0,5 h`. Tien minuten na 23:55 is 00:05 van de volgende dag. Tien minuten vóór 00:05 is 23:55 van de vorige dag.

De tijdzoneles vertrekt uit **Barcelona** (`Europe/Madrid`). Londen ligt één uur achter, Athene één uur voor. Nova Delhi ligt op de geteste januaridatum vier en een half uur voor en op de julidatum drie en een half uur voor. De bestemming hangt af van de datum en de tijdsoort.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | L’hora amb el Dino |
| Ondertitel | Aprèn a llegir el rellotge |
| Zoekwoorden | busques,minuts,quarts,matemàtiques,escola,pràctica,digital,fusos |
| Promotietekst | Explora deu mons amb el Dino! Llegeix les busques, posa els rellotges a l’hora i descobreix quina hora és en altres ciutats. |
| Versietekst | Juga en català! Forma hores com «dos quarts de vuit» i descobreix els fusos horaris des de Barcelona. |

**Beschrijving**

Aprèn a llegir el rellotge amb el Dino en 100 nivells repartits en 10 mons. Llegeix rellotges de busques i digitals, posa’ls a l’hora i combina fitxes per dir l’hora amb paraules.

Calcula quant de temps ha passat, esbrina a quina hora arriba un tren o un avió i descobreix quina hora és en altres ciutats des de Barcelona.

Tria què vols practicar, mira un exemple i juga al teu ritme. Personalitza el Dino i els rellotges amb els teus colors preferits.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Aprèn a llegir les busques |
| Woordkaartjes | Digues l’hora amb fitxes |
| Klok instellen | Posa el rellotge a l’hora |
| Wereldkaart | Explora 10 mons amb el Dino |
| Oefenmenu | Practica al teu ritme |
| Tijdzonekaart | Descobreix l’hora en altres ciutats |

De Game Center-concepten omvatten 16 achievements en 25 ranglijsten. De Catalaanse teksten voor de contact- en privacypagina’s en de definitieve winkelscreenshots staan open. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Veldlimieten van Apple](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- `Tools/test-dino.sh --catalan-localization` slaagde met 4.325 controles. Ze behandelen alle 1.440 wijzertijden, de antwoordcombinaties, de 20 vraagtypen in zes tijdsoorten, beide uurcycli, stemselectie en de tijdzoneles met vaste datums.
- De algemene lokalisatiesuite slaagde met 77.825 controles. De volledige kernsuite slaagde met 2.723.398 controles in een geoptimaliseerde Swift-build.
- Xcode 27 bundelde alle 594 spelteksten en drie systeemteksten. De sterrenteller en teller voor overige vrienden hebben enkelvoud en meervoud.
- De vier UI-tests slaagden op iPhone 18 Pro en iPad Pro 13-inch (M5). Ze behandelen de eerste start, de bewaarde taalkeuze, woordkaartjes met goede en foute feedback, de 24-uursles en de tijdzonekaart in portret en landscape. De woordkaartjes bij 12:59 zijn op beide schermformaten visueel gecontroleerd.
- De stem Montse (`ca-ES`) leverde op de iPhone-simulator audio voor een voorbeeldvraag.

Laat een Catalaanstalige reviewer de overgang van :14 naar :15, de kaartjes met extra minuten en de dagdeelnamen op de ingestelde grenzen beoordelen. Controleer vóór release de uitspraak op een fysiek toestel, VoiceOver, grote tekst en een upgrade met bestaande voortgang.
