# Marathi-lokalisatie

De taalkiezer toont **मराठी**. Onder het appicoon staat **डिनोचे घड्याळ**. De bundel gebruikt `mr` en de voorkeursstem en App Store Connect gebruiken `mr-IN`. De klok, datum en interface gebruiken expliciet Devanagari-cijfers. De externe contact- en privacypagina’s openen in het Engels. [Apple-lokalecodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Unicode CLDR voor Marathi](https://unicode.org/cldr/charts/49/summary/mr.html)

## Kloktaal

Bij gewone minuten zegt het kind het huidige uur met *वाजून* gevolgd door het aantal minuten. Op :15 kiest het kind een kaartje met *सव्वा* en het huidige uur, op :30 met *साडे* of de vaste vormen *दीड* en *अडीच*. Op :45 staat *पावणे* bij het volgende uur en telt de hint vijftien minuten terug. Voor kwart voor één gebruikt het spel de schoolvorm *पाऊण वाजला*. Op alle andere minuten toont de hint de verstreken minuten sinds het huidige hele uur. Een exacte lezing zoals *सात वाजून पंचेचाळीस मिनिटे* hoort bij de digitale klok. De woordkaartjes oefenen de vaste klokvorm op kwartieren en halve uren. [Rekenboek van Balbharati](https://ebooks.ebalbharati.in/pdfs/401020004.pdf#page=54) · [Rekenles over kloklezen en tijdsduur](https://maa.ac.in/documents/bridgecourse22_23/mar/maths/Std5thMathsBridgeCourse.pdf#page=38)

| Klok | Woordkaartjes | Uur in de hint |
| --- | --- | --- |
| ०७:०० | सात वाजले | ७ |
| ०७:०१ | सात वाजून एक मिनिट | ७ |
| ०७:०५ | सात वाजून पाच मिनिटे | ७ |
| ०७:१४ | सात वाजून चौदा मिनिटे | ७ |
| ०७:१५ | सव्वा सात वाजले | ७ |
| ०७:१६ | सात वाजून सोळा मिनिटे | ७ |
| ०७:२० | सात वाजून वीस मिनिटे | ७ |
| ०७:२५ | सात वाजून पंचवीस मिनिटे | ७ |
| ०७:२९ | सात वाजून एकोणतीस मिनिटे | ७ |
| ०७:३० | साडे सात वाजले | ७ |
| ०७:३१ | सात वाजून एकतीस मिनिटे | ७ |
| ०७:३५ | सात वाजून पस्तीस मिनिटे | ७ |
| ०७:४० | सात वाजून चाळीस मिनिटे | ७ |
| ०७:४४ | सात वाजून चव्वेचाळीस मिनिटे | ७ |
| ०७:४५ | पावणे आठ वाजले | ८ |
| ०७:४६ | सात वाजून सेहेचाळीस मिनिटे | ७ |
| ०७:५५ | सात वाजून पंचावन्न मिनिटे | ७ |
| ०७:५९ | सात वाजून एकोणसाठ मिनिटे | ७ |
| ०८:०० | आठ वाजले | ८ |

De systeemformatter gebruikt bij de 24-uursklok `H:mm`, met alleen een voorloopnul bij de minuten, zoals `०:०५` en `१७:०५`. Bij de 12-uursklok staat AM of PM achter de tijd. Bij gesproken dagdelen komt *रात्री*, *सकाळी*, *दुपारी* of *संध्याकाळी* vóór de tijd. De dagdeelvragen gebruiken de tijdgrenzen uit de instellingen. Een duur gebruikt *तास*, *मिनिट* en *मिनिटे*, afgekort tot *ता.* en *मि.* waar de ruimte beperkt is. Bij sterren heeft १ de vorm *तारा* en gebruiken de overige aantallen *तारे*. [Unicode CLDR-datums](https://unicode.org/cldr/charts/50/verify/dates/mr.html) · [Unicode CLDR-meervouden](https://unicode.org/cldr/charts/50/supplemental/language_plural_rules.html)

| 24-uursklok | Lezing |
| --- | --- |
| ०:०० | मध्यरात्र |
| ०:०५ | शून्य वाजून पाच मिनिटे |
| १२:०० | दुपारचे बारा वाजले |
| १२:०५ | बारा वाजून पाच मिनिटे |
| १७:०५ | सतरा वाजून पाच मिनिटे |
| २३:५९ | तेवीस वाजून एकोणसाठ मिनिटे |

Bij tijdrekenen geeft २३:५९ plus ६ minuten ००:०५ op de volgende dag. Omgekeerd geeft ००:०५ min ६ minuten २३:५९ op de vorige dag. De tijdzonekaart vertrekt uit New Delhi (*नवी दिल्ली*, `Asia/Kolkata`). In Dhaka is het een half uur later. In Kabul is het een uur vroeger. Londen geeft een ander verschil in zomer en winter.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | डिनोचे घड्याळ |
| Ondertitel | वेळ वाचायला शिक |
| Zoekwoorden | गणित,मिनिटे,डायनासोर,सराव,मुलांसाठी |
| Promotietekst | डिनोसोबत १० जगांची सफर कर. काट्यांवरून वेळ वाच, कार्डे जोडून वेळ सांग आणि दुसऱ्या शहरात किती वाजले ते शोध. |
| Versietekst | आता मराठीत खेळ. सव्वा, साडे आणि पावणे शिक. नवी दिल्लीहून वेगवेगळ्या वेळ क्षेत्रांची सफर कर. |

**Beschrijving**

डिनोसोबत घड्याळ वाचायला शिक. १० जगांमध्ये १०० पातळ्या खेळ. काट्यांचे आणि डिजिटल घड्याळ वाच, काटे फिरवून योग्य वेळ लाव आणि शब्दांची कार्डे जोडून वेळ सांग.

रेल्वे किंवा विमान किती वाजता पोहोचेल ते मोज. नवी दिल्लीहून सफरीला निघ आणि त्याच क्षणी वेगवेगळ्या शहरांत किती वाजले ते शोध.

तुला आवडणारे प्रश्न निवड, उदाहरणे पाहा आणि तुझ्या गतीने सराव कर. आवडत्या रंगांनी डिनो आणि घड्याळे सजव.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | काट्यांवरून वेळ वाच |
| Woordkaartjes | कार्डे जोडून वेळ सांग |
| Klok instellen | काटे फिरवून वेळ लाव |
| Wereldkaart | डिनोसोबत १० जगांची सफर |
| Oefenmenu | तुझ्या गतीने सराव कर |
| Tijdzonekaart | दुसऱ्या शहरात किती वाजले? |

De bestaande Game Center-bestanden bevatten Marathi-concepten voor 16 prestaties en 25 ranglijsten. De beheerder controleert de beschikbaarheid van Marathi voor Game Center in App Store Connect. Definitieve winkelafbeeldingen en publicatie staan open. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [App-informatie](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/) · [Versievelden](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Controles

- Xcode bouwt de app met `mr.lproj`. De bundel bevat alle Marathi-spelteksten, de drie iOS-systeemteksten en de enkelvouds- en meervoudsvorm voor sterren. De invulargumenten komen overeen met de Engelse bron.
- De gerichte Marathi-kernsuite slaagt met 6.895 controles. De gedeelde lokalisatiesuite slaagt met 163.421 controles.
- De volledige kernsuite slaagt met 2.946.817 controles, waaronder opgeslagen voortgang, offline synchronisatie en internationale namen.
- De 24-uursles met Marathi-antwoordfeedback slaagt op de iPhone-simulator. De woordkaartjes voor kwart voor en de antwoordfeedback slagen op de iPad-simulator. De tijdzonekaart toont daar New Delhi en Kabul in portret en landscape. Het Marathi-instellingenscherm en de woordkaartjes voor kwart over zijn visueel gecontroleerd op de iPhone, evenals de eerste start op de iPad.
- Op de iPhone-simulator slagen de taalwissel, het bewaren van Marathi na een herstart en het terugschakelen naar de systeemtaal. Een nieuwe build van zowel de app als de testbundel bevestigt ook de schoolvorm *पाऊण वाजला* en de kwartierfeedback.

## Review

Laat een moedertaalspreker de kindertaal, de uitspraak van de telwoorden, de spaties in vormen als *सव्वा सात* en de teksten voor ouders beoordelen. Apple vermeldt Marathi voor VoiceOver en voorleesfuncties. Controleer op een fysiek toestel de beschikbare app-stem, de uitspraak en de leesvolgorde van VoiceOver. Als de app geen Marathi-stem vindt, blijft de vraag leesbaar op het scherm. [Beschikbaarheid van toegankelijkheidsfuncties bij Apple](https://www.apple.com/ios/feature-availability/)
