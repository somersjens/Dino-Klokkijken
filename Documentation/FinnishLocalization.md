# Fins voor Finland

De taalkeuze toont **Suomi** en de app heet **Dino oppii kellonajat**. De bundel, opgeslagen taalkeuze en productpagina gebruiken `fi`. De klok, datum en voorkeursstem gebruiken `fi-FI`. Bij afwezigheid van een Finse stem blijft de geschreven vraag beschikbaar. [Apple over winkelcodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md)

## Wijzerles

Bij een heel uur kiest het kind het uur. Van :01 tot en met :29 telt de les de verstreken minuten vanaf het huidige uur met *yli*. Bij :30 staat *puoli* vóór het komende uur. Van :31 tot en met :59 telt de les met *vaille* hoeveel minuten er nog tot het volgende uur zijn. Bij :15 en :45 vervangt *varttia* de hoeveelheid minuten. De minuutboog loopt tussen de wijzerstand en het referentiepunt in de tabel. [Opetushallitus over de volgorde van de wijzerles](https://www.oph.fi/fi/oppimateriaali/lukumatka-jatkuu-opettajan-opas/sisallys/13-mita-kello) · [Opetushallitus over mogelijke lezingen](https://www.oph.fi/fi/oppimateriaali/aasta-se-alkaa/aiheet/kello-vaille-ja-yli) · [Onderwijsmateriaal van Aalto](https://openlearning.aalto.fi/pluginfile.php/176272/mod_resource/content/1/Materiaalit_keskiviikko_8.3.2023.pdf#page=17)

| Tijd | Tijd in woorden | Genoemd uur | Minuutboog |
| --- | --- | --- | --- |
| 7.00 | seitsemän | 7 | :00 |
| 7.01 | yksi minuutti yli seitsemän | 7 | :00 → :01 |
| 7.05 | viisi minuuttia yli seitsemän | 7 | :00 → :05 |
| 7.14 | neljätoista minuuttia yli seitsemän | 7 | :00 → :14 |
| 7.15 | varttia yli seitsemän | 7 | :00 → :15 |
| 7.16 | kuusitoista minuuttia yli seitsemän | 7 | :00 → :16 |
| 7.20 | kaksikymmentä minuuttia yli seitsemän | 7 | :00 → :20 |
| 7.25 | kaksikymmentäviisi minuuttia yli seitsemän | 7 | :00 → :25 |
| 7.29 | kaksikymmentäyhdeksän minuuttia yli seitsemän | 7 | :00 → :29 |
| 7.30 | puoli kahdeksan | 8 | :30 |
| 7.31 | kaksikymmentäyhdeksän minuuttia vaille kahdeksan | 8 | :31 → :00 |
| 7.35 | kaksikymmentäviisi minuuttia vaille kahdeksan | 8 | :35 → :00 |
| 7.40 | kaksikymmentä minuuttia vaille kahdeksan | 8 | :40 → :00 |
| 7.44 | kuusitoista minuuttia vaille kahdeksan | 8 | :44 → :00 |
| 7.45 | varttia vaille kahdeksan | 8 | :45 → :00 |
| 7.46 | neljätoista minuuttia vaille kahdeksan | 8 | :46 → :00 |
| 7.55 | viisi minuuttia vaille kahdeksan | 8 | :55 → :00 |
| 7.59 | yksi minuutti vaille kahdeksan | 8 | :59 → :00 |
| 8.00 | kahdeksan | 8 | :00 |

Op hele uren verschijnt alleen het uurkaartje. Bij :30 verschijnen *puoli* en het uur. Op de andere minuten kiest het kind minuten, *yli* of *vaille* en het uur. Zo is *varttia yli kahdeksan* 8.15 en *varttia vaille seitsemän* 6.45. De les gebruikt twaalf uurnamen, waaronder *puoli yksi* om 0.30 en *puoli kaksi* om 1.30. De kaartjes oefenen één volledige vorm. Bij een open vraag kunnen kinderen bijvoorbeeld *tasan seitsemän*, *viisi yli seitsemän*, *vartin yli seitsemän* en *vartin vaille kahdeksan* zeggen. Voor een afspraak op een heel of half uur past bijvoorbeeld *seitsemältä* of *puoli kahdeksalta*. Een duur van 61 minuten is *yksi tunti ja yksi minuutti*. Na andere gehele aantallen gebruikt de les *tuntia* en *minuuttia*. Ook sterren en vrienden hebben enkelvoud bij 1 en een partitivus bij andere gehele aantallen. [Opetushallitus over kloktaal in gesprek](https://www.oph.fi/fi/oppimateriaali/paivaa-suomea-aikuisille/opettajan-aineistot/8-ajoissa-paikalla) · [Kielitoimiston ohjepankki over notatie en verbuiging](https://kielitoimistonohjepankki.fi/ohje/ajanilmaukset-kellonajat-merkinta-ja-taivutus/) · [Unicode CLDR-meervouden](https://unicode.org/cldr/charts/50/supplemental/language_plural_rules.html#fi)

## Digitale klok en tijdzones

De digitale 24-uursklok toont `H.mm`, bijvoorbeeld `7.05` en `17.05`. Bij expliciet 12 uur staat `ap.` of `ip.` na de tijd met een smalle vaste spatie, zoals `5.05 ip.` bij 17.05. De digitale les spreekt het volledige uur uit en leest bij :01–:09 ook de nul van de minuten. Een duur staat bijvoorbeeld als `1 h 5 min`. Een halfuurverschil staat op de kaart als `0,5 h`. [Unicode CLDR voor het Fins](https://www.unicode.org/cldr/charts/50/verify/dates/fi.html) · [Kielitoimiston ohjepankki over kloknotatie](https://kielitoimistonohjepankki.fi/ohje/ajanilmaukset-kellonajat-merkinta-ja-taivutus/)

| Digitale tijd | 24-uurslezing | Standaard dagdeel in het spel |
| --- | --- | --- |
| 0.00 | nolla | yö |
| 0.05 | nolla nolla viisi | yö |
| 7.05 | seitsemän nolla viisi | aamu |
| 12.00 | kaksitoista | iltapäivä |
| 12.05 | kaksitoista nolla viisi | iltapäivä |
| 17.05 | seitsemäntoista nolla viisi | iltapäivä |
| 23.59 | kaksikymmentäkolme viisikymmentäyhdeksän | ilta |

De vier instelbare dagdelen in de les hebben grenzen op 0.00, 6.00, 12.00 en 18.00. In gesprek kun je ook *keskiyö*, *aamupäivä* en *keskipäivä* gebruiken. Tien minuten na 23.55 is 0.05 op de volgende dag. Tien minuten vóór 0.05 is 23.55 op de vorige dag.

De tijdzonekaart vertrekt uit **Helsinki** en toont een datum zoals `15. tammikuuta`. Op 15 januari loopt Berlijn één uur achter en Ankara één uur voor. Athene heeft dezelfde tijd. New Delhi loopt op 15 januari 3,5 uur voor en op 15 juli 2,5 uur. Welke steden beschikbaar zijn, hangt af van de datum, tijdsoort en moeilijkheid.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dino oppii kellonajat |
| Ondertitel | Lue kelloa ja laske aikoja |
| Zoekwoorden | viisarit,minuutit,vartti,digikello,matematiikka,koulu,aikavyöhykkeet,oppimispeli |
| Promotietekst | Lähde Dinon kanssa seikkailuun 10 maailmaan! Lue kelloa, kokoa kellonaikoja sanoista ja selvitä, mitä kello on muualla. |
| Versietekst | Nyt myös suomeksi! Muodosta kellonaikoja sanakorteilla ja tutki aikavyöhykkeitä Helsingistä käsin. |

Opettele lukemaan kelloa Dinon kanssa sadalla tasolla kymmenessä maailmassa. Lue viisari- ja digikelloja, aseta viisareita itse ja muodosta kellonaikoja sanakorteilla.

Laske, mihin aikaan juna saapuu tai lentokone laskeutuu. Lähde Helsingistä ja selvitä, miksi eri kaupungeissa kello näyttää eri aikaa.

Valitse harjoiteltavat tehtävät, katso esimerkki ja etene omaan tahtiisi. Valitse myös dinosi ja kellojesi värit.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Lue viisarikelloa |
| Woordkaartjes | Kokoa kellonaika sanoista |
| Klok instellen | Aseta kellonaika itse |
| Wereldkaart | Tutki kymmentä maailmaa |
| Oefenmenu | Harjoittele omaan tahtiisi |
| Tijdzonekaart | Tutki aikavyöhykkeitä |

De Game Center-concepten dekken 16 prestaties en 25 ranglijsten. De app gebruikt de bestaande Engelse contact- en privacybestemmingen. Finse webteksten, controle van de publieke links en definitieve winkelschermafbeeldingen staan open. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Contact](https://www.hakketjak.com/dino-time/contact/#en) · [Privacy](https://www.hakketjak.com/dino-time/privacy/#en) · [App Store-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- De gerichte kernsuite slaagde met 4.288 controles. Ze dekt alle 1.440 wijzertijden, alle twintig vraagtypen in zes tijdsoorten, beide uurcycli en alle tijdzonemoeilijkheden.
- De algemene lokalisatiesuite slaagde met 110.681 controles. De volledige kernsuite slaagde met 2.796.292 controles.
- Xcode 27 bouwde de app en de UI-tests. De 602 spelsleutels en drie systeemteksten in `fi.lproj` komen overeen met de catalogi, inclusief de meervouden voor sterren en vrienden.
- Op de iPhone 18 Pro en iPad Pro 13-inch (M5) slaagden elk vier UI-tests. Ze controleerden eerste start, taalwissel en herstart, goed en fout kiezen met kwartierkaartjes, de expliciete 24-uursles en de tijdzonekaart vanuit Helsinki in portret en landscape. De vraag en alle kaartjes waren zichtbaar op beide portretschermen.
- Satu (`fi-FI`) is beschikbaar op de Mac. De kernsuite controleert de keuze van een Finse stem en de terugval op de geschreven vraag.

## Review voor release

Laat een moedertaalspreker met ervaring in het basisonderwijs de woordkaartjes rond :29–:31, de digitale lezing bij middernacht en de ouderteksten beoordelen. Controleer op een fysiek toestel de uitspraak, VoiceOver, grote tekst en een upgrade met opgeslagen voortgang.
