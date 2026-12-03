# App Store-metadata per taal (ASO)

Alle App Store-velden staan per taal in [`AppStore/`](AppStore/), met per veld een kopieerblok. Alles staat ook in één bestand: [`AppStore/metadata.json`](AppStore/metadata.json).

## Opzet

**Merk + toelichting.** Elke App Store-naam is `Merknaam: toelichting`. De merknaam is *Dino* + het lokale woord voor klok/tijd (`Dino Time`, `Dino Klok`, `Dino-Uhr` …). Daarmee is hij onderscheidend en bevat hij meteen een zoekwoord. Achter de dubbele punt staat de belangrijkste lokale zoekterm.

**Korte naam = merknaam**, overal in de app hetzelfde:
- homescreen: `CFBundleDisplayName` / `CFBundleName` in `InfoPlist.xcstrings`;
- houten bord op het opstartscherm: `dino.launch.title.firstLine` + `secondLine`;
- teksten voor delen en afmelden bij Game Center.

## Limieten en regels

| Veld | Max. | Telt mee voor zoeken |
|---|---|---|
| Name | 30 | ja, zwaarst |
| Subtitle | 30 | ja |
| Keywords | 100 (incl. komma's) | ja |
| Promotional Text | 170 | nee (op elk moment te wijzigen zonder review) |
| Description | 4000 | nee |
| What's New | 4000 | nee |

- Alles is automatisch gecontroleerd op deze limieten (Unicode-tekens én UTF-16).
- Keywords zijn **komma-gescheiden zonder spaties** en bevatten geen woorden die al in Name of Subtitle staan. Die controle werkt niet voor ja, zh en th, omdat die talen geen spaties gebruiken.
- **Geen "voor kinderen" in zichtbare tekst** (App Review Guideline 1.3, tenzij de app in de Kids Category staat). Woorden als *kids* staan alleen in Keywords.
- De VS-store indexeert ook es-MX en Canada ook fr-CA, daarom verschillen die bewust.
- De beschrijving is een ingekorte versie (± 1.900 tekens in het Engels) van de oorspronkelijke tekst. De volledige tekst zou in het Duits, Frans en Grieks boven de 4.000 tekens uitkomen. Inhoudelijk ontbreekt er niets.

## Overzicht

| Locale | Taal | Homescreen | Name | Subtitle |
|---|---|---|---|---|
| [`en-US`](AppStore/en-US.md) | English (U.S.) | Dino Time | Dino Time: Learn to Tell Time | Clock Reading & Math Practice |
| [`en-GB`](AppStore/en-GB.md) | English (U.K.) | Dino Time | Dino Time: Telling the Time | Clock Reading & Maths Practice |
| [`en-AU`](AppStore/en-AU.md) | English (Australia) | Dino Time | Dino Time: Telling the Time | Clock Reading & Maths Practice |
| [`en-CA`](AppStore/en-CA.md) | English (Canada) | Dino Time | Dino Time: Learn to Tell Time | Clock Reading & Math Practice |
| [`nl`](AppStore/nl.md) | Dutch | Dino Klok | Dino Klok: Leren Klokkijken | Tijd lezen, rekenen en oefenen |
| [`de`](AppStore/de.md) | German | Dino-Uhr | Dino-Uhr: Uhrzeit lesen lernen | Rechnen mit Zeit – Lernspiel |
| [`fr`](AppStore/fr.md) | French | Dino Horloge | Dino Horloge : Lire l’heure | Apprendre et calculer le temps |
| [`fr-CA`](AppStore/fr-CA.md) | French (Canada) | Dino Horloge | Dino Horloge : Lire l’heure | Jeu éducatif sur le temps |
| [`es-ES`](AppStore/es-ES.md) | Spanish (Spain) | Dino Reloj | Dino Reloj: Aprender la hora | Juego educativo del tiempo |
| [`es-MX`](AppStore/es-MX.md) | Spanish (Mexico) | Dino Reloj | Dino Reloj: Aprende las horas | Leer la hora y calcular tiempo |
| [`pt-BR`](AppStore/pt-BR.md) | Portuguese (Brazil) | Dino Relógio | Dino Relógio: Aprender Horas | Jogo educativo sobre o tempo |
| [`pt-PT`](AppStore/pt-PT.md) | Portuguese (Portugal) | Dino Relógio | Dino Relógio: Ver as Horas | Aprender e calcular o tempo |
| [`it`](AppStore/it.md) | Italian | Dino Orologio | Dino Orologio: Leggere l’ora | Impara e calcola il tempo |
| [`ca`](AppStore/ca.md) | Catalan | Dino Rellotge | Dino Rellotge: Aprèn l’hora | Joc educatiu sobre el temps |
| [`da`](AppStore/da.md) | Danish | Dino Ur | Dino Ur: Lær klokken nemt | Læringsspil om tid og regning |
| [`nb`](AppStore/nb.md) | Norwegian | Dino Klokke | Dino Klokke: Lær klokka enkelt | Læringsspill om tid og regning |
| [`sv`](AppStore/sv.md) | Swedish | Dino Klocka | Dino Klocka: Lär dig klockan | Lärospel om tid och matte |
| [`fi`](AppStore/fi.md) | Finnish | Dino Kello | Dino Kello: Opi kellonajat | Hauska oppimispeli ajasta |
| [`pl`](AppStore/pl.md) | Polish | Dino Zegar | Dino Zegar: Nauka zegara | Gra edukacyjna o czasie |
| [`cs`](AppStore/cs.md) | Czech | Dino Hodiny | Dino Hodiny: Kolik je hodin | Učíme se čas – výuková hra |
| [`sk`](AppStore/sk.md) | Slovak | Dino Hodiny | Dino Hodiny: Koľko je hodín | Učíme sa čas – náučná hra |
| [`sl`](AppStore/sl.md) | Slovenian | Dino Ura | Dino Ura: Učenje ure in časa | Izobraževalna igra o času |
| [`hr`](AppStore/hr.md) | Croatian | Dino Sat | Dino Sat: Učimo koliko je sati | Edukativna igra o vremenu |
| [`hu`](AppStore/hu.md) | Hungarian | Dinóóra | Dinóóra: Tanuljuk az órát | Oktató játék az időről |
| [`ro`](AppStore/ro.md) | Romanian | Dino Ceas | Dino Ceas: Învață ceasul ușor | Joc educativ despre timp |
| [`el`](AppStore/el.md) | Greek | Ντίνο Ρολόι | Ντίνο Ρολόι: Μαθαίνω την ώρα | Εκπαιδευτικό παιχνίδι χρόνου |
| [`tr`](AppStore/tr.md) | Turkish | Dino Saat | Dino Saat: Saat Öğrenme Oyunu | Saati okuma, zaman hesaplama |
| [`ru`](AppStore/ru.md) | Russian | Дино Часы | Дино Часы: Учим время по часам | Обучающая игра для школы |
| [`uk`](AppStore/uk.md) | Ukrainian | Діно Час | Діно Час: Вчимо годинник | Навчальна гра для школи |
| [`ar`](AppStore/ar.md) | Arabic | ساعة دينو | ساعة دينو: تعلم قراءة الوقت | لعبة تعليمية عن الزمن |
| [`he`](AppStore/he.md) | Hebrew | שעון דינו | שעון דינו: לימוד השעה | משחק לימודי על זמן |
| [`hi`](AppStore/hi.md) | Hindi | डीनो घड़ी | डीनो घड़ी: समय देखना सीखें | मज़ेदार शैक्षिक खेल |
| [`ur`](AppStore/ur.md) | Urdu | ڈائنو گھڑی | ڈائنو گھڑی: وقت دیکھنا سیکھیں | دلچسپ تعلیمی کھیل |
| [`bn`](AppStore/bn.md) | Bangla | ডিনো ঘড়ি | ডিনো ঘড়ি: সময় দেখা শেখো | মজার শিক্ষামূলক খেলা |
| [`gu`](AppStore/gu.md) | Gujarati | ડિનો ઘડિયાળ | ડિનો ઘડિયાળ: સમય જોતાં શીખો | મજેદાર શૈક્ષણિક રમત |
| [`mr`](AppStore/mr.md) | Marathi | डिनो घड्याळ | डिनो घड्याळ: वेळ बघायला शिका | मजेदार शैक्षणिक खेळ |
| [`pa`](AppStore/pa.md) | Punjabi | ਡੀਨੋ ਘੜੀ | ਡੀਨੋ ਘੜੀ: ਸਮਾਂ ਵੇਖਣਾ ਸਿੱਖੋ | ਮਜ਼ੇਦਾਰ ਸਿੱਖਿਆ ਵਾਲੀ ਖੇਡ |
| [`or`](AppStore/or.md) | Odia | ଡିନୋ ଘଡ଼ି | ଡିନୋ ଘଡ଼ି: ସମୟ ଦେଖିବା ଶିଖ | ମଜାଦାର ଶିକ୍ଷାମୂଳକ ଖେଳ |
| [`kn`](AppStore/kn.md) | Kannada | ಡೈನೋ ಗಡಿಯಾರ | ಡೈನೋ ಗಡಿಯಾರ: ಸಮಯ ನೋಡಲು ಕಲಿ | ಮೋಜಿನ ಕಲಿಕೆಯ ಆಟ |
| [`ml`](AppStore/ml.md) | Malayalam | ഡിനോ ക്ലോക്ക് | ഡിനോ ക്ലോക്ക്: സമയം പഠിക്കാം | രസകരമായ പഠനക്കളി |
| [`ta`](AppStore/ta.md) | Tamil | டினோ நேரம் | டினோ நேரம்: கடிகாரம் கற்போம் | வேடிக்கையான கல்வி விளையாட்டு |
| [`te`](AppStore/te.md) | Telugu | డైనో సమయం | డైనో సమయం: గడియారం నేర్చుకో | సరదా విద్యా ఆట |
| [`ja`](AppStore/ja.md) | Japanese | ディノのとけい | ディノのとけい：時計の読み方を学ぼう | 時間の計算もできる知育ゲーム |
| [`ko`](AppStore/ko.md) | Korean | 디노 시계 | 디노 시계: 시계 보는 법 배우기 | 재미있는 시간 학습 게임 |
| [`zh-Hans`](AppStore/zh-Hans.md) | Chinese (Simplified) | 恐龙学看钟 | 恐龙学看钟：认识钟表与时间 | 趣味时钟益智游戏 |
| [`zh-Hant`](AppStore/zh-Hant.md) | Chinese (Traditional) | 恐龍學看鐘 | 恐龍學看鐘：認識時鐘與時間 | 趣味時鐘益智遊戲 |
| [`id`](AppStore/id.md) | Indonesian | Dino Jam | Dino Jam: Belajar Membaca Jam | Game edukasi tentang waktu |
| [`ms`](AppStore/ms.md) | Malay | Jam Dino | Jam Dino: Belajar Baca Jam | Permainan didik tentang masa |
| [`th`](AppStore/th.md) | Thai | นาฬิกาดีโน่ | นาฬิกาดีโน่: ฝึกดูเวลา | เกมการศึกษาเรื่องเวลา |
| [`vi`](AppStore/vi.md) | Vietnamese | Dino Đồng Hồ | Dino Đồng Hồ: Học Xem Giờ | Trò chơi giáo dục về thời gian |
| [`fil`](AppStore/fil.md) | Filipino | Dino Orasan | Dino Orasan: Basahin ang Oras | Matuto, magsanay at magkuwenta |
| [`sr`](AppStore/sr.md) | Serbian (app) | Дино Сат | Дино Сат: Учимо колико је сати | Едукативна игра о времену |

`en-GB` bestaat alleen als App Store-taal; de app zelf gebruikt daar `en`. Filipino (`fil`) is beschikbaar in de taalkiezer als Filipino. Servisch (`sr`) is beschikbaar in de taalkiezer als **Српски**. Apple biedt Servisch niet aan als taal voor productpagina’s in App Store Connect. De Servische winkelteksten zijn conceptteksten. [App Store-localisaties](https://developer.apple.com/help/app-store-connect/reference/app-information/app-store-localizations/)

## Nalezen
- Laat moedertaalsprekers vooral de keywords van de Indische talen, Thai, Koreaans, Japans en Chinees nalezen.
- Kijk na een paar weken in *App Analytics → Sources → App Store Search* welke termen verkeer opleveren, en vervang zwakke keywords.
