# Malayalam-lokalisatie

In de taalkiezer staat **മലയാളം**. De naam onder het appicoon is **ഡിനോയുടെ സമയക്കളി**. De iOS-bundel en opgeslagen taalkeuze gebruiken `ml`. App Store Connect, de klok- en datumnotatie en de stemvoorkeur gebruiken `ml-IN`. De interface leest van links naar rechts. De klok gebruikt de gebruikelijke cijfers 0–9 en accepteert ook invoer met ൦–൯. Bij een geïnstalleerde Malayalam-stem kiest de app bij voorkeur `ml-IN`. De geschreven vraag blijft beschikbaar op apparaten zonder zo’n stem. [Apple over localecodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Unicode CLDR voor Malayalam](https://unicode.org/cldr/charts/50/verify/dates/ml.html) · [Apple over stemmen op iPhone en iPad](https://support.apple.com/en-in/111798)

## Kloktaal

Het rekenboek van SCERT Kerala leert kinderen eerst het uur af te lezen en dan het aantal minuten dat verstreken is. De app gebruikt daarvoor *മണി കഴിഞ്ഞ്* op het uurkaartje, gevolgd door het minutenkaartje. Bij :15 en :30 staat de vaste vorm op één kaartje, zoals *ഏഴേകാൽ* en *ഏഴര*. Vanaf :45 kiest het kind het volgende uur met *മണിയാകാൻ* en het kaartje voor de resterende tijd met *ബാക്കി*. De wijzerhint wijst vóór :45 naar het huidige uur en telt vanaf :45 terug vanaf het volgende uur. [SCERT Kerala, Mathematics Class IV, hoofdstuk over tijd](https://scert.kerala.gov.in/wp-content/uploads/2018/04/4_m_maths_part1.pdf#page=26)

| Tijd | Woordkaartjes | Uur in de hint |
| --- | --- | --- |
| 07:00 | ഏഴ് മണി | 7 |
| 07:01 | ഏഴ് മണി കഴിഞ്ഞ് ഒരു മിനിറ്റ് | 7 |
| 07:05 | ഏഴ് മണി കഴിഞ്ഞ് അഞ്ച് മിനിറ്റ് | 7 |
| 07:14 | ഏഴ് മണി കഴിഞ്ഞ് പതിനാല് മിനിറ്റ് | 7 |
| 07:15 | ഏഴേകാൽ | 7 |
| 07:16 | ഏഴ് മണി കഴിഞ്ഞ് പതിനാറ് മിനിറ്റ് | 7 |
| 07:20 | ഏഴ് മണി കഴിഞ്ഞ് ഇരുപത് മിനിറ്റ് | 7 |
| 07:25 | ഏഴ് മണി കഴിഞ്ഞ് ഇരുപത്തഞ്ച് മിനിറ്റ് | 7 |
| 07:29 | ഏഴ് മണി കഴിഞ്ഞ് ഇരുപത്തൊമ്പത് മിനിറ്റ് | 7 |
| 07:30 | ഏഴര | 7 |
| 07:31 | ഏഴ് മണി കഴിഞ്ഞ് മുപ്പത്തൊന്ന് മിനിറ്റ് | 7 |
| 07:35 | ഏഴ് മണി കഴിഞ്ഞ് മുപ്പത്തഞ്ച് മിനിറ്റ് | 7 |
| 07:40 | ഏഴ് മണി കഴിഞ്ഞ് നാൽപ്പത് മിനിറ്റ് | 7 |
| 07:44 | ഏഴ് മണി കഴിഞ്ഞ് നാൽപ്പത്തിനാല് മിനിറ്റ് | 7 |
| 07:45 | എട്ട് മണിയാകാൻ കാൽ മണിക്കൂർ ബാക്കി | 8 |
| 07:46 | എട്ട് മണിയാകാൻ പതിനാല് മിനിറ്റ് ബാക്കി | 8 |
| 07:55 | എട്ട് മണിയാകാൻ അഞ്ച് മിനിറ്റ് ബാക്കി | 8 |
| 07:59 | എട്ട് മണിയാകാൻ ഒരു മിനിറ്റ് ബാക്കി | 8 |
| 08:00 | എട്ട് മണി | 8 |

De kaarten geven per oefening één formulering. Uitgeschreven lezingen zoals *ഏഴ് മണി കഴിഞ്ഞ് പതിനഞ്ച് മിനിറ്റ്* en *ഏഴ് മണി കഴിഞ്ഞ് നാൽപ്പത്തഞ്ച് മിനിറ്റ്* horen bij dezelfde kloktijden in de 24-uursles. De klok toont bijvoorbeeld `5:05 PM` in 12-uursnotatie en `17:05` in 24-uursnotatie. De 24-uursles leest het volledige uur, zoals *പതിനേഴ് മണി കഴിഞ്ഞ് അഞ്ച് മിനിറ്റ്*. Bij 00:00 hoort *അർധരാത്രി* en bij 12:00 *ഉച്ചയ്ക്ക് പന്ത്രണ്ട് മണി*. In uitgeschreven tijden zoals 00:05 (*അർധരാത്രി കഴിഞ്ഞ് അഞ്ച് മിനിറ്റ്*) en 12:05 (*ഉച്ചയ്ക്ക് പന്ത്രണ്ട് മണി കഴിഞ്ഞ് അഞ്ച് മിനിറ്റ്*) komen de verstreken minuten daarna. De ingestelde dagdelen *രാത്രി*, *രാവിലെ*, *ഉച്ചയ്ക്കുശേഷം* en *വൈകുന്നേരം* staan vóór de tijd. De spelinstellingen bepalen de grenzen in de dagdeeloefening. [SCERT Kerala over AM/PM en de 24-uursklok](https://scert.kerala.gov.in/wp-content/uploads/2018/04/4_m_maths_part1.pdf#page=30) · [Unicode CLDR voor datums en tijden](https://unicode.org/cldr/charts/50/verify/dates/ml.html)

Een tijdstip gebruikt *മണി*. Een duur gebruikt *മണിക്കൂർ* en *മിനിറ്റ്*, met `മ.` en `മി.` op kleine labels. Bij een exact enkelvoud gebruikt de zin *ഒരു*. Bij nummertellers kunnen de vormen voor één en meerdere verschillen, bijvoorbeeld *1 നക്ഷത്രം* en *2 നക്ഷത്രങ്ങൾ*. De tijdzoneles vertrekt uit Thiruvananthapuram (തിരുവനന്തപുരം), de hoofdstad van Kerala, in `Asia/Kolkata`. Kabul ligt één uur achter en Dhaka een half uur voor. New Delhi gebruikt dezelfde tijd. [Unicode CLDR voor meervouden](https://unicode.org/cldr/charts/latest/supplemental/language_plural_rules.html#ml) · [Overheid van Kerala over Thiruvananthapuram](https://www.ecostat.kerala.gov.in/page/Thiruvananthapuram)

De kaartcatalogus gebruikt *ഭുവനേശ്വർ* voor Bhubaneswar. [SCERT Kerala, politieke kaart van India](https://scert.kerala.gov.in/wp-content/uploads/2018/04/4_m_environment_part2.pdf#page=34)

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | ഡിനോയുടെ സമയക്കളി |
| Ondertitel | സമയം നോക്കാൻ പഠിക്കൂ |
| Zoekwoorden | ക്ലോക്ക്,ഗണിതം,ഡൈനോസർ,മിനിറ്റ് |
| Promotietekst | ഡിനോയ്‌ക്കൊപ്പം 10 ലോകങ്ങൾ കണ്ടെത്തൂ! ക്ലോക്കിലെ സൂചികൾ വായിക്കൂ, കാർഡുകൾ ചേർത്ത് സമയം പറയൂ, മറ്റു പട്ടണങ്ങളിലെ സമയവും കണ്ടെത്തൂ. |
| Versietekst | ഇനി മലയാളത്തിലും കളിക്കാം! ഏഴേകാൽ, ഏഴര പോലുള്ള സമയങ്ങൾ പഠിക്കൂ. തിരുവനന്തപുരത്തു നിന്ന് സമയമേഖലകൾ തേടി യാത്ര തുടങ്ങൂ. |

**Beschrijving**

ഡിനോയ്‌ക്കൊപ്പം സമയം നോക്കാൻ പഠിക്കൂ. 10 ലോകങ്ങളിലായി 100 ലെവലുകൾ നിന്നെ കാത്തിരിക്കുന്നു. സൂചികളുള്ള ക്ലോക്കിലും ഡിജിറ്റൽ ക്ലോക്കിലും സമയം നോക്കൂ. സൂചികൾ തിരിച്ച് സമയം ക്രമീകരിക്കൂ. കാർഡുകൾ ചേർത്ത് സമയം വാക്കുകളിൽ പറയൂ.

തീവണ്ടിയോ വിമാനമോ എപ്പോൾ എത്തുമെന്ന് കണക്കാക്കൂ. തിരുവനന്തപുരത്തു നിന്ന് യാത്ര തുടങ്ങി, ഒരേ നിമിഷം പല പട്ടണങ്ങളിലെ ക്ലോക്കുകൾ എന്തു കാണിക്കുന്നെന്ന് കണ്ടെത്തൂ.

നിനക്കിഷ്ടമുള്ള വേഗത്തിൽ പരിശീലിക്കൂ. സഹായം വേണമെങ്കിൽ ഉദാഹരണം നോക്കൂ. നിന്റെ ഡിനോയെയും ക്ലോക്കുകളെയും ഇഷ്ടനിറങ്ങളിൽ അലങ്കരിക്കൂ.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | സൂചികൾ നോക്കി സമയം പറയൂ |
| Woordkaartjes | വാക്കുകൾ ചേർത്ത് സമയം പറയൂ |
| Klok instellen | സൂചികൾ തിരിച്ച് സമയം ക്രമീകരിക്കൂ |
| Wereldkaart | ഡിനോയ്‌ക്കൊപ്പം 10 ലോകങ്ങൾ കണ്ടെത്തൂ |
| Oefenmenu | നിനക്കിഷ്ടമുള്ള വേഗത്തിൽ പരിശീലിക്കൂ |
| Tijdzonekaart | മറ്റു പട്ടണങ്ങളിലെ സമയം കണ്ടെത്തൂ |

De Game Center-concepten dekken 16 prestaties en 25 ranglijsten. De beheerder controleert de weergave en beschikbaarheid van `ml-IN` in App Store Connect. Definitieve screenshots en Malayalam-versies van de externe contact- en privacypagina staan open. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [App Store-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- Xcode compileert 607 Malayalam-spelteksten, waaronder twee labels met enkelvoud en meervoud, en drie iOS-systeemteksten. Deze herziening wijzigt of voegt 59 spelteksten toe en werkt de iOS-melding voor toegang tot Game Center-vrienden bij. De invulargumenten komen overeen met de Engelse bron.
- De gerichte kernsuite slaagt met 12.595 controles, inclusief alle 1.440 tijdstippen, de gegenereerde vraagtypen en tijdzones in januari en juli. De gedeelde lokalisatiesuite slaagt met 163.421 controles.
- De volledige regressiesuite slaagde met 2.927.239 controles. De later toegevoegde naam Bhubaneswar is gecontroleerd met de gerichte kernsuite en de Xcode-cataloguscompiler.
- De iPhone-simulator toont de 24-uursles met Malayalam-antwoordfeedback en de tijdzonekaart voor Thiruvananthapuram in portret en landscape. Op de iPad-simulator is de vraagtekst met een tijd na middernacht en het verkorte label `തുടർച്ച` visueel gecontroleerd in portret.
- De volledige schermtests voor woordkaartjes en het bewaren van de taalkeuze staan open. XCTest verloor de toetsenbordfocus bij het zoeken naar een taal en bleef in de herhaling wachten op de simulator.

## Taalreview

Laat een moedertaalspreker uit Kerala de samenstellingen voor kwartieren en halve uren, de precieze telwoorden, de dagdelen en de ouderteksten beoordelen. Vraag specifiek of de klas bij 07:45 ook *ഏഴേമുക്കാൽ* gebruikt en of dat als extra leesvoorbeeld past. Apple vermeldt Malayalam voor VoiceOver, Live Speech en Read & Speak op iOS 27. Controleer op een fysiek toestel welke stemmen de app krijgt en hoe ze de kaartjes en vragen uitspreken. [Apple over de beschikbaarheid van toegankelijkheidsfuncties](https://www.apple.com/ios/feature-availability/#accessibility)
