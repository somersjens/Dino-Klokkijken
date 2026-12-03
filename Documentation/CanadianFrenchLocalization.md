# Canadees Frans

De taalkiezer toont **Français (Canada)**. De app bewaart die keuze als `fr-CA` en bundelt de scherm- en systeemteksten in `fr-CA.lproj`. De notatie, atlasdatum, voorkeursstem en winkelpagina gebruiken ook `fr-CA`. Bij een ontbrekende string probeert de app eerst de algemene Franse bundel. Wanneer er geen Canadese stem beschikbaar is, kan een andere Franse stem de vraag voorlezen. Zonder Franse stem blijft de vraag leesbaar. [Apple over Xcode-locales](https://developer.apple.com/documentation/xcode/choosing-localization-regions-and-scripts) · [Apple over App Store-locales](https://developer.apple.com/help/app-store-connect/reference/app-information/app-store-localizations)

De app gebruikt *déjeuner* voor het ontbijt, *dîner* voor de lunch, *collation* voor het tussendoortje, *horaire* voor het dagrooster en *adresse courriel* in de privacytekst. [Québec over het programma van de buitenschoolse opvang](https://www.quebec.ca/education/prescolaire-primaire-et-secondaire/administration-encadrements/services-garde-milieu-scolaire/programme-activites) · [OQLF over *adresse courriel*](https://vitrinelinguistique.oqlf.gouv.qc.ca/fiche-gdt/fiche/1299116/adresse-de-courrier-electronique)

De Canadese teksten gebruiken geen spatie voor een vraag- of uitroepteken en een vaste spatie voor een dubbele punt. De kaart gebruikt de officiële plaatsnaam *St. John’s*. [OQLF over interpunctie](https://vitrinelinguistique.oqlf.gouv.qc.ca/22039/la-typographie/espacement/espacement-avant-et-apres-les-signes-de-ponctuation-et-les-symboles) · [Ressources naturelles Canada over de provinciehoofdsteden](https://ressources-naturelles.canada.ca/carte-outils-publications/cartes/toponymes-canada/origine-nom-capitales-provinciales-territoriales-canada)

## Klokkijkles

De Franse woordkaarten, antwoordcontrole en wijzerhint worden gedeeld met [Frans voor Frankrijk](FrenchLocalization.md). De eerste kaart noemt het uur. De tweede kaart voegt zo nodig de minuten toe. Bij *et quart* en *et demie* telt het kind vooruit vanaf de 12. Op :40, :45, :50 en :55 telt de hint de minuten tot de volgende 12 en noemen de kaarten het volgende uur. De kaarten oefenen één constructie per vraag. Bij het kiezen of instellen van een klok telt de onderliggende tijd. Zo verwijzen *sept heures et quart* en *sept heures quinze* naar dezelfde tijd. In Québec oefenen kinderen de wijzers, verstreken minuten, een kwartier en een half uur. [Alloprof over klokkijken in de eerste cyclus](https://www.alloprof.qc.ca/fr/eleves/bv/mathematiques/la-lecture-de-l-heure-sur-une-horloge-1er-cycle-m1604p12) · [Het rekenprogramma voor de basisschool in Québec](https://www.quebec.ca/education/prescolaire-primaire-et-secondaire/programmes-formations-evaluation/programme-formation-ecole-quebecoise/primaire/mathematique) · [OQLF over tijdnotatie](https://vitrinelinguistique.oqlf.gouv.qc.ca/21516/la-typographie/nombres/ecriture-des-heures)

| Klok | Lezing op de kaarten | Genoemd uur en boog |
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

De digitale klok gebruikt cijfers 0–9 en twee minutencijfers. De 24-uursles toont bijvoorbeeld `17:05` en leest *dix-sept heures cinq*. In de expliciete 12-uursstand levert Foundation de regionale aanduiding *a.m.* of *p.m.* na de tijd. Het instelbare dagschema bepaalt de termen *du matin*, *de l’après-midi*, *du soir* en *de la nuit*. Duur gebruikt *h* en *min* met vaste spaties. De gesproken vorm van 61 minuten is *une heure et une minute*. [OQLF over tijden en tijdseenheden in tekst](https://vitrinelinguistique.oqlf.gouv.qc.ca/21242/la-typographie/nombres/ecriture-des-dates-et-des-heures-dans-les-lettres-et-les-textes-courants) · [Unicode CLDR voor Frans en zijn regionale varianten](https://unicode.org/cldr/charts/49/summary/fr.html)

| Digitale klok | Gesproken 24-uurslezing | Standaard dagdeel |
| --- | --- | --- |
| 00:00 | minuit | nuit |
| 00:05 | minuit cinq | nuit |
| 12:00 | midi | après-midi |
| 12:05 | midi cinq | après-midi |
| 17:05 | dix-sept heures cinq | après-midi |
| 23:59 | vingt-trois heures cinquante-neuf | soir |

Om 23:55 geeft 10 minuten optellen 00:05 op de volgende dag. Om 00:05 geeft 10 minuten aftrekken 23:55 op de vorige dag. De tijdzonevragen vertrekken uit Ottawa (`America/Toronto`). Halifax ligt één uur voor en St. John’s anderhalf uur, in januari en juli. Regina loopt in januari één uur achter en in juli twee uur. De app kan St. John’s kiezen wanneer de oefening halve uren toelaat en toont het verschil dan als `+1,5 h`.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dino donne l’heure |
| Ondertitel | Apprends à lire l’heure |
| Zoekwoorden | horloge,heure,minutes,aiguilles,cadran,durée,calcul,primaire,école,exercices |
| Promotietekst | Pars à l’aventure avec Dino! Lis les aiguilles, règle des horloges et découvre l’heure dans d’autres fuseaux horaires. |
| Versietekst | Dino parle maintenant français canadien! Découvre les leçons, les cartes de mots et les questions sur les fuseaux horaires au départ d’Ottawa. |

**Beschrijving**

Apprends à lire l’heure avec Dino dans 100 niveaux répartis dans 10 mondes. Lis les aiguilles et les chiffres, règle les horloges et assemble des cartes pour dire l’heure.

Calcule le temps qui passe, trouve l’heure d’arrivée d’un train ou d’un avion et découvre l’heure ailleurs dans le monde en partant d’Ottawa.

Choisis ce que tu veux travailler, regarde un exemple et exerce-toi à ton rythme. Personnalise ton Dino et tes horloges avec tes couleurs préférées.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Lis l’heure avec les aiguilles |
| Woordkaarten | Assemble les cartes pour dire l’heure |
| Klok instellen | Règle l’horloge toi-même |
| Wereldkaart | Explore 10 mondes avec Dino |
| Oefenmenu | Exerce-toi à ton rythme |
| Tijdzonekaart | Pars d’Ottawa et découvre l’heure ailleurs |

De naam telt 18 tekens, de ondertitel 23 en de zoekwoorden 78 UTF-8-bytes. De conceptteksten voor 16 Game Center-achievements en 25 ranglijsten staan bij hun bestaande ID’s. De bestaande contact- en privacypagina’s gaven beide HTTP 200. De app verwijst naar de Engelstalige pagina’s. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Ondersteuning](https://www.hakketjak.com/dino-time/contact/#en) · [Privacyverklaring](https://www.hakketjak.com/dino-time/privacy/#en) · [Apple over veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- `Tools/test-dino.sh --canadian-french-localization` slaagde met 2.854 controles. Deze omvatten alle 1.440 kloktijden, de twintig vraagtypen met alle zes tijdsoorten, stemselectie en vertrek vanuit Ottawa op ieder niveau en in alle twaalf maanden.
- De volledige kernsuite slaagde met 2.597.840 controles.
- Op iPhone 18 Pro en iPad Pro 13-inch (M5) met iOS 27 slaagden de UI-tests voor de eerste start, taalwissel en opgeslagen voorkeur, woordkaarten in 12-uursstand, de 24-uursles en de tijdzonekaart vanuit Ottawa in portret en landscape.
- De gebouwde app bevat alle 584 spelteksten en drie systeemteksten voor `fr-CA`. De plaatsaanduidingen voor invulwaarden komen overeen met de Franse basis.
- iOS 27 bood op beide simulators de Canadees-Franse stem Amélie aan en genereerde audio voor een voorbeeldvraag.
- Voor de release staan moedertaalreview, voorleesuitspraak, VoiceOver, grote tekst en een upgrade op een fysiek toestel open. Laat een Canadese reviewer vooral de woordkaarten vanaf :31 en de ouderteksten beoordelen. Voor de winkelpagina staan definitieve screenshots en Canadese Franse webteksten open.
