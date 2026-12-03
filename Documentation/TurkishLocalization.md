# Turkse lokalisatie

In de taalkiezer staat **Türkçe**. Onder het iOS-appicoon staat **Dino ile Saat** en het startscherm heet **Dino ile Saat Öğren**. De bundel- en App Store-code is `tr`. Voor de klok, atlasdatum en voorkeursstem gebruikt de app `tr-TR`. De privacytekst in de app is Turks. De externe contactpagina en het externe privacybeleid openen in het Engels. [Apple over lokalisatiecodes](https://developer.apple.com/documentation/appstoreconnectapi/betabuildlocalization/attributes-data.dictionary)

## Kloktaal

Het Turkse basisonderwijs gebruikt *akrep* voor de kleine wijzer en *yelkovan* voor de grote wijzer. De les gebruikt het huidige uur van :00 tot en met :30. Bij *geçiyor* krijgt het huidige uur de accusatief, bijvoorbeeld *yediyi* of *dördü*. Vanaf :31 gebruikt de les *var* met de datief van het volgende uur, bijvoorbeeld *sekize* of *dörde*. De klokhint telt vanaf :00 bij *geçiyor* en *buçuk*, en tot :60 bij *var*. De kaartjes oefenen één vaste formulering per tijdstip. In een vrij antwoord zijn ook *yediyi beş dakika geçiyor* en *sekize beş dakika var* gangbaar. De app beoordeelt de gekozen kaartjes. [Turks lesprogramma](https://tymm.meb.gov.tr/ilkokul-matematik-dersi/unite/125?kod=D3.2) · [Lesmateriaal over hele, halve en kwartieren](https://matematik.eba.gov.tr/uploads/videos/mat/ema/matematik-2-115-tam-yarim-ve-ceyrek-saatler-62f275c4b775a997032534.pdf) · [Lesmateriaal over kwartieren en precieze minuten](https://img.eba.gov.tr/615/0b2/fc5/85b/25c/904/aef/906/cfe/d36/459/a00/cbd/42a/003/6150b2fc585b25c904aef906cfed36459a00cbd42a003.pdf)

| Tijd | Woordkaartjes | Uur in de hint |
| --- | --- | --- |
| 07:00 | yedi | 7 |
| 07:05 | yediyi beş geçiyor | 7 |
| 07:15 | yediyi çeyrek geçiyor | 7 |
| 07:29 | yediyi yirmi dokuz geçiyor | 7 |
| 07:30 | yedi buçuk | 7 |
| 07:31 | sekize yirmi dokuz var | 8 |
| 07:45 | sekize çeyrek var | 8 |
| 07:55 | sekize beş var | 8 |
| 23:59 | on ikiye bir var | 12 |

De 24-uursles toont bijvoorbeeld `17:05` en leest dat als *on yedi sıfır beş*. `00:00` wordt *gece yarısı*. De 12-uursstand zet `ÖÖ` of `ÖS` vóór de tijd. Als de opgave een dagdeel noemt, staat *gece*, *sabah*, *öğleden sonra* of *akşam* vóór de tijd. De grenzen volgen de dagdeelinstellingen van het spel. De eenheden blijven enkelvoudig na getallen, bijvoorbeeld *1 dakika*, *5 dakika* en *2 saat 5 dakika*. Compacte labels gebruiken `sa` en `dk`. [Unicode CLDR voor Turkse datum- en tijdnotatie](https://unicode.org/cldr/charts/50/verify/dates/tr.html)

Tijdzonevragen vertrekken uit **Ankara** (`Europe/Istanbul`). Op 15 januari loopt Atina een uur achter op Ankara. Op 15 juli tonen beide steden dezelfde tijd. Yeni Delhi ligt het hele jaar tweeënhalf uur voor. De kaart toont bijvoorbeeld `15 Ocak` en `+2,5 sa`. [Hoofdstedenlijst van het Turkse ministerie van Buitenlandse Zaken](https://www.mfa.gov.tr/data/Terminoloji/dunya-ulkelerinin-baskentleri-listesi-%28turkce-ingilizce%29-2026.pdf#page=4)

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dino ile Saat Öğren |
| Ondertitel | Çocuklar için saat oyunları |
| Zoekwoorden | akrep,yelkovan,dakika,matematik,ilkokul,alıştırma,dinozor,zaman,kadran,çeyrek,buçuk |
| Promotietekst | Dino ile 10 dünyayı keşfet! Akrep ve yelkovanı oku, saatleri kartlarla söyle ve başka şehirlerde saatin kaç olduğunu bul. |
| Versietekst | Oyun artık Türkçe! Saati kelime kartlarıyla söyle ve Ankara’dan başlayarak saat dilimlerini keşfet. |

**Beschrijving**

Dino ile saat okumayı öğren! 10 dünyada 100 seviye seni bekliyor. Analog ve dijital saatleri oku, akrep ve yelkovanı hareket ettir, saatin okunuşunu kelime kartlarıyla oluştur.

Trenin veya uçağın saat kaçta varacağını hesapla. Ankara’dan yola çık ve aynı anda farklı şehirlerde saatin neden farklı olduğunu keşfet.

Alıştırma türünü seç, örneklere bak ve kendi hızında ilerle. Dino’nu ve saatlerini sevdiğin renklerle tasarla.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Akrep ve yelkovanı oku |
| Woordkaartjes | Saatin okunuşunu kartlarla oluştur |
| Klok instellen | Saati kendin ayarla |
| Wereldkaart | Dino ile 10 dünyayı keşfet |
| Oefenmenu | Kendi hızında alıştırma yap |
| Tijdzonekaart | Saat dilimlerini keşfet |

De Game Center-concepten dekken 16 prestaties en 25 ranglijsten. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json)

## Controles

- De gerichte kernsuite (`Tools/test-dino.sh --turkish-localization`) slaagt met 1.497 controles. De gedeelde lokalisatiesuite slaagt met 145.577 controles.
- De volledige kernsuite slaagt met 2.894.188 controles.
- De gecompileerde iOS-appbundel bevat 605 Turkse spelsleutels en drie Turkse systeemteksten. De waarden komen overeen met beide broncatalogi.
- Op de iPhone-simulator toont de 24-uursles `15:59` met *on beş elli dokuz* en markeert ze dat antwoord als juist. De automatische overgang naar de volgende vraag bleef op iPhone en iPad uit binnen de testwachttijd. De volledige schermsuite staat nog open.
- Een moedertaalreview van de spelteksten en een controle van de Turkse voorleesstem op een fysiek toestel staan open.
