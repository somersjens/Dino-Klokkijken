# Sloveens voor Slovenië

**Slovenščina** is de naam in de taalkiezer. **Koliko je ura, Dino?** is de naam onder het appicoon. Xcode gebruikt `sl` voor de vertaalbundel. Klok, datum, voorkeursstem en App Store Connect gebruiken `sl-SI`. Voorlezen gebruikt een beschikbare Sloveense Apple-stem, zoals Tina. De app toont de tekst ook op apparaten zonder Sloveense stem. [Apple over winkelcodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md)

## Klokles

Van :01 tot :29 gebruikt de les *čez* met het huidige uur, zoals *petnajst čez eno* voor 01:15. Vanaf :31 gebruikt de les *do* met het volgende uur in de genitief. Bij :30 gebruikt ze *pol* met diezelfde genitief. De kaartjes, tekst en minuutboog volgen dezelfde regel. De les gebruikt bijvoorbeeld *petindvajset čez sedem* bij 07:25. Sloveens lesmateriaal geeft daar ook *pet do pol osmih* als mogelijke uitdrukking. [Centrum voor Sloveens als tweede en vreemde taal, Slovenščina 1+](https://centerslo.si/wp-content/uploads/2021/10/Slovenscina-1-plus_slovnica_notranjost.pdf#page=9) · [Handleiding voor docenten](https://centerslo.si/wp-content/uploads/2016/12/ABC-prirocnik.pdf#page=30)

| Tijd | Wijzerlezing | Referentie voor de minuutboog |
| --- | --- | --- |
| 07:00 | sedem | :00 |
| 07:01 | ena minuta čez sedem | :00 |
| 07:15 | petnajst čez sedem | :00 |
| 07:30 | pol osmih | :30 |
| 07:45 | petnajst do osmih | :00 van het volgende uur |
| 07:59 | ena minuta do osmih | :00 van het volgende uur |
| 23:45 | petnajst do dvanajstih | :00 van het volgende uur |

De digitale 24-uursles leest het volledige uurgetal, bijvoorbeeld *sedemnajst nič pet* voor 17:05 en *triindvajset devetinpetdeset* voor 23:59. De klok toont `HH:mm`. Dagdelen zijn *ponoči*, *zjutraj*, *popoldne* en *zvečer*. De catalogus en de tijdseenheden ondersteunen enkelvoud, tweevoud en de overige Sloveense meervoudsvormen. Zo krijgt 61 minuten de lezing *ena ura in ena minuta*, en 122 minuten *dve uri in dve minuti*. [Unicode CLDR voor Sloveense tijden](https://unicode.org/cldr/charts/42/verify/dates/sl.html) · [Unicode CLDR voor meervoud](https://unicode.org/cldr/charts/40/supplemental/language_plural_rules.html)

Tijdzonevragen vertrekken uit Ljubljana. Op 15 januari is het in New Delhi 4,5 uur later en op 15 juli 3,5 uur later. Londen loopt één uur achter en Athene één uur voor. De app opent de bestaande Engelstalige pagina's voor contact en het volledige privacybeleid.

## Conceptteksten voor de App Store

| Veld | Sloveense tekst |
| --- | --- |
| Naam | Koliko je ura, Dino? |
| Ondertitel | Beri uro in računaj s časom |
| Zoekwoorden | ura,kazalci,minute,čas,matematika,otroci,šola,vaje,časovni pasovi |
| Promotietekst | Podaj se na pustolovščino skozi 10 svetov! Beri ure, sestavljaj čase z besedami in odkrij, koliko je ura v drugih mestih. |
| Versietekst | Zdaj tudi v slovenščini! Sestavi »pol osmih« s karticami in raziskuj časovne pasove iz Ljubljane. |

**Beschrijving**

Z Dinom se nauči gledati na uro na 100 stopnjah v 10 svetovih. Beri ure s kazalci in digitalne ure, sam nastavi uro ter s karticami sestavi, koliko je ura.

Izračunaj, kdaj prispe vlak ali pristane letalo. Odpravi se iz Ljubljane in ugotovi, zakaj ure v različnih mestih kažejo različne čase.

Izberi, kaj želiš vaditi, oglej si primer in igraj v svojem tempu. Svojega Dina in ure pobarvaj z najljubšimi barvami.

| Screenshot | Sloveense tekst |
| --- | --- |
| Wijzerklok | Preberi čas s kazalcev |
| Woordkaartjes | Povej čas z besedami |
| Klok instellen | Nastavi uro |
| Wereldkaart | Razišči 10 svetov |
| Oefenmenu | Vadi v svojem tempu |
| Tijdzonekaart | Odkrij časovne pasove |

De 16 prestaties en 25 ranglijsten hebben Sloveense conceptteksten. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json)

## Verificatie

Xcode compileert 602 spelteksten en drie systeemteksten. De gerichte kernsuite controleert alle 1.440 kloktijden, Sloveense opmaak en de vraagtypen. De schermtests bevestigen de taalkeuze na herstart, de woordkaartjes, de 24-uursles en de tijdzonekaart met Ljubljana in portret en landschap.
