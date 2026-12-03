# Japans in Dino Klokkijken

De App Store en de Xcode-bundel gebruiken `ja`. De taalkeuze heet **日本語** en onder het appicoon staat **ディノのとけい**. Notatie, datum en voorleesstem gebruiken `ja-JP`. De app kiest een Japanse stem als die beschikbaar is. De geschreven vraag blijft altijd beschikbaar. [Apple over App Store-locales](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Apple over de taal van voorleesstemmen](https://developer.apple.com/documentation/avfaudio/avspeechsynthesisvoice/language)

## Klok lezen

De les bouwt op van hele en halve uren naar exacte minuten. De leerling kiest eerst een kaart voor het uur en daarna een kaart voor de minuten. Om 7:45 noemt de les nog steeds zeven. De uitleghint wijst dus naar de 7 en telt vanaf 0 op de minutenschaal. Kwartieren gebruiken de gewone minutenteller. De kaarten staan in hiragana, inclusief lezingen als **よじ** voor 4 uur, **くじ** voor 9 uur en **いっぷん** voor 1 minuut. Het Japans heeft vaste eenheden voor een tijdstip (**時**, **分**) en een duur (**時間**, **分**). [Japans lesmateriaal voor groep 1](https://www.mext.go.jp/a_menu/shotou/clarinet/002/20210817-mxt_kouhou02_1.pdf) · [Japans lesmateriaal voor groep 2](https://www.mext.go.jp/content/20230809-mxt_kyokoku-000029482_8.pdf) · [MEXT over uitspraak van kloktijden](https://www.mext.go.jp/a_menu/nihongo_kyoiku/kyoiku/seikatsusha/h25_nihongo_program_a/pdf/a_8.pdf)

| Tijd | Kaarten | Minutenschaal |
| --- | --- | --- |
| 7:00 | しちじ | 0 |
| 7:01 | しちじいっぷん | 1 |
| 7:05 | しちじごふん | 5 |
| 7:14 | しちじじゅうよんぷん | 14 |
| 7:15 | しちじじゅうごふん | 15 |
| 7:16 | しちじじゅうろっぷん | 16 |
| 7:20 | しちじにじゅっぷん | 20 |
| 7:25 | しちじにじゅうごふん | 25 |
| 7:29 | しちじにじゅうきゅうふん | 29 |
| 7:30 | しちじはん | 30 |
| 7:31 | しちじさんじゅういっぷん | 31 |
| 7:35 | しちじさんじゅうごふん | 35 |
| 7:40 | しちじよんじゅっぷん | 40 |
| 7:44 | しちじよんじゅうよんぷん | 44 |
| 7:45 | しちじよんじゅうごふん | 45 |
| 7:46 | しちじよんじゅうろっぷん | 46 |
| 7:55 | しちじごじゅうごふん | 55 |
| 7:59 | しちじごじゅうきゅうふん | 59 |
| 8:00 | はちじ | 0 |

**7時30分** en **7時半** verwijzen naar hetzelfde tijdstip. Bij de kaartenles wordt om half de kaart **はん** aangeboden. Een formulering zoals **8時5分前** kan in een gesprek dezelfde tijd aanduiden als 7:55. Bij kiezen of instellen van een klok telt het tijdstip. Het voorlezen van een kaartenopgave spreekt de instructie uit en laat de oplossing aan de leerling.

## Digitale klok, tijdrekenen en steden

De klok volgt de gekozen uurcyclus of de apparaatinstelling. De Japanse locale toont **午前** en **午後** vóór de klok en laat een voorloopnul bij uren weg. De kaartenles gebruikt expliciet 24-uursnotatie, zodat de leerling bij twaalf uur ook het getal 12 ziet. De 24-uursles oefent het volledige uur, bijvoorbeeld **じゅうしちじ ごふん** bij 17:05. De instelbare tijdvakken **夜中** (diepe nacht), **朝** (ochtend), **昼** (overdag) en **夜** (avond en nacht) vormen een aparte oefening. [Unicode CLDR over Japanse kloknotatie](https://raw.githubusercontent.com/unicode-org/cldr/main/common/main/ja.xml)

| 24 uur | 12 uur |
| --- | --- |
| 0:00 | 午前0:00 |
| 0:05 | 午前0:05 |
| 12:00 | 午後0:00 |
| 12:05 | 午後0:05 |
| 17:05 | 午後5:05 |
| 23:59 | 午後11:59 |

Een duur van 65 minuten staat als **1時間5分**. Bij de daggrens wordt 23:55 plus tien minuten 0:05 op de volgende dag. Omgekeerd wordt 0:05 min tien minuten 23:55 op de vorige dag. De kaart begint bij **東京** (Tokio). Beijing en Manilla liggen een uur achter, Hanoi twee uur en New Delhi drieënhalf uur. Seoul heeft dezelfde tijd. Voor Wellington bepaalt de opgavedatum of het verschil drie of vier uur is. De kaart gebruikt dezelfde datum voor het label, de berekening en de replay. [IANA-tijdzones voor Azië](https://data.iana.org/time-zones/tzdb/asia) · [IANA-tijdzones voor Australië en Oceanië](https://data.iana.org/time-zones/tzdb/australasia)

## Verificatie

- `Tools/test-dino.sh --japanese-localization` controleerde alle 1.440 kloktijden en de twintig vraagtypen met alle zes tijdsoorten. De 13.289 gerichte controles en 2.523.483 controles uit de volledige kernsuite slaagden.
- De gebouwde app bevat 580 Japanse spelstrings en drie systeemteksten in `ja.lproj`. Het winkelconcept gebruikt 14 tekens voor de naam, 13 voor de ondertitel en 77 UTF-8-bytes voor zoekwoorden.
- Op iPhone 18 Pro en iPad Pro 13-inch slaagden de schermtests voor de eerste start, taalkeuze na herstart, woordkaarten met goed- en foutfeedback en het lezen van het volledige 24-uursgetal. De tijdzonekaart vertrok op beide toestellen in portret en landscape vanuit Tokio. Op de iPhone was het antwoord bij 15:59 zichtbaar op twee regels.
- Voor publicatie staan een Japanse taalreview, een upgrade vanuit een eerdere App Store-build en het beluisteren van de Japanse stem en VoiceOver op een fysiek toestel open. Laat de taalreviewer de onregelmatige minuutlezingen, de weergave van twaalf uur en de woordkeuze voor de tijdvakken beoordelen.

## App Store-concept voor Japan

| Veld | Voorstel |
| --- | --- |
| Appnaam | ディノと時計の読み方を学ぼう |
| Ondertitel | はりを動かして時こくを学ぶ |
| Promotietekst | ディノと10の世界をぼうけん。時計のはりを動かしたり、カードで時こくを読んだりして、じぶんのペースでれんしゅうしよう。 |
| Zoekwoorden | 小学生,算数学習,時間の計算,長針と短針,時刻表,時差問題 |
| Versietekst | 日本語で遊べるようになりました。ひらがなのカードで時こくを読み、東京から世界の時差を調べよう。 |

**Beschrijving**

長いはりが6を指していたら、何分かな？ ディノと10の世界をめぐりながら、100のレベルでアナログ時計とデジタル時計の読み方を学ぼう。

はじめは、ちょうどの時こくや何時半から。はりを動かして時こくを合わせたり、カードで読み方を作ったりしよう。慣れてきたら、何分たったかを計算して、電車や飛行機の到着時こく、世界の都市の時差にも挑戦できるよ。

れんしゅうしたい問題をえらんで、れいを見ながら進もう。時計の形や色、ディノの色も自分好みに変えられるよ。

| Screenshot | Tekstvoorstel |
| --- | --- |
| Analoge klok | はりを見て何時か読もう |
| Woordkaarten | カードで時こくを読もう |
| Klok instellen | 時計のはりを合わせよう |
| Wereldkaart | ディノと10の世界をぼうけん |
| Oefenmenu | 自分のペースでれんしゅう |
| Tijdzonekaart | 東京から世界の時差を調べよう |

De 16 Game Center-achievements en alle 25 ranglijstconfiguraties hebben Japanse teksten bij hun bestaande identifiers. Het winkelconcept gebruikt de werkende Engelstalige contact- en privacylinks uit de appconfiguratie. Japanse webpagina’s en definitieve screenshots staan nog open. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Ondersteuning](https://www.hakketjak.com/dino-time/contact/#en) · [Privacyverklaring](https://www.hakketjak.com/dino-time/privacy/#en) · [Apple’s veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)
