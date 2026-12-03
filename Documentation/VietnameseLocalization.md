# Vietnamese lokalisatie

In de taalkiezer staat **Tiếng Việt** en onder het appicoon **Dino Đồng Hồ**. De bundel en App Store gebruiken `vi`. De datum, klok en voorkeursstem gebruiken `vi-VN`. De privacy- en ouderteksten in de app zijn Vietnamees. De externe links gebruiken de bestaande Engelse pagina’s. [App Store Connect-locales](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md)

## Kloktaal

De wijzerklok gebruikt *kim giờ* voor de uurwijzer en *kim phút* voor de minutenwijzer. Als de minuutwijzer vóór de 6 staat, noemt het kind het huidige uur en het aantal verstreken minuten. Op de 6 gebruikt de les *rưỡi*. Na de 6 noemt het kind het volgende uur en het aantal minuten tot dat uur met *kém*. Het Vietnamese lesboek geeft ook de exacte vorm na het halfuur, zoals *tám giờ bốn mươi phút* voor 08:40. De woordkaartjes oefenen per tijdstip één constructie. De 24-uursles gebruikt de exacte vorm. [Toán 3, Chân trời sáng tạo, p. 28–29 en 71](https://vietlib-hcm.sgp1.digitaloceanspaces.com/Uploads/THU_VIEN/shcm/1/1769/UserFiles/Sach-giao-khoa-Toan-3-tap-1---Chan-troi-sang-tao-df820bfc-5362-4d12-bcab-a69d11cfa7f3.pdf#page=29)

| Tijd | Woordkaartjes | Klokhint |
| --- | --- | --- |
| 07:00 | bảy giờ | 7, hele uur |
| 07:01 | bảy giờ · một phút | 7, 1 minuut verstreken |
| 07:05 | bảy giờ · năm phút | 7, 5 minuten verstreken |
| 07:14 | bảy giờ · mười bốn phút | 7, 14 minuten verstreken |
| 07:15 | bảy giờ · mười lăm phút | 7, 15 minuten verstreken |
| 07:16 | bảy giờ · mười sáu phút | 7, 16 minuten verstreken |
| 07:20 | bảy giờ · hai mươi phút | 7, 20 minuten verstreken |
| 07:25 | bảy giờ · hai mươi lăm phút | 7, 25 minuten verstreken |
| 07:29 | bảy giờ · hai mươi chín phút | 7, 29 minuten verstreken |
| 07:30 | bảy giờ · rưỡi | 7, 30 minuten verstreken |
| 07:31 | tám giờ · kém hai mươi chín phút | 8, 29 minuten te gaan |
| 07:35 | tám giờ · kém hai mươi lăm phút | 8, 25 minuten te gaan |
| 07:40 | tám giờ · kém hai mươi phút | 8, 20 minuten te gaan |
| 07:44 | tám giờ · kém mười sáu phút | 8, 16 minuten te gaan |
| 07:45 | tám giờ · kém mười lăm phút | 8, 15 minuten te gaan |
| 07:46 | tám giờ · kém mười bốn phút | 8, 14 minuten te gaan |
| 07:55 | tám giờ · kém năm phút | 8, 5 minuten te gaan |
| 07:59 | tám giờ · kém một phút | 8, 1 minuut te gaan |
| 08:00 | tám giờ | 8, hele uur |

De eerste rij kiest het uur met *giờ* eraan vast. De tweede rij kiest *rưỡi* of het aantal minuten, met na het halve uur *kém* op hetzelfde kaartje. Zo kan een kind bij 07:45 tussen *kém mười bốn phút*, *kém mười lăm phút* en *kém mười sáu phút* kiezen. De waarden betekenen respectievelijk :46, :45 en :44 als het juiste uur gekozen is. De klokhint telt vanaf :00 of tot :60 volgens dezelfde regel.

De 24-uursles leest `00:00` als *không giờ*, `00:05` als *không giờ năm phút* en `17:05` als *mười bảy giờ năm phút*. In de 12-uursstand staan `SA` en `CH` na de kloktijd. De dagdeelles gebruikt *ban đêm*, *buổi sáng*, *trưa và chiều* en *buổi tối*. Na de tijd gebruikt de app bijvoorbeeld *mười hai giờ năm phút trưa* en *năm giờ năm phút chiều*. De grensuren volgen de dagdeelinstellingen. De eenheden *giờ* en *phút* hebben dezelfde vorm na alle getallen. [Unicode CLDR-datumnotatie](https://unicode.org/cldr/charts/50/verify/dates/vi.html) · [Unicode CLDR-meervouden](https://unicode.org/cldr/charts/44/supplemental/language_plural_rules.html)

De tijdzoneles vertrekt uit **Hà Nội**. Manila loopt een uur voor, Bangkok toont dezelfde tijd en New Delhi loopt anderhalf uur achter. Parijs loopt in januari zes uur achter en in juli vijf uur. De atlas gebruikt een decimale komma in `−1,5 giờ`. De tijdrekenles telt bijvoorbeeld tien minuten bij 23:55 op om 00:05 te krijgen en kan dezelfde stap terugzetten.

## App Store-concept

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dino Đồng Hồ: Học xem giờ |
| Ondertitel | Trò chơi giáo dục về thời gian |
| Zoekwoorden | cộng trừ,kim phút,rưỡi,toán,tiểu học,luyện tập,khủng long,múi giờ |
| Promotietekst | Cùng Dino khám phá 10 thế giới! Đọc đồng hồ, ghép thẻ để nói giờ và tìm hiểu vì sao cùng một lúc mà mỗi nơi lại có giờ khác nhau. |
| Versietekst | Dino Đồng Hồ đã có tiếng Việt! Hãy ghép thẻ để đọc giờ và khám phá các múi giờ từ Hà Nội. |

Cùng Dino học xem giờ qua 100 màn chơi ở 10 thế giới! Hãy đọc đồng hồ kim và đồng hồ số, xoay kim để chỉnh giờ và ghép thẻ để đọc giờ thành tiếng.

Tính giờ tàu hoặc máy bay đến nơi. Xuất phát từ Hà Nội và khám phá vì sao đồng hồ ở các thành phố có thể chỉ giờ khác nhau.

Chọn dạng bài muốn luyện, xem ví dụ và chơi theo nhịp của bạn. Tô màu cho Dino và tạo kiểu đồng hồ bạn thích.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Đọc kim giờ và kim phút |
| Woordkaartjes | Ghép thẻ để đọc giờ |
| Klok instellen | Tự tay chỉnh đồng hồ |
| Wereldkaart | Khám phá 10 thế giới cùng Dino |
| Oefenmenu | Chọn bài luyện tập của bạn |
| Tijdzonekaart | Khám phá các múi giờ từ Hà Nội |

De zoekwoorden gebruiken 87 UTF-8-bytes. De support- en privacy-URL’s komen uit de Xcode-configuratie. De Vietnamese screenshotteksten en 16 prestaties en 25 ranglijsten staan klaar als concept. [Ondersteuning](https://www.hakketjak.com/dino-time/contact/) · [Privacybeleid](https://www.hakketjak.com/dino-time/privacy/) · [Apple-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) · [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json)

## Controles

- De Vietnamese kernsuite slaagde voor 2.949 controles op een vaste kopie van de Swift-bronnen. Ze toetst alle minuten over 24 uur, het voorleesprofiel, de opmaak, woordkaartjes, titelargumenten en tijdzonebestemmingen. De gedeelde lokalisatiesuite slaagde voor 209.250 controles.
- Xcode heeft het appdoel en de UI-tests gebouwd. De laatste versies van de 609 spelteksten en drie iOS-teksten zijn apart met Xcodes cataloguscompiler gecompileerd en stuk voor stuk vergeleken met de bron. Er zijn UI-tests voor de opgeslagen taalkeuze, de 24-uursles en de tijdzonekaart.
- De volledige kernsuite en de laatste incrementele appbuild gaven geen eindresultaat. De schermtests blijven open. Xcode vond de iPhone-simulator niet als testbestemming en de iPad-simulator startte niet door een fout in CoreSimulator.

Een moedertaalreview kan de regionale varianten van precieze minuten en de dagdeeltaal rond 12:00 beoordelen. Controle op een fysiek toestel blijft nodig voor de daadwerkelijke Vietnamese stem. Gelokaliseerde App Store-screenshots en de publicatie van de conceptvelden staan open.
