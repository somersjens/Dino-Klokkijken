# Traditioneel Chinees in Dino Klokkijken

De taalkiezer toont **繁體中文** en onder het appicoon staat **恐龍學看鐘**. Taiwan is de basis voor woordkeuze, notatie en uitspraak. De appbundel en App Store Connect gebruiken `zh-Hant`, de klok en datum gebruiken `zh-Hant-TW` en de voorleesfunctie geeft voorrang aan Mandarijn uit Taiwan (`zh-TW`). Zonder geschikte stem blijft de geschreven vraag zichtbaar. De traditionele schriftvariant is ook beschikbaar wanneer iOS bijvoorbeeld `zh-Hant-HK` doorgeeft. Die gebruikt dezelfde Taiwanese teksten en stemvoorkeur. [Apple’s App Store-codes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Lokalisatie per regio en schrift in Xcode](https://developer.apple.com/documentation/xcode/choosing-localization-regions-and-scripts) · [Taal van voorleesstemmen](https://developer.apple.com/documentation/avfaudio/avspeechsynthesisvoice/language)

## Klok lezen

De les volgt het Taiwanese onderscheid tussen een tijdstip en een tijdsduur. Een kind leest eerst het uur waar de korte wijzer voorbij is en telt dan de minuten vanaf 12. Het lesmateriaal gebruikt formeel **幾時幾分**. De woordkaarten kiezen voor het alledaagse **幾點幾分**, met **半** op het halve uur, **零** voor minuten 01 tot en met 09 en **兩點** om twee uur. De klokhulp markeert het genoemde uur en telt de minuten vanaf het hele uur. [Taiwanees rekenprogramma, N-1-6 en N-2-13](https://www.naer.edu.tw/upload/1/9/doc/2021/%E6%95%B8%E5%AD%B8%E9%A0%98%E5%9F%9F%E8%AA%B2%E7%A8%8B%E6%89%8B%E5%86%8A%EF%BC%88114%E5%B9%B41%E6%9C%88%E6%9B%B4%E6%96%B0%E7%89%88%EF%BC%89.pdf) · [Taiwanees lesmateriaal voor het eerste en tweede leerjaar](https://market.cloud.edu.tw/resources/web/1809393)

| Tijd | Woordkaarten | Boog vanaf 12 |
| --- | --- | --- |
| 07:00 | 七點 | 0 min |
| 07:01 | 七點零一分 | 1 min |
| 07:05 | 七點零五分 | 5 min |
| 07:14 | 七點十四分 | 14 min |
| 07:15 | 七點十五分 | 15 min |
| 07:16 | 七點十六分 | 16 min |
| 07:20 | 七點二十分 | 20 min |
| 07:25 | 七點二十五分 | 25 min |
| 07:29 | 七點二十九分 | 29 min |
| 07:30 | 七點半 | 30 min |
| 07:31 | 七點三十一分 | 31 min |
| 07:35 | 七點三十五分 | 35 min |
| 07:40 | 七點四十分 | 40 min |
| 07:44 | 七點四十四分 | 44 min |
| 07:45 | 七點四十五分 | 45 min |
| 07:46 | 七點四十六分 | 46 min |
| 07:55 | 七點五十五分 | 55 min |
| 07:59 | 七點五十九分 | 59 min |
| 08:00 | 八點 | 0 min |

Bij een wijzerklok kiezen of instellen bepaalt het tijdstip de score. **七時十五分** en **七點一刻** komen bijvoorbeeld overeen met **七點十五分**. **七點三十分** komt overeen met **七點半**. **差五分八點** verwijst naar hetzelfde moment als **七點五十五分**. De woordkaarten bieden per tijdstip één formulering. De knop voor voorlezen leest de instructie bij deze oefening. [Taiwanees lesvoorbeeld over hele en halve uren](https://r161.ntct.edu.tw/var/file/161/1161/img/3249/202216947.pdf)

## Digitale klok, rekenen en tijdzones

In de 12-uursweergave staan **上午** en **下午** vóór de tijd. De 24-uursweergave gebruikt twee cijfers per veld. De 24-uursles leest het volledige uur en de exacte minuten. De aparte dagdeelles gebruikt vier instelbare tijdvakken. Standaard beginnen **凌晨**, **上午**, **下午** en **晚上** om 00:00, 06:00, 12:00 en 18:00. Een duur staat in **小時** en **分鐘**, compact bijvoorbeeld **1小時5分**, voluit **1小時5分鐘**. De eenheden hebben dezelfde vorm bij één en meer. [Unicode CLDR voor Traditioneel Chinees](https://raw.githubusercontent.com/unicode-org/cldr/main/common/main/zh_Hant.xml) · [Unicode-meervoudsvormen](https://cldr.unicode.org/index/cldr-spec/plural-rules)

| 24 uur | 12 uur | Voluit in de 24-uursles |
| --- | --- | --- |
| 00:00 | 上午12:00 | 零點 |
| 00:05 | 上午12:05 | 零點零五分 |
| 12:00 | 下午12:00 | 十二點 |
| 12:05 | 下午12:05 | 十二點零五分 |
| 17:05 | 下午5:05 | 十七點零五分 |
| 23:59 | 下午11:59 | 二十三點五十九分 |

23:55 plus 10 minuten is 00:05 op de volgende dag. 00:05 min 10 minuten is 23:55 op de vorige dag. Vanuit **台北** liggen Tokio en Seoul een uur vooruit, Hanoi en Bangkok een uur achteruit, New Delhi tweeënhalf uur achteruit en Manila heeft dezelfde lokale tijd. Londen ligt in januari acht uur en in juli zeven uur achter. De weergegeven datum, de berekening en de animatie gebruiken dezelfde peildatum. [IANA-tijdzones voor Azië](https://data.iana.org/time-zones/tzdb/asia) · [IANA-tijdzones voor Europa](https://data.iana.org/time-zones/tzdb/europe)

## App Store-concept voor Taiwan

| Veld | Voorstel |
| --- | --- |
| Appnaam | 恐龍學看鐘 |
| Ondertitel | 轉動指針，和恐龍一起學時間 |
| Promotietekst | 跟著小恐龍闖關！動手撥時針和分針、用卡片拼出時間，再挑戰火車時刻表和世界時差。 |
| Zoekwoorden | 國小數學,時間計算,指針時鐘,數位時鐘,火車時刻表,世界時差 |
| Versietekst | 現在可以用繁體中文遊玩！用卡片練習讀時鐘，再從台北出發，探索世界各地的時差。 |

**Beschrijving**

分針指著6，是幾分呢？跟著小恐龍探索10個世界，在100個關卡裡，從整點和半點開始練習讀指針式時鐘和數位時鐘。

撥動時針和分針，用卡片拼出時間，或把時鐘和時間配對。熟練以後，算算過了幾分鐘、火車和飛機幾點到，再從台北出發，比較世界各地的時間。

想再練一練？挑選想玩的題型和時間，先看範例，再照自己的步調練習。也可以幫恐龍和時鐘換上你喜歡的顏色。

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | 看看長針和短針指向哪裡 |
| Woordkaarten | 用卡片拼出時間 |
| Klok instellen | 撥動指針，調到正確的時間 |
| Wereldkaart | 和小恐龍探索10個世界 |
| Oefenmenu | 照自己的步調練習 |
| Tijdzonekaart | 從台北出發，探索世界時差 |

Voor 16 achievements en 25 ranglijsten staan conceptteksten bij de bestaande Game Center-identifiers. De termen in de vrienden- en privacyschermen volgen Apple’s Taiwanese interface. Voor ondersteuning en privacy verwijst de app naar de Engelstalige projectpagina’s. Beide URL’s gaven HTTP 200. Versies van die pagina’s in Traditioneel Chinees en definitieve App Store-screenshots zijn nog nodig voor de winkelreview. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Apple Support Taiwan](https://support.apple.com/zh-tw/101638) · [Ondersteuning](https://www.hakketjak.com/dino-time/contact/#en) · [Privacyverklaring](https://www.hakketjak.com/dino-time/privacy/#en) · [Veldlimieten App Store](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Verificatie

- De gerichte kernsuite voor Traditioneel Chinees slaagde met 13.279 controles. Ze dekt alle 1.440 kloktijden, de twintig vraagtypen over zes tijdsoorten, tijdzones in twaalf maanden en het wegvallen van een geschikte voorleesstem. De volledige kernsuite slaagde met 2.550.041 controles.
- De iOS-build bevat 581 spelteksten en drie systeemteksten in `zh-Hant.lproj`. Alle vertalingen in de bundel komen overeen met de catalogus en gebruiken dezelfde argumenttypes als de bronteksten. De winkelnaam en ondertitel tellen 5 en 13 tekens. De zoekwoorden beslaan 80 UTF-8-bytes.
- Op iPhone 18 Pro en iPad Pro 13-inch slaagden vier schermtests per toestel. Ze controleren de eerste start, taalkeuze na een herstart, terugschakelen naar de systeemtaal, goed- en foutfeedback bij de woordkaarten, de 24-uursles bij een 12-uursinstelling en tijdzones vanuit 台北 in portret en landscape. Op de iPhone zijn de woordkaarten ook visueel gecontroleerd.
- Laat een moedertaalspreker uit Taiwan de voorkeursvormen **兩點零二分**, **七點零五分** en **下午十二點** beoordelen, samen met de ouder-, privacy- en winkelteksten. Controleer de hoorbare uitspraak, VoiceOver, grote tekst en een upgrade vanaf een uitgebrachte versie op een toestel.
