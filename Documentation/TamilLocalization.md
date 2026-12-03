# Tamil-lokalisatie

In de taalkiezer staat **தமிழ்** en onder het appicoon **டினோ நேரம்**. De bundel en opgeslagen keuze gebruiken `ta`. De klok, datum, voorkeur voor voorlezen en App Store-metadata gebruiken `ta-IN`. Deze versie richt zich op Tamil zoals gebruikt in Tamil Nadu. De digitale klok gebruikt de gangbare cijfers 0–9. Numerieke invoer herkent ook ௦–௯. De 12-uursklok volgt de dagdeelmarkering van iOS, terwijl de 24-uursklok tijden als `07:05` en `17:05` weergeeft. [Apple over localecodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Unicode CLDR voor getallen](https://github.com/unicode-org/cldr/blob/main/docs/site/development/development-process/design-proposals/supported-numberingsystems.md) · [Unicode CLDR voor Tamil-tijden](https://unicode.org/cldr/charts/49/verify/dates/ta.html)

## Kloktaal

In de woordkaartjesles bestaat een hele, kwart, halve of driekwart uurstand uit één kaartje. De hint wijst naar het genoemde uur en laat voor de drie breuken ¼, ½ of ¾ zien. Bij losse verstreken minuten volgt het minutenkaartje op het uur. Vanaf :46 noemt het kind het volgende uur en telt het de resterende minuten. De hint loopt dan vanaf de minuutwijzer naar het volgende hele uur. De drempel bij :46 is een leskeuze om de driekwartvorm te oefenen. De 24-uursles gebruikt de uitgeschreven kloktijd, zodat een kind ook vormen als *ஏழு மணி நாற்பத்தைந்து நிமிடம்* leert lezen. [Rekenboek van Tamil Nadu, breuken in tijdsaanduidingen](https://qb365.in/teacher/uploads/1620022078-stateboard_6th_standard_maths_tamil_medium_textbook_term_3-2021.pdf#page=8) · [Rekenboek van Tamil Nadu, tijd in uren en minuten](https://www.studyguideindia.com/ebooks/download/tamilnadu/Std05-mathematics-TM-term1.pdf#page=66)

| Tijd | Woordkaartjes | Uur in de hint |
| --- | --- | --- |
| 07:00 | ஏழு மணி | 7 |
| 07:01 | ஏழு மணி ஒரு நிமிடம் | 7 |
| 07:05 | ஏழு மணி ஐந்து நிமிடம் | 7 |
| 07:14 | ஏழு மணி பதினான்கு நிமிடம் | 7 |
| 07:15 | ஏழேகால் மணி | 7 |
| 07:16 | ஏழு மணி பதினாறு நிமிடம் | 7 |
| 07:20 | ஏழு மணி இருபது நிமிடம் | 7 |
| 07:25 | ஏழு மணி இருபத்தைந்து நிமிடம் | 7 |
| 07:29 | ஏழு மணி இருபத்தொன்பது நிமிடம் | 7 |
| 07:30 | ஏழரை மணி | 7 |
| 07:31 | ஏழு மணி முப்பத்தொன்று நிமிடம் | 7 |
| 07:35 | ஏழு மணி முப்பத்தைந்து நிமிடம் | 7 |
| 07:40 | ஏழு மணி நாற்பது நிமிடம் | 7 |
| 07:44 | ஏழு மணி நாற்பத்து நான்கு நிமிடம் | 7 |
| 07:45 | ஏழே முக்கால் மணி | 7 |
| 07:46 | எட்டு மணியாக இன்னும் பதினான்கு நிமிடம் உள்ளது | 8 |
| 07:55 | எட்டு மணியாக இன்னும் ஐந்து நிமிடம் உள்ளது | 8 |
| 07:59 | எட்டு மணியாக இன்னும் ஒரு நிமிடம் உள்ளது | 8 |
| 08:00 | எட்டு மணி | 8 |

De dagdeelles zet *இரவு*, *காலை*, *பிற்பகல்* en *மாலை* vóór de uitgesproken tijd. De ingestelde spelgrenzen bepalen het goede antwoord. In de 24-uursles wordt 00:00 *நள்ளிரவு*, 12:00 *நண்பகல் பன்னிரண்டு மணி* en 17:05 *பதினேழு மணி ஐந்து நிமிடம்*. Een kloktijd gebruikt *மணி*, een duur kan *மணி நேரம்* gebruiken. De kaart vertrekt vanuit Chennai (சென்னை) in `Asia/Kolkata`. Kabul ligt één uur achter en Dhaka een halfuur voor. [Chennai District over de hoofdstad van Tamil Nadu](https://chennai.nic.in/about-district/district-profile/)

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | டினோ நேரம் |
| Ondertitel | நேரம் பார்க்கக் கற்றுக்கொள் |
| Zoekwoorden | கடிகாரம்,கணிதம்,டினோ,நிமிடம் |
| Versietekst | இப்போது தமிழிலும் விளையாடலாம்! காலும் அரையும் முக்காலும் சொல்லக் கற்றுக்கொள். சென்னையிலிருந்து நேர மண்டலங்களை ஆராய். |

டினோவுடன் நேரம் பார்க்கக் கற்றுக்கொள். 10 உலகங்களில் 100 நிலைகள் காத்திருக்கின்றன. கடிகார முட்களைப் பார்த்து நேரத்தைச் சொல். முட்களை நகர்த்தி நேரத்தை அமை. சொல் அட்டைகளைச் சேர்த்துக் கடிகாரம் காட்டும் நேரத்தைச் சொல்.

ரயிலும் விமானமும் எப்போது வந்தடையும் எனக் கணக்கிடு. சென்னையிலிருந்து பயணத்தைத் தொடங்கி, மற்ற நகரங்களில் என்ன நேரம் எனக் கண்டுபிடி.

உனக்குப் பிடித்த வேகத்தில் பயிற்சி செய். உதவி வேண்டுமா? எடுத்துக்காட்டைப் பார். உன் டினோவையும் கடிகாரங்களையும் பிடித்த வண்ணங்களில் அலங்கரி.

Voor de 25 ranglijsten en 16 achievements staan Tamil-concepten in de bestaande configuratiebestanden. [Ranglijsten](GameCenterLeaderboards.json) · [Achievements](GameCenterAchievements.json)

## Verificatie

- De Xcode-build bundelt 608 Tamil-spelteksten, inclusief twee meervoudsvormen, en drie iOS-systeemteksten.
- `Tools/test-dino.sh --tamil-localization` slaagt met 13.963 controles. Daaronder vallen alle 1.440 tijdstippen, de gegenereerde oefenvragen, antwoordcontrole en tijdzones met winter- en zomerdatums. De volledige kernsuite slaagt met 2.980.436 controles.
- Op de iPhone-simulator zijn de eerste start, taalwissel, opgeslagen taalkeuze en terugkeer naar de systeemtaal getest. De driekwartkaartjes, 24-uursfeedback en tijdzonekaart slagen op iPhone en iPad. De kaart is op beide schermen getest in portret en landschap.

## Taalreview

De app kiest een geïnstalleerde Tamil-stem met voorkeur voor `ta-IN`. De uitspraak, VoiceOver en de woordkeus voor kinderen vragen nog controle met een Tamil-moedertaalspreker en een fysiek toestel. Laat onder meer de kwartierwoorden en de uitleg over resterende minuten beoordelen. De links naar de externe privacy- en contactpagina’s verwijzen naar de Engelse sectie. [Apple over Tamil voor VoiceOver en voorleesfuncties](https://www.apple.com/ios/feature-availability/#accessibility)
