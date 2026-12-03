# Gujarati-lokalisatie

De app heet **ડિનોની ઘડિયાળ** op het iOS-beginscherm. In de taalkiezer staat **ગુજરાતી**. De bundel gebruikt `gu`. App Store Connect en de voorkeursstem gebruiken `gu-IN`. De klok en atlas vragen met `gu_IN@numbers=gujr` expliciet om Gujarati-cijfers. De stemkiezer zoekt naar een passende Gujarati-stem. Als die ontbreekt, blijft de vraag op het scherm beschikbaar. De externe privacy- en contactpagina’s openen in het Engels. [Apple over metadatacodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Unicode CLDR over Gujarati-cijfers](https://unicode.org/cldr/charts/50/verify/numbers/gu.html)

## Kloktaal

De woordkaartjes gebruiken de formulering uit het Gujarati-rekenonderwijs. Op het volle uur, op :15 en op :30 noemt de les het huidige uur. Op :45 noemt ze het volgende uur en toont de wijzerhint de vijftien resterende minuten. In de overige opgaven noemt ze het huidige uur en het aantal verstreken minuten. Zo krijgt elk tijdstip één antwoord voor de kaartjes. In vrij taalgebruik komt de formulering met verstreken minuten ook voor op kwartieren. [NCERT over kwart over](https://www.ncert.nic.in/cncl/resources/primers/from_states/gujarat/gujarati/ujaas/Primar_3.pdf#page=43) · [Balbharati over kwartieren en halve uren](https://books.ebalbharati.in/pdfs/405020004.pdf#page=54)

| Tijd | Woordkaartjes |
| --- | --- |
| ૦૭:૦૦ | સાત વાગ્યા |
| ૦૭:૦૫ | સાત વાગીને પાંચ મિનિટ |
| ૦૭:૧૫ | સવા સાત વાગ્યા |
| ૦૭:૩૦ | સાડા સાત વાગ્યા |
| ૦૭:૪૫ | પોણા આઠ વાગ્યા |
| ૦૭:૫૫ | સાત વાગીને પંચાવન મિનિટ |
| ૦૧:૩૦ | દોઢ વાગ્યો |
| ૦૨:૩૦ | અઢી વાગ્યા |

De digitale les leest het volledige uur, bijvoorbeeld *સત્તર વાગીને પાંચ મિનિટ* voor `૧૭:૦૫`. Voor een duur van één uur en vijf minuten gebruikt de app `૧ કલાક ૫ મિનિટ`. Bij dagdelen gelden de grenzen uit de spelinstellingen. De tijdzonekaart vertrekt uit New Delhi (`Asia/Kolkata`). In oefeningen met halve uren kan Dhaka verschijnen, waar het dertig minuten later is.

## Conceptteksten voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | ડિનોની ઘડિયાળ |
| Ondertitel | સમય વાંચતાં શીખો |
| Zoekwoorden | સમય,કાંટા,કલાક,મિનિટ,ગણિત,બાળકો |
| Promotietekst | ડિનો સાથે ૧૦ દુનિયા શોધો! ઘડિયાળના કાંટા વાંચો, સમય શબ્દોમાં કહો અને બીજા શહેરમાં કેટલા વાગ્યા છે તે શોધો. |
| Versietekst | હવે ગુજરાતીમાં રમો! ઘડિયાળ વાંચો, શબ્દો ગોઠવીને સમય કહો અને નવી દિલ્હીથી સમયક્ષેત્રોની સફરે નીકળો. |

### Beschrijving

ડિનો સાથે ઘડિયાળ વાંચતાં શીખો. ૧૦ દુનિયામાં ૧૦૦ સ્તર છે. કાંટાવાળી અને ડિજિટલ ઘડિયાળો વાંચો, કાંટા ફેરવીને સમય ગોઠવો અને શબ્દોનાં કાર્ડ ગોઠવીને કહો કે કેટલા વાગ્યા છે.

ટ્રેન કે વિમાન કેટલા વાગ્યે પહોંચશે તેની ગણતરી કરો. નવી દિલ્હીથી સફર શરૂ કરો અને જુઓ કે એક જ સમયે જુદાં શહેરોની ઘડિયાળોમાં જુદો સમય કેમ દેખાય છે.

મનપસંદ સવાલો પસંદ કરો, ઉદાહરણો જુઓ અને તમારી ગતિએ અભ્યાસ કરો. ડિનો અને ઘડિયાળોને તમારા મનપસંદ રંગોથી સજાવો.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | કાંટા જોઈને સમય વાંચો |
| Woordkaartjes | શબ્દો ગોઠવીને સમય કહો |
| Klok instellen | ઘડિયાળમાં સમય ગોઠવો |
| Wereldkaart | ૧૦ દુનિયા શોધો |
| Oefenmenu | તમારી ગતિએ અભ્યાસ કરો |
| Tijdzonekaart | બીજા શહેરમાં કેટલા વાગ્યા છે? |

De Game Center-concepten dekken 16 prestaties en 25 ranglijsten. Gelokaliseerde winkelbeelden en verificatie van de live ondersteunings- en privacylinks staan open. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Apple over winkelvelden](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Controles

- Xcode compileert 606 spelsleutels en drie iOS-systeemteksten voor `gu.lproj`. De invulvelden komen in type en positie overeen met de brontekst.
- De Gujarati-suite slaagt met 1.305 controles en de gedeelde lokalisatiesuite met 156.293. Ze toetsen onder meer woordkaartjes, kloknotatie, taalherkenning en tijdzones.
- Xcode bouwt de app en de testbundel. CoreSimulator liep vast bij de installatie op iOS 27 en bij het opstarten op iOS 26.5. De vier Gujarati-schermtests blijven open.
- Taalreview door een Gujarati-moedertaalspreker en uitspraakcontrole op een fysiek toestel staan open.
