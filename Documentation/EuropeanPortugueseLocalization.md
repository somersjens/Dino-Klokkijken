# Portugees (Portugal)

De taalkiezer toont **Português (Portugal)**. De voorkeur, Xcode-bundel, winkelpagina, datum, kloknotatie en voorkeursstem gebruiken `pt-PT`. Het spel heet **O Relógio do Dino**. De voorlezer kiest eerst een Portugese stem uit Portugal en kan terugvallen op een andere Portugese stem. Als er geen Portugese stem beschikbaar is, blijft de geschreven vraag beschikbaar. [Apple over App Store-codes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes) · [Apple over regionale Xcode-bundels](https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog)

## Lesprofiel

De kaartjes oefenen een korte lezing van het tijdstip, zoals *seis em ponto* of *duas e cinco*. Bij één uur gebruikt de les *uma hora em ponto*. *As seis* kan ook als tijdsaanduiding. Bij een gebeurtenis op een bepaald tijdstip gebruik je bijvoorbeeld *às seis* of *à uma*. In *cinco para as seis* hoort *as* bij het uur na *para*. Het referentiekader van Camões geeft de korte leesvormen met *e*, *menos* en *em ponto*. [Referentiekader Camões](https://www.instituto-camoes.pt/index.php?Itemid=2966) · [Ciberdúvidas over minuten vóór het volgende uur](https://ciberduvidas.iscte-iul.pt/consultorio/perguntas/minutos-para-a-hora-a-um-quarto-para/38623)

Bij :00 en :30 kiest het kind het uur en een vaste uitdrukking uit *em ponto*, *e um quarto* en *e meia*. Op andere minuten kiest het kind het uur, *e* of *menos*, en het aantal minuten. Na :30 telt de les terug vanaf het volgende uur. De uitlegboog gebruikt datzelfde referentiepunt. In een gesprek zijn *sete e quinze*, *um quarto para as oito* en *sete e quarenta e cinco* ook gangbare vormen voor de bijbehorende tijden. In de 24-uursles volgt het telwoord het geslacht van *horas* of *minutos*, bijvoorbeeld *vinte e uma horas* en *vinte e dois minutos*. [Wijzerklok bij RTP Ensina](https://ensina.rtp.pt/artigo/tempo-leitura-do-tempo-em-relogios-de-ponteiros/)

| Tijd | Wijzerlezing | Genoemd uur en boog |
| --- | --- | --- |
| 07:00 | sete em ponto | 7, op 00 |
| 07:01 | sete e um minuto | 7, 00 → 01 |
| 07:05 | sete e cinco | 7, 00 → 05 |
| 07:14 | sete e catorze | 7, 00 → 14 |
| 07:15 | sete e um quarto | 7, 00 → 15 |
| 07:16 | sete e dezasseis | 7, 00 → 16 |
| 07:20 | sete e vinte | 7, 00 → 20 |
| 07:25 | sete e vinte e cinco | 7, 00 → 25 |
| 07:29 | sete e vinte e nove | 7, 00 → 29 |
| 07:30 | sete e meia | 7, 00 → 30 |
| 07:31 | oito menos vinte e nove | 8, 31 → 00 |
| 07:35 | oito menos vinte e cinco | 8, 35 → 00 |
| 07:40 | oito menos vinte | 8, 40 → 00 |
| 07:44 | oito menos dezasseis | 8, 44 → 00 |
| 07:45 | oito menos um quarto | 8, 45 → 00 |
| 07:46 | oito menos catorze | 8, 46 → 00 |
| 07:55 | oito menos cinco | 8, 55 → 00 |
| 07:59 | oito menos um minuto | 8, 59 → 00 |
| 08:00 | oito em ponto | 8, op 00 |

De 24-uursklok gebruikt `HH:mm`, bijvoorbeeld `07:05`, met 0–9 en een dubbele punt. De 12-uursstand toont bijvoorbeeld `7:05 AM` of `5:05 PM` volgens Foundation. De standaarddagdelen zijn *madrugada* (00:00–05:59), *manhã* (06:00–11:59), *tarde* (12:00–17:59) en *noite* (18:00–23:59). De grenzen zijn aanpasbaar in **Definições**. [Unicode CLDR voor Portugal](https://unicode.org/cldr/charts/49/summary/pt.html)

| Tijd | Gesproken 24-uurslezing | Standaard dagdeel |
| --- | --- | --- |
| 00:00 | meia-noite | madrugada |
| 00:05 | meia-noite e cinco minutos | madrugada |
| 12:00 | meio-dia | tarde |
| 12:05 | meio-dia e cinco minutos | tarde |
| 17:05 | dezassete horas e cinco minutos | tarde |
| 23:59 | vinte e três horas e cinquenta e nove minutos | noite |

Duur gebruikt `h` en `min` met vaste spaties. Een duur van 61 minuten heet *uma hora e um minuto*. Een verschil van een halfuur verschijnt als `0,5 h`. Tien minuten na 23:55 is het 00:05 van de volgende dag. Tien minuten vóór 00:05 is het 23:55 van de vorige dag.

De tijdzoneles vertrekt vanuit **Lisboa** (`Europe/Lisbon`). Madrid ligt één uur voor. Londen heeft dezelfde tijd. Brasília ligt drie uur achter in januari en vier uur in juli. Nova Deli ligt vijf en een half uur voor in januari en vier en een half uur in juli en komt voor op een passend minutenrooster. [Observatório Astronómico de Lisboa over winter- en zomertijd](https://oal.ul.pt/hora-legal/legislacao/)

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | O Relógio do Dino |
| Ondertitel | Aprende a ver as horas |
| Zoekwoorden | ponteiros,minutos,matemática,escola,treino,relógios,digital,atividades,fusos |
| Promotietekst | Explora dez mundos com o Dino! Lê os ponteiros, acerta os relógios e descobre as horas noutras cidades. |
| Versietekst | O Dino já fala português de Portugal! Forma expressões como «oito menos um quarto» e explora os fusos horários a partir de Lisboa. |

**Beschrijving**

Aprende a ver as horas com o Dino em 100 níveis, distribuídos por 10 mundos. Lê as horas em relógios de ponteiros e digitais, acerta-os e junta cartões para dizer as horas por extenso.

Descobre quanto tempo passou, calcula a hora de chegada de um comboio ou avião e vê que horas são noutras cidades a partir de Lisboa.

Escolhe o que queres praticar, vê um exemplo e joga ao teu ritmo. Personaliza o Dino e os relógios com as tuas cores preferidas.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Aprende a ler os ponteiros |
| Woordkaarten | Diz as horas com cartões |
| Klok instellen | Acerta os teus relógios |
| Wereldkaart | Explora 10 mundos com o Dino |
| Oefenmenu | Treina ao teu ritmo |
| Tijdzonekaart | Vê as horas noutras cidades |

De Game Center-concepten omvatten 16 achievements en 25 ranglijsten met hun bestaande ID’s. De contact- en privacypagina’s gaven beide HTTP 200 terug en bieden Nederlands en Engels. De app opent de Engelse versies. Portugese webteksten en definitieve winkelscreenshots staan open. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Contact](https://www.hakketjak.com/dino-time/contact/#en) · [Privacy](https://www.hakketjak.com/dino-time/privacy/#en) · [Apple over veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- `Tools/test-dino.sh --european-portuguese-localization` slaagde met 11.521 controles. De suite controleert alle 1.440 kloktijden voor de analoge les, twintig vraagtypen in zes tijdsoorten, stemselectie en tijdzonevragen over twaalf maanden.
- De volledige kernsuite slaagde met 2.635.320 controles in een geoptimaliseerde Swift-build.
- Xcode 27 bouwde de app voor iOS 27. Alle 589 spelteksten en drie systeemteksten in de Portugese appbundel komen overeen met de catalogi. De sterrentekst heeft aparte vormen voor één ster en meerdere sterren.
- Vier schermtests slaagden op zowel iPhone 18 Pro als iPad Pro 13-inch (M5). Ze controleren de eerste start, bewaarde taalkeuze en terugkeer naar de systeemtaal, de woordkaarten en feedback, de 24-uursles en de kaart vanuit Lissabon in portret en landscape. De woordkaarten zijn op beide schermformaten visueel gecontroleerd.
- De iOS-stem Joana (`pt-PT`) genereerde audio voor een voorbeeldvraag op de iPhone-simulator.

Voor release staan de moedertaalreview, uitspraakkwaliteit op een fysiek toestel, VoiceOver, grote tekst en een upgrade met bestaande voortgang nog open.
