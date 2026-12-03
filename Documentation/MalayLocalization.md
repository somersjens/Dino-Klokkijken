# Maleise lokalisatie

De app toont **Bahasa Melayu** in de taalkiezer en **Jam Dino** op het beginscherm. De Xcode-bundel en App Store gebruiken `ms`. Tijd, datum en stemvoorkeur gebruiken `ms-MY`. De doelgroep is Maleisië, met Bahasa Melayu in Rumi-schrift. [Apple over localecodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md)

## Kloktaal

De wijzerles gebruikt *pukul* voor een tijdstip en *jam* voor een tijdsduur. Het eerste kaartje noemt het huidige uur. Het volgende kaartje geeft het aantal minuten, met *suku* op :15 en *setengah* op :30. Op het hele uur verschijnt alleen de rij voor *pukul*. Ook na het halve uur telt de klokhint de minuten vanaf het huidige uur. 07:45 wordt *pukul tujuh empat puluh lima minit*. De woordkaartjes oefenen één vaste formulering per tijdstip. *Lima belas minit* en *tiga puluh minit* zijn voluit geschreven alternatieven voor de kwartier- en halfuurkaartjes. De 24-uursles gebruikt de volledige uuraanduiding en leest de minuten als een getal met *minit*. [KSSR Matematik Tahun 2 over het lezen van tijd](https://ecentral.my/wp-content/uploads/2024/09/DOKUMEN-PENJAJARAN_KSSR-MATEMATIK-TAHAP-1_EDISI-3-compressed.pdf#page=33) · [Oefenmateriaal met kwart en half](https://systempublications.com.my/S.Classroom26/Tahun2/MM/Jwp_MM_thn2.pdf#page=7)

| Tijd | Woordkaartjes |
| --- | --- |
| 07:00 | pukul tujuh |
| 07:01 | pukul tujuh satu minit |
| 07:05 | pukul tujuh lima minit |
| 07:14 | pukul tujuh empat belas minit |
| 07:15 | pukul tujuh suku |
| 07:16 | pukul tujuh enam belas minit |
| 07:20 | pukul tujuh dua puluh minit |
| 07:25 | pukul tujuh dua puluh lima minit |
| 07:29 | pukul tujuh dua puluh sembilan minit |
| 07:30 | pukul tujuh setengah |
| 07:31 | pukul tujuh tiga puluh satu minit |
| 07:35 | pukul tujuh tiga puluh lima minit |
| 07:40 | pukul tujuh empat puluh minit |
| 07:44 | pukul tujuh empat puluh empat minit |
| 07:45 | pukul tujuh empat puluh lima minit |
| 07:46 | pukul tujuh empat puluh enam minit |
| 07:55 | pukul tujuh lima puluh lima minit |
| 07:59 | pukul tujuh lima puluh sembilan minit |
| 08:00 | pukul lapan |

De digitale klok gebruikt de iOS-notatie voor Maleisië in het gekozen 12- of 24-uursformaat. Bij aantallen blijven woorden als *minit*, *bintang* en *rakan* gelijk. Voor de vier spelkeuzes gelden standaard *pagi* van 01:00 tot 11:59, *tengah hari* van 12:00 tot 13:59, *petang* van 14:00 tot 18:59 en *malam* van 19:00 tot 00:59. Bij het uitspreken van 00:00–00:59 gebruikt de standaardles *tengah malam*, dat in de dagdeeloefening tot *malam* behoort. Ouders kunnen de grenzen aanpassen. [Dewan Bahasa dan Pustaka over dagdelen](https://prpm.dbp.gov.my/Cari1?d=175768&keyword=petang) · [Unicode CLDR voor datums en tijden](https://unicode.org/cldr/charts/50/verify/dates/ms.html) · [CLDR voor Maleise aantallen](https://unicode.org/cldr/charts/50/verify/numbers/ms.html)

| Tijd | 24-uursles | Dagdeel |
| --- | --- | --- |
| 00:00 | pukul dua belas tengah malam | tengah malam |
| 00:05 | pukul dua belas lima minit tengah malam | tengah malam |
| 12:00 | pukul dua belas | tengah hari |
| 12:05 | pukul dua belas lima minit | tengah hari |
| 17:05 | pukul tujuh belas lima minit | petang |
| 23:59 | pukul dua puluh tiga lima puluh sembilan minit | malam |

De tijdzoneles vertrekt uit Kuala Lumpur (`Asia/Kuala_Lumpur`, UTC+8). Bangkok ligt een uur achter, Tokio een uur voor en Darwin anderhalf uur voor. Voor bestemmingen met zomertijd gebruikt de berekening de datum die op de kaart staat. [Maleisische standaardtijd](https://lom.agc.gov.my/ilims/upload/portal/akta/outputaktap/687_BI/Act%20675%20BI_unlocked.pdf#page=7)

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Naam | Jam Dino: Belajar Baca Jam |
| Ondertitel | Baca jam dan kira masa |
| Zoekwoorden | minit,suku,setengah,analog,digital,matematik,sekolah,dinosaur,zon,waktu,jarum,latihan |
| Promotietekst | Putar jarum jam, bina ayat waktu dengan kad dan terokai sepuluh dunia bersama Dino. |
| Versietekst | Kini dalam Bahasa Melayu! Sebut suku dan setengah jam, baca waktu dalam format 24 jam dan terokai zon waktu dari Kuala Lumpur. |

Belajar membaca jam bersama Dino. Terokai sepuluh dunia dan selesaikan 100 tahap. Baca jarum jam, tetapkan waktu yang betul dan pilih kad untuk membina ayat waktu.

Kira waktu ketibaan kereta api dan kapal terbang. Bermula di Kuala Lumpur, cari waktu di bandar lain dan lihat perubahan waktu pada peta.

Berlatih mengikut rentak sendiri. Lihat contoh apabila memerlukan bantuan dan hias Dino serta jam dengan warna pilihan kamu.

Bijschriften voor screenshots

- Baca jarum jam
- Bina ayat waktu dengan kad
- Terokai zon waktu dari Kuala Lumpur

De Game Center-configuratie bevat Maleise conceptteksten voor 25 ranglijsten en 16 prestaties. Beschikbaarheid voor deze onderdelen vraagt bevestiging in App Store Connect. Externe privacy- en contactlinks openen de Engelse pagina. [Ranglijsten](GameCenterLeaderboards.json) · [Prestaties](GameCenterAchievements.json)

## Verificatie

- Xcode compileerde alle 609 Maleise spelteksten en 3 iOS-systeemteksten. De vertalingen behouden de opmaakargumenten van de bronzinnen.
- `Tools/test-dino.sh --malay-localization` slaagde in een vaste kopie van de bron met 14.127 controles, waaronder alle 1.440 tijdstippen, de woordkaartjes, de dagdelen en tijdzoneverschillen met winter- en zomerdatums.
- De simulatorbuild van de app en de UI-tests slaagde in een tijdelijke projectkopie met de eerder gebouwde grafische assets. De appbundel bevat `ms.lproj` en toont **Jam Dino** als appnaam.
- De uitvoering van de UI-tests staat open. De iPhone- en iPad-simulator bleven tijdens het opstarten bij de datamigratie hangen en Xcode vond geen beschikbaar testtoestel.

## Nog te beoordelen

Laat een Maleisische moedertaalspreker de lesvoorbeelden beoordelen, met aandacht voor 07:45, het hardop lezen van 24-uursnotatie en de plaats van *tengah malam* bij 00:05. Controleer de uitspraak en VoiceOver op een toestel met een Maleise stem. De app kiest een beschikbare Maleise stem met voorkeur voor `ms-MY`. Lokale screenshots en de plaatsing in App Store Connect volgen na de taalreview.
