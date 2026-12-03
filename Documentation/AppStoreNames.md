# App Store-metadata per taal (ASO)

Per App Store-taal: **korte naam** (homescreen + houten bord op het opstartscherm), **Name**, **Subtitle** en **Keywords** voor App Store Connect.

## Opzet

**Merk + toelichting.** Elke naam is `Merknaam: toelichting`. De merknaam is in elke taal *Dino* + het lokale woord voor klok/tijd (`Dino Time`, `Dino Klok`, `Dino-Uhr`, `Dino Reloj` …). Zo is de naam onderscheidend en bevat hij meteen een zoekwoord. Achter de dubbele punt staat de belangrijkste lokale zoekterm (*learn to tell time*, *klokkijken*, *Uhrzeit lesen lernen* …).

**Korte naam = merknaam.** Dezelfde merknaam staat op:
- het homescreen (`CFBundleDisplayName` / `CFBundleName` in `InfoPlist.xcstrings`);
- het houten bord op het opstartscherm (`dino.launch.title.firstLine` + `secondLine` in `Localizable.xcstrings`);
- de teksten voor delen en afmelden bij Game Center (`dino.friends.shareGame.message`, `dino.friends.signOutMessage`).

Al deze teksten zijn in de app bijgewerkt. Korte namen zijn maximaal 13 tekens, zodat ze op het homescreen niet worden afgekapt (controleer `Dino Orologio` en `Dino Rellotge` even op een klein iPhone-scherm).

## Limieten en regels

| Veld | Max. | Zoekgewicht |
|---|---|---|
| Name | 30 tekens | hoogst |
| Subtitle | 30 tekens | hoog |
| Keywords | 100 tekens (incl. komma's) | normaal, niet zichtbaar |
| Promotional Text | 170 | geen |
| Description / What's New | 4000 | geen |

- Alle waarden hieronder zijn gecontroleerd: Name ≤ 30, Subtitle ≤ 30, Keywords ≤ 100 (Unicode-tekens én UTF-16).
- **Keywords scheiden met komma's, zonder spaties.** Puntkomma's (`;`) zoals in de huidige lijst ziet Apple niet als scheidingsteken.
- **Geen dubbele woorden.** Een woord uit Name of Subtitle staat niet nog eens in Keywords (automatisch gecontroleerd, behalve voor ja/zh/th, die geen spaties gebruiken). Apple telt elk woord één keer en combineert woorden uit alle drie de velden zelf.
- Niet nodig in Keywords: de merknaam, `app`, `free`, de categorienaam en meervouden van woorden die er al in staan.
- **Geen "voor kinderen" in Name/Subtitle.** Volgens App Review Guideline 1.3 mogen termen als *For Kids* / *For Children* alleen in zichtbare metadata als de app in de **Kids Category** staat. Woorden als *kids/kinderen* staan daarom alleen in Keywords. Staat de app wél in de Kids Category, dan kan *voor kinderen* ook in de Subtitle.
- De VS-store indexeert ook *Spanish (Mexico)*, Canada ook *French (Canada)*. Daarom verschillen es-ES/es-MX en fr/fr-CA bewust van elkaar.

Status: ✅ in de app · 🟡 vertaling bezig · ➕ App Store-taal die de app nog niet heeft (vul de store pas in als de app ook vertaald is).

## Namen en subtitels

| Locale | Taal | | Korte naam (homescreen) | Bord regel 1 / 2 | Name | # | Subtitle | # |
|---|---|---|---|---|---|--:|---|--:|
| `en-US` | English (U.S.) | ✅ | Dino Time | Dino / Time | Dino Time: Learn to Tell Time | 29 | Clock Reading & Math Practice | 29 |
| `en-GB` | English (U.K.) | ➕ | Dino Time | Dino / Time | Dino Time: Telling the Time | 27 | Clock Reading & Maths Practice | 30 |
| `en-AU` | English (Australia) | ✅ | Dino Time | Dino / Time | Dino Time: Telling the Time | 27 | Clock Reading & Maths Practice | 30 |
| `en-CA` | English (Canada) | ✅ | Dino Time | Dino / Time | Dino Time: Learn to Tell Time | 29 | Clock Reading & Math Practice | 29 |
| `nl` | Dutch | ✅ | Dino Klok | Dino / Klok | Dino Klok: Leren Klokkijken | 27 | Tijd lezen, rekenen en oefenen | 30 |
| `de` | German | ✅ | Dino-Uhr | Dino / Uhr | Dino-Uhr: Uhrzeit lesen lernen | 30 | Rechnen mit Zeit – Lernspiel | 28 |
| `fr` | French | ✅ | Dino Horloge | Dino / Horloge | Dino Horloge : Lire l’heure | 27 | Apprendre et calculer le temps | 30 |
| `fr-CA` | French (Canada) | ✅ | Dino Horloge | Dino / Horloge | Dino Horloge : Lire l’heure | 27 | Jeu éducatif sur le temps | 25 |
| `es-ES` | Spanish (Spain) | ✅ | Dino Reloj | Dino / Reloj | Dino Reloj: Aprender la hora | 28 | Juego educativo del tiempo | 26 |
| `es-MX` | Spanish (Mexico) | ✅ | Dino Reloj | Dino / Reloj | Dino Reloj: Aprende las horas | 29 | Leer la hora y calcular tiempo | 30 |
| `pt-BR` | Portuguese (Brazil) | ✅ | Dino Relógio | Dino / Relógio | Dino Relógio: Aprender Horas | 28 | Jogo educativo sobre o tempo | 28 |
| `pt-PT` | Portuguese (Portugal) | ✅ | Dino Relógio | Dino / Relógio | Dino Relógio: Ver as Horas | 26 | Aprender e calcular o tempo | 27 |
| `it` | Italian | ✅ | Dino Orologio | Dino / Orologio | Dino Orologio: Leggere l’ora | 28 | Impara e calcola il tempo | 25 |
| `ca` | Catalan | ✅ | Dino Rellotge | Dino / Rellotge | Dino Rellotge: Aprèn l’hora | 27 | Joc educatiu sobre el temps | 27 |
| `da` | Danish | ✅ | Dino Ur | Dino / Ur | Dino Ur: Lær klokken nemt | 25 | Læringsspil om tid og regning | 29 |
| `nb` | Norwegian | ✅ | Dino Klokke | Dino / Klokke | Dino Klokke: Lær klokka enkelt | 30 | Læringsspill om tid og regning | 30 |
| `sv` | Swedish | ✅ | Dino Klocka | Dino / Klocka | Dino Klocka: Lär dig klockan | 28 | Lärospel om tid och matte | 25 |
| `fi` | Finnish | ✅ | Dino Kello | Dino / Kello | Dino Kello: Opi kellonajat | 26 | Hauska oppimispeli ajasta | 25 |
| `pl` | Polish | ✅ | Dino Zegar | Dino / Zegar | Dino Zegar: Nauka zegara | 24 | Gra edukacyjna o czasie | 23 |
| `cs` | Czech | ✅ | Dino Hodiny | Dino / Hodiny | Dino Hodiny: Kolik je hodin | 27 | Učíme se čas – výuková hra | 26 |
| `sk` | Slovak | ✅ | Dino Hodiny | Dino / Hodiny | Dino Hodiny: Koľko je hodín | 27 | Učíme sa čas – náučná hra | 25 |
| `sl` | Slovenian | ✅ | Dino Ura | Dino / Ura | Dino Ura: Učenje ure in časa | 28 | Izobraževalna igra o času | 25 |
| `hr` | Croatian | ✅ | Dino Sat | Dino / Sat | Dino Sat: Učimo koliko je sati | 30 | Edukativna igra o vremenu | 25 |
| `hu` | Hungarian | ✅ | Dinóóra | Dinó / Óra | Dinóóra: Tanuljuk az órát | 25 | Oktató játék az időről | 22 |
| `ro` | Romanian | ✅ | Dino Ceas | Dino / Ceas | Dino Ceas: Învață ceasul ușor | 29 | Joc educativ despre timp | 24 |
| `el` | Greek | ✅ | Ντίνο Ρολόι | Ντίνο / Ρολόι | Ντίνο Ρολόι: Μαθαίνω την ώρα | 28 | Εκπαιδευτικό παιχνίδι χρόνου | 28 |
| `tr` | Turkish | ✅ | Dino Saat | Dino / Saat | Dino Saat: Saat Öğrenme Oyunu | 29 | Saati okuma, zaman hesaplama | 28 |
| `ru` | Russian | ✅ | Дино Часы | Дино / Часы | Дино Часы: Учим время по часам | 30 | Обучающая игра для школы | 24 |
| `uk` | Ukrainian | ✅ | Діно Час | Діно / Час | Діно Час: Вчимо годинник | 24 | Навчальна гра для школи | 23 |
| `ar` | Arabic | ✅ | ساعة دينو | ساعة / دينو | ساعة دينو: تعلم قراءة الوقت | 27 | لعبة تعليمية عن الزمن | 21 |
| `he` | Hebrew | ✅ | שעון דינו | שעון / דינו | שעון דינו: לימוד השעה | 21 | משחק לימודי על זמן | 18 |
| `hi` | Hindi | ✅ | डीनो घड़ी | डीनो / घड़ी | डीनो घड़ी: समय देखना सीखें | 26 | मज़ेदार शैक्षिक खेल | 19 |
| `ur` | Urdu | ✅ | ڈائنو گھڑی | ڈائنو / گھڑی | ڈائنو گھڑی: وقت دیکھنا سیکھیں | 29 | دلچسپ تعلیمی کھیل | 17 |
| `bn` | Bangla | ✅ | ডিনো ঘড়ি | ডিনো / ঘড়ি | ডিনো ঘড়ি: সময় দেখা শেখো | 25 | মজার শিক্ষামূলক খেলা | 20 |
| `gu` | Gujarati | ✅ | ડિનો ઘડિયાળ | ડિનો / ઘડિયાળ | ડિનો ઘડિયાળ: સમય જોતાં શીખો | 27 | મજેદાર શૈક્ષણિક રમત | 19 |
| `mr` | Marathi | ✅ | डिनो घड्याळ | डिनो / घड्याळ | डिनो घड्याळ: वेळ बघायला शिका | 28 | मजेदार शैक्षणिक खेळ | 19 |
| `pa` | Punjabi | ✅ | ਡੀਨੋ ਘੜੀ | ਡੀਨੋ / ਘੜੀ | ਡੀਨੋ ਘੜੀ: ਸਮਾਂ ਵੇਖਣਾ ਸਿੱਖੋ | 26 | ਮਜ਼ੇਦਾਰ ਸਿੱਖਿਆ ਵਾਲੀ ਖੇਡ | 23 |
| `or` | Odia | ✅ | ଡିନୋ ଘଡ଼ି | ଡିନୋ / ଘଡ଼ି | ଡିନୋ ଘଡ଼ି: ସମୟ ଦେଖିବା ଶିଖ | 25 | ମଜାଦାର ଶିକ୍ଷାମୂଳକ ଖେଳ | 21 |
| `kn` | Kannada | ✅ | ಡೈನೋ ಗಡಿಯಾರ | ಡೈನೋ / ಗಡಿಯಾರ | ಡೈನೋ ಗಡಿಯಾರ: ಸಮಯ ನೋಡಲು ಕಲಿ | 26 | ಮೋಜಿನ ಕಲಿಕೆಯ ಆಟ | 15 |
| `ml` | Malayalam | ✅ | ഡിനോ ക്ലോക്ക് | ഡിനോ / ക്ലോക്ക് | ഡിനോ ക്ലോക്ക്: സമയം പഠിക്കാം | 28 | രസകരമായ പഠനക്കളി | 16 |
| `ta` | Tamil | ✅ | டினோ நேரம் | டினோ / நேரம் | டினோ நேரம்: கடிகாரம் கற்போம் | 28 | வேடிக்கையான கல்வி விளையாட்டு | 28 |
| `te` | Telugu | 🟡 | డైనో సమయం | డైనో / సమయం | డైనో సమయం: గడియారం నేర్చుకో | 27 | సరదా విద్యా ఆట | 14 |
| `ja` | Japanese | ✅ | ディノのとけい | ディノの / とけい | ディノのとけい：時計の読み方を学ぼう | 18 | 時間の計算もできる知育ゲーム | 14 |
| `ko` | Korean | ✅ | 디노 시계 | 디노 / 시계 | 디노 시계: 시계 보는 법 배우기 | 18 | 재미있는 시간 학습 게임 | 13 |
| `zh-Hans` | Chinese (Simplified) | ✅ | 恐龙学看钟 | 恐龙 / 学看钟 | 恐龙学看钟：认识钟表与时间 | 13 | 趣味时钟益智游戏 | 8 |
| `zh-Hant` | Chinese (Traditional) | ✅ | 恐龍學看鐘 | 恐龍 / 學看鐘 | 恐龍學看鐘：認識時鐘與時間 | 13 | 趣味時鐘益智遊戲 | 8 |
| `id` | Indonesian | ➕ | Dino Jam | Dino / Jam | Dino Jam: Belajar Membaca Jam | 29 | Game edukasi tentang waktu | 26 |
| `ms` | Malay | ✅ | Jam Dino | Jam / Dino | Jam Dino: Belajar Baca Jam | 26 | Baca jam dan kira masa | 22 |
| `th` | Thai | ➕ | นาฬิกาดีโน่ | นาฬิกา / ดีโน่ | นาฬิกาดีโน่: ฝึกดูเวลา | 22 | เกมการศึกษาเรื่องเวลา | 21 |
| `vi` | Vietnamese | ✅ | Dino Đồng Hồ | Dino / Đồng Hồ | Dino Đồng Hồ: Học xem giờ | 25 | Trò chơi giáo dục về thời gian | 30 |

## Keywords

Kopieer de waarde tussen de backticks rechtstreeks naar App Store Connect.

| Locale | Keywords | # |
|---|---|--:|
| `en-US` | `kids,telling,analog,digital,minutes,hours,dinosaur,school,timezone,duration,quarter,half,game` | 93 |
| `en-GB` | `kids,learn,tell,analogue,digital,minutes,hours,dinosaur,school,timezone,duration,quarter,half,past` | 98 |
| `en-AU` | `kids,learn,tell,analogue,digital,minutes,hours,dinosaur,school,timezone,duration,quarter,half,past` | 98 |
| `en-CA` | `kids,telling,analogue,analog,digital,minutes,hours,dinosaur,school,timezone,duration,quarter` | 92 |
| `nl` | `kinderen,uur,minuten,kwartier,kwart,half,analoog,digitaal,school,spel,dinosaurus,tijdzone,duur,groep` | 100 |
| `de` | `kinder,analog,digital,minuten,stunden,viertel,halb,mathe,üben,grundschule,dinosaurier,zeitzone,dauer` | 100 |
| `fr` | `enfant,jeu,heures,minutes,quart,demie,analogique,numérique,maths,école,CP,CE1,dinosaure,fuseau,durée` | 100 |
| `fr-CA` | `enfant,apprendre,heures,minutes,quart,demie,analogique,numérique,maths,école,dinosaure,fuseau,durée` | 99 |
| `es-ES` | `niños,horas,minutos,cuarto,media,analógico,digital,matemáticas,colegio,primaria,dinosaurio,zona` | 95 |
| `es-MX` | `niños,juego,minutos,cuarto,media,analógico,digital,matemáticas,escuela,primaria,dinosaurio,zona` | 95 |
| `pt-BR` | `crianças,hora,minutos,ler,analógico,digital,matemática,escola,dinossauro,fuso,horário,ponteiros` | 95 |
| `pt-PT` | `crianças,jogo,hora,minutos,ler,analógico,digital,matemática,escola,dinossauro,fuso,horário,ponteiros` | 100 |
| `it` | `bambini,gioco,ore,minuti,quarto,analogico,digitale,matematica,scuola,dinosauro,fuso,orario,lancette` | 99 |
| `ca` | `nens,hores,minuts,quart,analògic,digital,matemàtiques,escola,primària,dinosaure,fus,horari,llegir` | 97 |
| `da` | `børn,klokke,timer,minutter,kvarter,halv,analog,digital,matematik,dinosaur,tidszone,øve,skole,urskive` | 100 |
| `nb` | `barn,klokken,ur,timer,minutter,kvart,halv,analog,digital,matematikk,dinosaur,tidssone,øve,skole` | 95 |
| `sv` | `barn,timmar,minuter,kvart,halv,analog,digital,matematik,räkna,dinosaurie,tidszon,skola,lågstadiet` | 97 |
| `fi` | `lapset,aika,kellonaika,tunnit,minuutit,vartti,analoginen,digitaalinen,matematiikka,koulu,dinosaurus` | 99 |
| `pl` | `dzieci,godziny,minuty,kwadrans,wpół,analogowy,cyfrowy,matematyka,szkoła,dinozaur,strefa,czasowa` | 95 |
| `cs` | `děti,hodina,minuty,čtvrt,půl,analogové,digitální,matematika,škola,prvňáček,dinosaurus,pásmo,ručičky` | 99 |
| `sk` | `deti,hodina,minúty,štvrť,pol,analógové,digitálne,matematika,škola,prváčik,dinosaurus,pásmo,ručičky` | 98 |
| `sl` | `otroci,koliko,minute,četrt,pol,analogna,digitalna,matematika,šola,vaje,dinozaver,časovni,pas,kazalci` | 100 |
| `hr` | `djeca,vrijeme,minute,četvrt,pola,analogni,digitalni,matematika,škola,vježba,dinosaur,zona,kazaljke` | 98 |
| `hu` | `gyerek,óra,idő,perc,negyed,fél,analóg,digitális,matek,iskola,gyakorlás,dinoszaurusz,időzóna,mutató` | 98 |
| `ro` | `copii,ora,ore,minute,sfert,jumătate,analog,digital,matematică,școală,dinozaur,fus,orar,durată` | 93 |
| `el` | `dino,παιδιά,ώρες,λεπτά,τέταρτο,μισή,αναλογικό,ψηφιακό,μαθηματικά,δημοτικό,δεινόσαυρος,ζώνη,δείκτες` | 98 |
| `tr` | `çocuk,dakika,çeyrek,buçuk,analog,dijital,matematik,okul,ilkokul,dinozor,dilimi,süre,akrep,yelkovan` | 98 |
| `ru` | `dino,дети,минуты,четверть,половина,аналоговые,цифровые,математика,динозавр,пояс,стрелки,который,час` | 99 |
| `uk` | `dino,діти,години,хвилини,чверть,половина,аналоговий,цифровий,математика,динозавр,пояс,стрілки,котра` | 99 |
| `ar` | `dino,أطفال,ساعات,دقائق,ربع,نصف,عقارب,رقمية,تناظرية,رياضيات,مدرسة,روضة,تمارين,ديناصور,توقيت,مدة` | 94 |
| `he` | `dino,ילדים,שעות,דקות,רבע,חצי,מחוגים,דיגיטלי,אנלוגי,חשבון,מתמטיקה,כיתה,גן,תרגול,דינוזאור,משך,לקרוא` | 97 |
| `hi` | `dino,बच्चे,बच्चों,घंटे,मिनट,सवा,साढ़े,पौने,डिजिटल,एनालॉग,गणित,स्कूल,अभ्यास,डायनासोर,टाइम,क्लॉक` | 94 |
| `ur` | `dino,بچے,بچوں,گھنٹے,منٹ,سوا,ساڑھے,پونے,ڈیجیٹل,اینالاگ,ریاضی,اسکول,مشق,ڈائنوسار,ٹائم,کلاک` | 88 |
| `bn` | `dino,শিশু,বাচ্চা,ঘণ্টা,মিনিট,সোয়া,সাড়ে,পৌনে,ডিজিটাল,অ্যানালগ,গণিত,স্কুল,অনুশীলন,ডাইনোসর,টাইম,ক্লক` | 99 |
| `gu` | `dino,બાળકો,કલાક,મિનિટ,સવા,સાડા,પોણા,ડિજિટલ,એનાલોગ,ગણિત,શાળા,પ્રેક્ટિસ,ડાયનાસોર,ટાઇમ,ક્લોક` | 89 |
| `mr` | `dino,मुले,मुलांसाठी,तास,मिनिटे,सव्वा,साडे,पावणे,डिजिटल,ॲनालॉग,गणित,शाळा,सराव,डायनासोर,टाइम,क्लॉक` | 96 |
| `pa` | `dino,ਬੱਚੇ,ਘੰਟੇ,ਮਿੰਟ,ਸਵਾ,ਸਾਢੇ,ਪੌਣੇ,ਡਿਜੀਟਲ,ਐਨਾਲਾਗ,ਗਣਿਤ,ਸਕੂਲ,ਅਭਿਆਸ,ਡਾਇਨਾਸੌਰ,ਟਾਈਮ,ਕਲਾਕ` | 82 |
| `or` | `dino,ପିଲା,ଘଣ୍ଟା,ମିନିଟ,ସାଢ଼େ,ଡିଜିଟାଲ,ଆନାଲଗ,ଗଣିତ,ସ୍କୁଲ,ଅଭ୍ୟାସ,ଡାଇନୋସର,ଟାଇମ,କ୍ଲକ` | 77 |
| `kn` | `dino,ಮಕ್ಕಳು,ಗಂಟೆ,ನಿಮಿಷ,ಕಾಲು,ಅರ್ಧ,ಡಿಜಿಟಲ್,ಅನಲಾಗ್,ಗಣಿತ,ಶಾಲೆ,ಅಭ್ಯಾಸ,ಡೈನೋಸಾರ್,ಟೈಮ್,ಕ್ಲಾಕ್` | 85 |
| `ml` | `dino,കുട്ടികൾ,മണിക്കൂർ,മിനിറ്റ്,കാൽ,അര,ഡിജിറ്റൽ,അനലോഗ്,ഗണിതം,സ്കൂൾ,പരിശീലനം,ദിനോസർ,ഘടികാരം,നോക്കാൻ` | 98 |
| `ta` | `dino,குழந்தைகள்,மணி,நிமிடம்,கால்,அரை,டிஜிட்டல்,அனலாக்,கணக்கு,பள்ளி,பயிற்சி,டைனோசர்,டைம்,கிளாக்` | 94 |
| `te` | `dino,పిల్లలు,గంటలు,నిమిషాలు,పావు,అర,డిజిటల్,అనలాగ్,గణితం,బడి,స్కూల్,సాధన,డైనోసార్,టైమ్,క్లాక్,చూడటం` | 99 |
| `ja` | `dino,恐竜,子供,何時,分,長針,短針,アナログ,デジタル,算数,小学生,1年生,2年生,幼児,練習,時差,勉強` | 58 |
| `ko` | `공룡,어린이,시각,몇시,분,수학,초등,1학년,2학년,연습,시차,시침,분침` | 40 |
| `zh-Hans` | `dino,儿童,看时间,几点,钟点,分钟,整点,半点,刻钟,模拟,数字时钟,数学,小学,一年级,幼儿,练习,时差,早教` | 59 |
| `zh-Hant` | `dino,兒童,看時間,幾點,鐘點,分鐘,整點,半點,刻鐘,指針,數位時鐘,數學,小學,一年級,幼兒,練習,時差,早教` | 59 |
| `id` | `anak,pukul,menit,seperempat,setengah,analog,digital,matematika,SD,TK,latihan,dinosaurus,zona,kurang` | 99 |
| `ms` | `minit,suku,setengah,analog,digital,matematik,sekolah,dinosaur,zon,waktu,jarum,latihan` | 85 |
| `th` | `dino,ไดโนเสาร์,เด็ก,บอกเวลา,นาที,ชั่วโมง,อนาล็อก,ดิจิทัล,คณิตศาสตร์,ประถม,อนุบาล,เขตเวลา,ฝึกหัด` | 95 |
| `vi` | `cộng trừ,kim phút,rưỡi,toán,tiểu học,luyện tập,khủng long,múi giờ` | 65 |

## Betekenis (Name / Subtitle)

| Locale | Betekenis |
|---|---|
| `nl` | Dino Klok: klokkijken leren / Tijd lezen, rekenen en oefenen |
| `de` | Dino-klok: kloktijd leren lezen / Rekenen met tijd – leerspel |
| `fr` | Dino Klok: de tijd lezen / Tijd leren en berekenen |
| `fr-CA` | Dino Klok: de tijd lezen / Leerspel over tijd |
| `es-ES` | Dino Klok: de tijd leren / Leerspel over tijd |
| `es-MX` | Dino Klok: leer de uren / Klokkijken en tijd berekenen |
| `pt-BR` | Dino Klok: uren leren / Leerspel over tijd |
| `pt-PT` | Dino Klok: klokkijken / Tijd leren en berekenen |
| `it` | Dino Klok: de tijd lezen / Leer en bereken de tijd |
| `ca` | Dino Klok: leer de tijd / Leerspel over tijd |
| `da` | Dino Klok: leer makkelijk klokkijken / Leerspel over tijd en rekenen |
| `nb` | Dino Klok: leer makkelijk klokkijken / Leerspel over tijd en rekenen |
| `sv` | Dino Klok: leer klokkijken / Leerspel over tijd en rekenen |
| `fi` | Dino Klok: leer de kloktijden / Leuk leerspel over tijd |
| `pl` | Dino Klok: klok leren / Leerspel over tijd |
| `cs` | Dino Klok: hoe laat is het? / We leren de tijd – leerspel |
| `sk` | Dino Klok: hoe laat is het? / We leren de tijd – leerspel |
| `sl` | Dino Klok: klok en tijd leren / Leerspel over tijd |
| `hr` | Dino Klok: we leren hoe laat het is / Leerspel over tijd |
| `hu` | Dino-klok: we leren de klok / Leerspel over tijd |
| `ro` | Dino Klok: leer makkelijk klokkijken / Leerspel over tijd |
| `el` | Dino Klok: ik leer de tijd / Leerspel over tijd |
| `tr` | Dino Klok: klokkijkspel / Klok lezen, tijd berekenen |
| `ru` | Dino Klok: tijd leren op de klok / Leerspel voor school |
| `uk` | Dino Tijd: we leren de klok / Leerspel voor school |
| `ar` | Dino's klok: leer de tijd lezen / Leerspel over tijd |
| `he` | Dino's klok: de tijd leren / Leerspel over tijd |
| `hi` | Dino Klok: leer klokkijken / Leuk leerspel |
| `ur` | Dino Klok: leer klokkijken / Leuk leerspel |
| `bn` | Dino Klok: leer klokkijken / Leuk leerspel |
| `gu` | Dino Klok: leer klokkijken / Leuk leerspel |
| `mr` | Dino Klok: leer klokkijken / Leuk leerspel |
| `pa` | Dino Klok: leer klokkijken / Leuk leerspel |
| `or` | Dino Klok: leer klokkijken / Leuk leerspel |
| `kn` | Dino Klok: leer klokkijken / Leuk leerspel |
| `ml` | Dino Klok: laten we de tijd leren / Leuk leerspel |
| `ta` | Dino Tijd: laten we de klok leren / Leuk leerspel |
| `te` | Dino Tijd: leer de klok / Leuk leerspel |
| `ja` | Dino's klok: leer de klok lezen / Leerspel, ook tijd rekenen |
| `ko` | Dino Klok: leer klokkijken / Leuk tijd-leerspel |
| `zh-Hans` | Dino leert klokkijken: klok en tijd herkennen / Leuk klok-denkspel |
| `zh-Hant` | idem |
| `id` | Dino Klok: klok leren lezen / Leerspel over tijd |
| `ms` | Dino Klok: klok leren lezen / Kloklezen en tijdrekenen |
| `th` | Dino's klok: klokkijken oefenen / Leerspel over tijd |
| `vi` | Dino Klok: leer klokkijken / Leerspel over tijd |

## Nog te doen / nalezen

- **Indische talen, Thai, Koreaans, Japans en Chinees**: laat ze nalezen door een moedertaalspreker, vooral de keywords. Bij deze markten weet ik het minst zeker welke termen het meest gezocht worden.
- Na een paar weken in App Store Connect (*App Analytics → Sources → App Store Search*) kijken welke termen verkeer opleveren, en zwakke keywords vervangen.
- **en-GB, id, th, vi** zitten nog niet in de app.
