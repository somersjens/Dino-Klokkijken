# Portugees (Brazilië)

De taalkiezer toont **Português (Brasil)**. De voorkeur, Xcode-bundel, App Store-pagina, kloknotatie, datum en voorkeursstem gebruiken `pt-BR`. De app heet **O Relógio do Dino**. De voorlezer kiest eerst een Braziliaans-Portugese stem. Daarna kan hij terugvallen op een andere Portugese stem. De vraag blijft leesbaar als er geen Portugese stem beschikbaar is. [Apple over App Store-codes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Apple over regionale bundels](https://developer.apple.com/documentation/xcode/localizing-and-varying-text-with-a-string-catalog)

## Lesprofiel

De wijzerles gebruikt het huidige uur tot en met :30. Bij :15 kiest het kind *e quinze* en bij :30 *e meia*. Vanaf :31 komt het aantal resterende minuten eerst en volgt het volgende uur na *para*. De uurkaartjes tonen dan bijvoorbeeld *as oito* of *uma*. De boog laat zien vanaf welk heel uur de verstreken minuten tellen of tot welk heel uur de resterende minuten lopen. Bij 07:45 oefent het kind *quinze para as oito*. In een gesprek drukt *sete e quarenta e cinco* hetzelfde tijdstip uit. De kaartjesoefening heeft één antwoordcombinatie en vraagt de speler die zin met de aangeboden woordkaartjes te vormen. Het lesprofiel volgt voorbeelden uit lesmateriaal voor het Braziliaanse derde leerjaar en uit Braziliaans taalonderwijs. [Secretaria da Educação de São Paulo](https://efape.educacao.sp.gov.br/curriculopaulista/wp-content/uploads/2021/09/Ebook-3-Ano-Professor-L5-192pgs.pdf) · [Conexão Escola Goiânia](https://sme.goiania.go.gov.br/conexaoescola/ensino_fundamental/matematica-relogio-analogico/) · [Agência Brasileira de Cooperação](https://abc.gov.br/api/publicacaoarquivo/199)

| Tijd | Wijzerlezing | Genoemd uur en boog |
| --- | --- | --- |
| 07:00 | sete em ponto | 7, op 00 |
| 07:01 | sete e um minuto | 7, 00 → 01 |
| 07:05 | sete e cinco | 7, 00 → 05 |
| 07:14 | sete e catorze | 7, 00 → 14 |
| 07:15 | sete e quinze | 7, 00 → 15 |
| 07:16 | sete e dezesseis | 7, 00 → 16 |
| 07:20 | sete e vinte | 7, 00 → 20 |
| 07:25 | sete e vinte e cinco | 7, 00 → 25 |
| 07:29 | sete e vinte e nove | 7, 00 → 29 |
| 07:30 | sete e meia | 7, 00 → 30 |
| 07:31 | vinte e nove para as oito | 8, 31 → 00 |
| 07:35 | vinte e cinco para as oito | 8, 35 → 00 |
| 07:40 | vinte para as oito | 8, 40 → 00 |
| 07:44 | dezesseis para as oito | 8, 44 → 00 |
| 07:45 | quinze para as oito | 8, 45 → 00 |
| 07:46 | catorze para as oito | 8, 46 → 00 |
| 07:55 | cinco para as oito | 8, 55 → 00 |
| 07:59 | um minuto para as oito | 8, 59 → 00 |
| 08:00 | oito em ponto | 8, op 00 |

De 24-uursklok toont `HH:mm` met 0–9 en een dubbele punt. In de 12-uursstand volgen `AM` en `PM` op de cijfers, bijvoorbeeld `7:05 AM` en `5:05 PM`. De dagdelen zijn *madrugada* (00:00–05:59), *manhã* (06:00–11:59), *tarde* (12:00–17:59) en *noite* (18:00–23:59). De speler kan de grenzen aanpassen in **Ajustes**. Uren gebruiken vrouwelijke telwoorden, zoals *vinte e uma horas*, en minuten mannelijke, zoals *vinte e dois minutos*. [Unicode CLDR voor Portugees](https://unicode.org/cldr/charts/49/summary/pt.html)

| Tijd | Gesproken 24-uurslezing | Standaard dagdeel |
| --- | --- | --- |
| 00:00 | meia-noite | madrugada |
| 00:05 | meia-noite e cinco minutos | madrugada |
| 12:00 | meio-dia | tarde |
| 12:05 | meio-dia e cinco minutos | tarde |
| 17:05 | dezessete horas e cinco minutos | tarde |
| 23:59 | vinte e três horas e cinquenta e nove minutos | noite |

Een duur van 61 minuten heet *uma hora e um minuto*. Korte eenheden zijn `h` en `min` met vaste spaties. Bij een verschil van een halfuur verschijnt `0,5 h`. Tien minuten na 23:55 is het 00:05 van de volgende dag. Tien minuten vóór 00:05 is het 23:55 van de vorige dag.

De tijdzoneles vertrekt vanuit **Brasília** (`America/Sao_Paulo`). Manaus, Cuiabá en Porto Velho liggen één uur achter, en Rio Branco twee uur. Londen ligt drie uur voor op de geteste januaridatum en vier uur voor op de julidatum. Nova Délhi ligt acht en een half uur voor en verschijnt op geschikte minutenroosters. [Observatório Nacional over de Braziliaanse tijdzones](https://www.gov.br/observatorio/pt-br/assuntos/areas-de-atuacao/tempo-e-frequencia/brasil)

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | O Relógio do Dino |
| Ondertitel | Aprenda a ler as horas |
| Zoekwoorden | ponteiros,minutos,matemática,escola,treino,digital,atividades,fusos |
| Promotietekst | Explore dez mundos com o Dino! Leia os ponteiros, acerte os relógios e descubra que horas são em outras cidades. |
| Versietekst | O Dino agora fala português do Brasil! Monte frases como “quinze para as oito” e explore os fusos horários a partir de Brasília. |

**Beschrijving**

Aprenda a ler as horas com o Dino em 100 níveis, divididos em 10 mundos. Leia relógios de ponteiros e digitais, acerte as horas e junte cartões para dizer as horas por extenso.

Descubra quanto tempo passou, calcule a hora de chegada de um trem ou avião e veja que horas são em outras cidades a partir de Brasília.

Escolha o que quer praticar, veja um exemplo e jogue no seu ritmo. Personalize o Dino e os relógios com suas cores favoritas.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Aprenda a ler os ponteiros |
| Woordkaarten | Diga as horas com cartões |
| Klok instellen | Acerte os relógios |
| Wereldkaart | Explore 10 mundos com o Dino |
| Oefenmenu | Pratique no seu ritmo |
| Tijdzonekaart | Veja as horas em outras cidades |

De Game Center-concepten omvatten 16 achievements en 25 ranglijsten. De contact- en privacypagina’s gaven HTTP 200 en bieden Nederlands en Engels. De Braziliaanse taalkeuze opent de Engelse webteksten. Braziliaanse webteksten en definitieve winkelscreenshots staan open. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Contact](https://www.hakketjak.com/dino-time/contact/#en) · [Privacy](https://www.hakketjak.com/dino-time/privacy/#en) · [Apple over veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- `Tools/test-dino.sh --brazilian-portuguese-localization` slaagde met 4.327 controles, waaronder alle 1.440 analoge kloktijden, twintig vraagtypen in zes tijdsoorten, beide uurcycli, stemselectie en de bestemmingen vanuit Brasília over twaalf maanden.
- `Tools/test-dino.sh --localization` slaagde met 4.025 controles. De volledige suite slaagde in een geoptimaliseerde Swift-build met 2.639.687 controles.
- Xcode 27 bouwde de app voor iOS 27. De Braziliaanse appbundel bevat alle 593 spelteksten en drie systeemteksten. De sterrentranslatie bevat enkelvoud en meervoud.
- De vier schermtests slaagden op iPhone 18 Pro en iPad Pro 13-inch (M5) voor de eerste start en de bewaarde taalkeuze, woordkaartjes met goede en foute feedback, de 24-uursles en de tijdzonekaart in portret en landscape. De woordkaartjes bij 12:59 zijn op beide schermformaten visueel gecontroleerd.
- De Braziliaanse iOS-stem Luciana genereerde audio voor een voorbeeldvraag op de iPhone-simulator.

Vraag bij de moedertaalreview specifiek naar de leesbaarheid van langere kaartjes zoals *vinte e nove para*, de overgang bij :31 en de formuleringen rond *uma*, *meio-dia* en *meia-noite*. Controleer voor release ook uitspraak op een fysiek toestel, VoiceOver, grote tekst en een upgrade met bestaande voortgang.
