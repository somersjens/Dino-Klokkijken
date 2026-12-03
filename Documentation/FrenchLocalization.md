# Frans voor Frankrijk

De app heet **Dino donne l’heure** onder het iOS-appicoon. De taalkiezer toont **Français (France)** en bewaart de keuze als `fr`. Xcode bundelt de teksten in `fr.lproj`. De digitale klok, atlasdatum en voorkeursstem gebruiken `fr-FR`, net als de productpagina in App Store Connect. Als de Franse stem ontbreekt, kan de app een andere Franstalige stem gebruiken. Zonder Franstalige stem blijft de vraag leesbaar op het scherm. [Apple over taal- en regiocodes](https://developer.apple.com/documentation/xcode/choosing-localization-regions-and-scripts) · [Apple over winkelcodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md)

## Klokkijkles

De wijzerklok gebruikt de gebruikelijke 12-uurslezing. De eerste kaart noemt het uur, de tweede kaart vult de tijd aan als er minuten zijn. Op :15 en :30 verwijzen *et quart* en *et demie* naar het huidige uur. Op :40, :45, :50 en :55 verwijst *moins* naar het volgende uur. De uitleg markeert de 12 als vertrekpunt of eindpunt van de getelde minuten. Bij andere minuten leest het kind het huidige uur en het exacte aantal verstreken minuten. De naamvorm is vrouwelijk, bijvoorbeeld *une heure*, *vingt et une heures* en *trente et une* voor 31 minuten. [Frans rekenprogramma voor cycle 2](https://www.education.gouv.fr/bo/2024/Hebdo41/MENE2415135A) · [Voorbeelden in het officiële programma](https://www.education.gouv.fr/sites/default/files/Bulletin_officiel_MENJS_2024_10_31_BO41-1734366107.pdf) · [Hachette, les over uurlezing, p. 76](https://www.hachettefle.us/assets/images/Pdf%20Links/3149780194.pdf#page=76)

De woordkaarten bieden per opgave één constructie met drie verschillende keuzes per rij. Bij oefeningen waarin het kind een klok kiest of instelt, wordt de onderliggende tijd beoordeeld. *Sept heures quinze*, *sept heures trente* en *sept heures quarante-cinq* zijn bijvoorbeeld ook gangbare lezingen van dezelfde tijdstippen. Rond het halve uur kan *huit heures moins vingt-cinq* ook 07:35 betekenen. De 24-uursles gebruikt steeds de volledige uurlezing, zoals *dix-sept heures cinq*. De formuleringen *midi* en *minuit* horen bij een tijdstip met dagcontext. Een wijzerplaat op twaalf zonder verdere context toont *douze heures*. [Éduscol, CE1 over het lezen van de klok](https://eduscol.education.gouv.fr/sites/default/files/document/0612-ce1-fichesaccompagnement-maths1297016pdf-87528.pdf)

| Klok | Lezing op de kaarten | Uur en boog op de wijzerplaat |
| --- | --- | --- |
| 07:00 | sept heures | 7, op 00 |
| 07:01 | sept heures une | 7, 00 → 01 |
| 07:05 | sept heures cinq | 7, 00 → 05 |
| 07:14 | sept heures quatorze | 7, 00 → 14 |
| 07:15 | sept heures et quart | 7, 00 → 15 |
| 07:16 | sept heures seize | 7, 00 → 16 |
| 07:20 | sept heures vingt | 7, 00 → 20 |
| 07:25 | sept heures vingt-cinq | 7, 00 → 25 |
| 07:29 | sept heures vingt-neuf | 7, 00 → 29 |
| 07:30 | sept heures et demie | 7, 00 → 30 |
| 07:31 | sept heures trente et une | 7, 00 → 31 |
| 07:35 | sept heures trente-cinq | 7, 00 → 35 |
| 07:40 | huit heures moins vingt | 8, 40 → 00 |
| 07:44 | sept heures quarante-quatre | 7, 00 → 44 |
| 07:45 | huit heures moins le quart | 8, 45 → 00 |
| 07:46 | sept heures quarante-six | 7, 00 → 46 |
| 07:55 | huit heures moins cinq | 8, 55 → 00 |
| 07:59 | sept heures cinquante-neuf | 7, 00 → 59 |
| 08:00 | huit heures | 8, op 00 |

De 24-uursklok toont `HH:mm`, met voorloopnul en cijfers 0–9. De woordkaarten volgen de 12/24-uursinstelling van de klok. In 12-uursstand gebruikt Foundation de regionale positie en spatiëring van AM of PM en houdt de klok de minuten op twee cijfers. Voor dagdelen gebruikt de app *du matin*, *de l’après-midi*, *du soir* en *de la nuit* volgens het ingestelde dagschema. Duur krijgt de eenheden *h* en *min* met een vaste spatie. Voor voorlezen krijgt 61 minuten de vorm *une heure et une minute*. Een half uur tijdzoneverschil verschijnt als *0,5 h*. [Unicode CLDR, tijd, getallen en eenheden voor Frans](https://unicode.org/cldr/charts/49/summary/fr.html)

| Tijdstip | Franse 24-uurslezing | Standaard dagdeel |
| --- | --- | --- |
| 00:00 | minuit | nuit, AM |
| 00:05 | minuit cinq | nuit, AM |
| 12:00 | midi | après-midi, PM |
| 12:05 | midi cinq | après-midi, PM |
| 17:05 | dix-sept heures cinq | après-midi, PM |
| 21:31 | vingt et une heures trente et une | soir, PM |
| 23:59 | vingt-trois heures cinquante-neuf | soir, PM |

Bij optellen over de daggrens wordt 23:55 + 10 min → 00:05. Aftrekken geeft 00:05 − 10 min → 23:55 op de vorige dag. Tijdzones gebruiken Parijs (`Europe/Paris`) als beginstad. In de zomer ligt Athene een uur voor en in de winter ligt Londen een uur achter. Ankara ligt twee uur voor op 15 januari 2026 en één uur voor op 15 juli 2026. New Delhi ligt op die dagen respectievelijk 4,5 en 3,5 uur voor.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dino donne l’heure |
| Ondertitel | Apprends à lire l’heure |
| Zoekwoorden | horloge,montre,minutes,heures,aiguilles,cadran,calcul,école,CE1,CE2 |
| Promotietekst | Pars à l’aventure avec Dino et apprends à lire les aiguilles, à dire l’heure et à calculer des durées. |
| Versietekst | Dino parle maintenant français. Retrouve les leçons, les cartes de mots et les questions sur les fuseaux horaires au départ de Paris. |

**Beschrijving**

Apprends à lire l’heure avec Dino dans cent niveaux répartis dans dix mondes. Lis les aiguilles et les chiffres, règle les horloges et assemble des cartes pour dire l’heure.

Au fil de l’aventure, calcule des durées, trouve l’heure d’arrivée d’un train ou d’un avion et découvre quelle heure il est dans un autre fuseau horaire en partant de Paris.

Choisis les questions à travailler, regarde un exemple et entraîne-toi à ton rythme. Personnalise ton Dino et tes horloges avec tes couleurs préférées.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Lis l’heure avec les aiguilles |
| Woordkaarten | Compose l’heure avec les cartes |
| Klok instellen | Règle l’horloge toi-même |
| Wereldkaart | Explore dix mondes avec Dino |
| Oefenmenu | Entraîne-toi à ton rythme |
| Tijdzonekaart | Découvre l’heure ailleurs, depuis Paris |

De appnaam telt 18 tekens, de ondertitel 23 en de zoekwoorden 68 UTF-8-bytes. Er zijn Franse conceptteksten voor 16 achievements en 25 ranglijsten. De Engelstalige ondersteunings- en privacypagina’s geven HTTP 200. Franse webteksten en definitieve winkelscreenshots staan open voor publicatie. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Ondersteuning](https://www.hakketjak.com/dino-time/contact/#en) · [Privacyverklaring](https://www.hakketjak.com/dino-time/privacy/#en) · [Apple over veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- `Tools/test-dino.sh --french-localization` slaagde met 12.887 controles. Deze omvatten alle 1.440 kloktijden, de twintig vraagtypen met alle zes tijdsoorten, tijdzonebestemmingen in twaalf maanden en stemselectie.
- De volledige kernsuite slaagde met 2.594.986 controles.
- De UI-tests slaagden op iPhone 18 Pro en iPad Pro 13-inch (M5) met iOS 27. Ze controleerden de eerste start, taalwissel en opgeslagen voorkeur, de woordkaarten met goede en foute feedback, de 24-uursles en tijdzones vanuit Parijs in portret en landscape. Na de aanpassing aan de woordkaarten slaagden de afzonderlijke controles voor de 12- en 24-uursinstellingen op beide toestellen.
- Op beide simulators bood `AVSpeechSynthesisVoice` de Franse stem Thomas aan voor `fr-FR`. De appbundel bevat 584 Franse gameteksten en drie systeemteksten.
- Laat een moedertaalspreker uit Frankrijk de keuze rond :35 tot :59, de voorleesuitspraak van exacte minuten en de winkel- en ouderteksten beoordelen. Een controle met VoiceOver, grote tekst en een upgrade vanaf een uitgebrachte versie op een fysiek toestel staat open.
