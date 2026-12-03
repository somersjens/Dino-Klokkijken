# Vereenvoudigd Chinees in Dino Klokkijken

De app gebruikt **简体中文** in de taalkiezer en **恐龙学看钟** onder het appicoon. Xcode en App Store Connect gebruiken `zh-Hans`, klok- en datumnotatie gebruiken `zh-Hans-CN` en de voorkeursstem is Mandarijn voor het Chinese vasteland (`zh-CN`). Een passende stem voor hetzelfde schrift kan invallen. De geschreven vraag blijft beschikbaar. [Apple’s App Store-codes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Xcode over schriften](https://developer.apple.com/documentation/xcode/choosing-localization-regions-and-scripts) · [Apple over de taal van voorleesstemmen](https://developer.apple.com/documentation/avfaudio/avspeechsynthesisvoice/language)

## Klok lezen

Bij het lezen van een wijzerklok kiest het kind eerst het huidige uur met **点** en daarna de minuten met **分**. De kaarten gebruiken **半** op het halve uur en **零** bij minuten 01 tot en met 09. Bij een heel uur volstaat de uurkaart. Om 2:02 heet het **两点零二分**. De visuele hulp wijst naar het genoemde uur en loopt vanaf 0 naar de minuutwijzer, ook vlak voor het volgende uur. Het lokale lesmateriaal onderscheidt een tijdstip (**几时几分**) van een duur (**小时** en **分钟**). [Chinees nationaal rekenprogramma](https://www.moe.gov.cn/srcsite/A26/s8001/202204/W020220420582346895190.pdf) · [Lesmateriaal uit Shanghai](https://tpd.xhedu.sh.cn/cms/app/info/doc/down.php?pAttachId=3254)

| Tijd | Woordkaarten | Minuten vanaf het genoemde uur |
| --- | --- | --- |
| 07:00 | 七点 | 0 |
| 07:01 | 七点零一分 | 1 |
| 07:05 | 七点零五分 | 5 |
| 07:14 | 七点十四分 | 14 |
| 07:15 | 七点十五分 | 15 |
| 07:16 | 七点十六分 | 16 |
| 07:20 | 七点二十分 | 20 |
| 07:25 | 七点二十五分 | 25 |
| 07:29 | 七点二十九分 | 29 |
| 07:30 | 七点半 | 30 |
| 07:31 | 七点三十一分 | 31 |
| 07:35 | 七点三十五分 | 35 |
| 07:40 | 七点四十分 | 40 |
| 07:44 | 七点四十四分 | 44 |
| 07:45 | 七点四十五分 | 45 |
| 07:46 | 七点四十六分 | 46 |
| 07:55 | 七点五十五分 | 55 |
| 07:59 | 七点五十九分 | 59 |
| 08:00 | 八点 | 0 |

**七时十五分** en **七点一刻** duiden hetzelfde tijdstip aan als **七点十五分**. Ook **七点三十分** en **七点半** komen overeen, net als **差五分八点** en **七点五十五分**. De kaarten bieden per tijdstip één constructie. Bij een klok kiezen of instellen telt het tijdstip. De app vraagt bij de kaartenles om de tijd zelf samen te stellen en leest de instructie voor.

## Digitale klok, duur en tijdzones

De digitale klok gebruikt de gekozen uurcyclus of de apparaatinstelling. De 24-uursweergave gebruikt twee cijfers voor uren en minuten. In 12-uursweergave staan **上午** of **下午** vóór de tijd. De 24-uursles vraagt het volledige uur en de exacte minuten. De aparte oefening over dagdelen gebruikt vier instelbare tijdvakken. De standaardvakken beginnen om 00:00 (**凌晨**), 06:00 (**上午**), 12:00 (**下午**) en 18:00 (**晚上**). [Chinese notatie in Unicode CLDR](https://raw.githubusercontent.com/unicode-org/cldr/main/common/main/zh.xml) · [CLDR-meervoudsvormen](https://cldr.unicode.org/index/cldr-spec/plural-rules)

| 24 uur | 12 uur | Voluit in de 24-uursles |
| --- | --- | --- |
| 00:00 | 上午12:00 | 零点 |
| 00:05 | 上午12:05 | 零点零五分 |
| 12:00 | 下午12:00 | 十二点 |
| 12:05 | 下午12:05 | 十二点零五分 |
| 17:05 | 下午5:05 | 十七点零五分 |
| 23:59 | 下午11:59 | 二十三点五十九分 |

Een duur van 65 minuten staat compact als **1小时5分** en kan worden voorgelezen als **1小时5分钟**. Klokeenheden krijgen in het Chinees dezelfde vorm bij één en meer. Bij de daggrens wordt 23:55 plus tien minuten 00:05 op de volgende dag. In omgekeerde richting wordt 00:05 min tien minuten 23:55 op de vorige dag.

De tijdzonekaart vertrekt vanuit **北京** (Beijing). Tokio en Seoul lopen een uur voor, Hanoi en Bangkok een uur achter en Manila gebruikt dezelfde tijd. New Delhi loopt tweeënhalf uur achter. Het verschil met Londen is acht uur in de winter en zeven in de zomer. Datum, berekening en replay gebruiken hetzelfde referentietijdstip. [IANA-tijdzones voor Azië](https://data.iana.org/time-zones/tzdb/asia) · [IANA-tijdzones voor Europa](https://data.iana.org/time-zones/tzdb/europe)

## Verificatie

- `Tools/test-dino.sh --simplified-chinese-localization` slaagde met 13.277 controles. De suite dekt alle 1.440 kloktijden, de twintig vraagtypen over zes tijdsoorten, de taalfallbacks en tijdzonevragen op alle niveaus in twaalf maanden. De volledige kernsuite slaagde met 2.536.760 controles.
- De iOS-build bevat 580 Chinese spelteksten en drie systeemteksten in `zh-Hans.lproj`. De winkelnaam telt 5 tekens, de ondertitel 13 en de zoekwoorden 81 UTF-8-bytes.
- Op iPhone 18 Pro en iPad Pro 13-inch slaagden vier schermtests per toestel. Ze controleren de eerste start, de opgeslagen taalkeuze en terugkeer naar de systeemtaal, de woordkaarten met goed- en foutfeedback, de 24-uursles bij een apparaat met 12-uursinstelling en de tijdzonekaart vanuit Beijing in portret en landscape. De Chinese woordkaarten zijn ook visueel gecontroleerd op de iPhone.
- Laat een moedertaalspreker van het Chinese vasteland de formuleringen voor 02:02 en 07:05, de keuze tussen 点 en 时 in de 24-uursles en de labels rond middernacht beoordelen. De stem, VoiceOver, grote tekst en een upgrade vanaf een uitgebrachte appversie staan nog open voor toestelcontrole.

## App Store-concept voor het Chinese vasteland

| Veld | Voorstel |
| --- | --- |
| Appnaam | 恐龙学看钟 |
| Ondertitel | 拨动时针和分针，学会读时间 |
| Promotietekst | 和恐龙一起闯关！拨动指针、拼出时刻，再试试火车时刻表和世界时差。 |
| Zoekwoorden | 小学数学,认识钟表,时间计算,指针钟,数字钟,时刻表,世界时差 |
| Versietekst | 现在可以用简体中文玩啦！用卡片读出时间，从北京出发探索世界时差。 |

**Beschrijving**

分针指向6，是几分呢？和小恐龙一起探索10个世界，在100个关卡里学会读指针钟和数字钟。

从整点和半点开始，试着拨动指针、用卡片拼出时刻，再给时钟和时刻配对。熟练以后，算一算过了几分钟、火车和飞机几点到，还能从北京出发比较世界各地的时间。

想再练一练？挑选喜欢的题型和时间，看示例，按自己的节奏练习。你还可以给恐龙和时钟换上自己喜欢的颜色。

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | 看看指针指向哪里 |
| Woordkaarten | 用卡片拼出时刻 |
| Klok instellen | 拨动指针，调到正确时刻 |
| Wereldkaart | 和恐龙闯过10个世界 |
| Oefenmenu | 按自己的节奏练习 |
| Tijdzonekaart | 从北京出发，探索世界时差 |

Voor alle 16 achievements en 25 ranglijstconfiguraties staan Chinese conceptteksten bij de bestaande identifiers. De app gebruikt voor ondersteuning en privacy de Engelstalige pagina’s uit de projectconfiguratie. Beide pagina’s gaven HTTP 200. Chinese webteksten en definitieve App Store-screenshots staan nog open. [Achievements](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Ondersteuning](https://www.hakketjak.com/dino-time/contact/#en) · [Privacyverklaring](https://www.hakketjak.com/dino-time/privacy/#en) · [Apple’s veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)
