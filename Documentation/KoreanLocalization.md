# Koreaanse lokalisatie

In de taalkiezer staat **한국어**. Onder het appicoon en op het startbord staat **디노 시계**. De bundel, taalvoorkeur en App Store-metadata gebruiken `ko`. De klok, datum, interface en voorkeursstem gebruiken `ko-KR`. De teksten richten zich op kinderen in Zuid-Korea. [App Store-localecodes van Apple](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes.md) · [Koreaanse notatie in Unicode CLDR](https://unicode.org/cldr/charts/49/summary/ko.html)

## Kloktaal

Bij een 12-uursklok gebruikt de les inheemse telwoorden voor het uur, zoals *한 시*, *두 시*, *일곱 시* en *열두 시*. Minuten krijgen Sino-Koreaanse telwoorden. In de woordkaartjes blijft het uur in alle 60 minuten hetzelfde. Bij een heel uur is er alleen een uurkaart. Bij :30 vraagt de app om *반*. *일곱 시 삼십 분* is ook correct Koreaans en komt terug bij het lezen van de 24-uursklok. De gewone kwartieren worden gelezen als 15 of 45 minuten. De wijzerhint telt in alle gevallen vanaf het hele uur. [Lesmateriaal van het Nationaal Instituut voor de Koreaanse Taal, p. 53](https://www.korean.go.kr/common/download.do%3Bfront%3DD4044E1FBA0EEE895874F80271B95C8B?book_seq=294&c_file_name=48c417c6-047f-48f4-88a7-959f28e5e0ad_0.pdf&downGubun=bookDataView&file_path=bookData&o_file_name=%ED%95%9C%EA%B5%AD%EC%96%B4%EC%A7%84%ED%9D%A5-02-17.pdf#page=53) · [Klokkijken in het Koreaanse basisonderwijs bij EBS](https://primary.ebs.co.kr/course/numeracy) · [Toelichting op getalwoorden bij uren en minuten, p. 7](https://www.korean.go.kr/nkview/nklife/2006_1/2006_0115.pdf#page=7)

| Tijd | Woordkaartjes | Uur in de hint |
| --- | --- | --- |
| 07:00 | 일곱 시 | 7 |
| 07:01 | 일곱 시 일 분 | 7 |
| 07:05 | 일곱 시 오 분 | 7 |
| 07:14 | 일곱 시 십사 분 | 7 |
| 07:15 | 일곱 시 십오 분 | 7 |
| 07:16 | 일곱 시 십육 분 | 7 |
| 07:20 | 일곱 시 이십 분 | 7 |
| 07:25 | 일곱 시 이십오 분 | 7 |
| 07:29 | 일곱 시 이십구 분 | 7 |
| 07:30 | 일곱 시 반 | 7 |
| 07:31 | 일곱 시 삼십일 분 | 7 |
| 07:35 | 일곱 시 삼십오 분 | 7 |
| 07:40 | 일곱 시 사십 분 | 7 |
| 07:44 | 일곱 시 사십사 분 | 7 |
| 07:45 | 일곱 시 사십오 분 | 7 |
| 07:46 | 일곱 시 사십육 분 | 7 |
| 07:55 | 일곱 시 오십오 분 | 7 |
| 07:59 | 일곱 시 오십구 분 | 7 |
| 08:00 | 여덟 시 | 8 |

De digitale 12-uursklok zet *오전* of *오후* voor de tijd. De 24-uursles leest het volledige uur. De dagdeelles gebruikt de aparte, instelbare indeling *밤*, *아침*, *오후* en *저녁*. Voor een verstreken duur gebruikt de app *시간* voor uren en *분* voor minuten, zoals *한 시간 오 분* voor 65 minuten. Koreaans gebruikt hierbij één vorm per eenheid. [Koreaanse regels voor tijdnotatie](https://www.korean.go.kr/kornorms/m/m_regltn.do) · [CLDR-tijdnotatie](https://unicode.org/cldr/charts/49/summary/ko.html)

| 24-uursnotatie | 12-uursnotatie | 24-uursles |
| --- | --- | --- |
| 00:00 | 오전 12:00 | 영 시 |
| 00:05 | 오전 12:05 | 영 시 오 분 |
| 12:00 | 오후 12:00 | 열두 시 |
| 12:05 | 오후 12:05 | 열두 시 오 분 |
| 17:05 | 오후 5:05 | 십칠 시 오 분 |
| 23:59 | 오후 11:59 | 이십삼 시 오십구 분 |

Tijdrekenen over de daggrens gebruikt dezelfde regels in beide richtingen. Zo geeft 23:55 plus 10 minuten 00:05 en geeft 00:05 min 10 minuten 23:55. De tijdzonevragen vertrekken uit Seoul (*서울*, `Asia/Seoul`). Manila loopt één uur achter en Darwin loopt een halfuur voor. Tokio heeft dezelfde tijd. Londen loopt in januari negen uur achter en in juli acht. Het spel gebruikt de referentiedatum van de vraag voor het verschil.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | 디노 시계: 시계 보는 법 배우기 |
| Ondertitel | 재미있는 시간 학습 게임 |
| Zoekwoorden | 공룡,어린이,시각,몇시,분,수학,초등,1학년,2학년,연습,시차,시침,분침 |
| Promotietekst | 디노와 함께 시곗바늘을 돌리고, 카드로 시각을 말하고, 열 개의 세계를 탐험해요. |
| Versietekst | 이제 한국어로도 즐길 수 있어요! ‘일곱 시 반’을 카드로 만들어 보고, 서울에서 출발해 세계의 시차를 알아봐요. |

디노와 함께 시계 보는 법을 배워요. 열 개의 세계에서 백 단계에 도전해요. 시침과 분침이 가리키는 시각을 읽고, 바늘을 직접 돌려 시계를 맞춰요. 카드를 골라 시각을 말해 보고 디지털 시계도 읽어요.

기차와 비행기의 도착 시각을 계산하고, 서울에서 다른 도시의 시각을 알아봐요. 예시를 보며 원하는 만큼 연습하고, 디노와 시계를 좋아하는 색으로 꾸며요.

Bijschriften voor screenshots

- 시침과 분침을 읽어요
- 카드로 시각을 말해요
- 비행기는 몇 시에 도착할까요?
- 서울에서 세계의 시차를 알아봐요
- 디노와 시계를 내 맘대로 꾸며요

De projectconfiguratie verwijst voor privacy en contact naar de Engelse sectie. Bevestig vóór publicatie de bereikbaarheid en voeg Koreaanse screenshots toe. De zoekwoorden nemen 92 UTF-8-bytes in. De 25 ranglijsttitels en 16 doelteksten staan klaar voor invoer in App Store Connect. [Privacy](https://www.hakketjak.com/dino-time/privacy/#en) · [Contact](https://www.hakketjak.com/dino-time/contact/#en) · [Apple-veldlengtes](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) · [Ranglijsten](GameCenterLeaderboards.json) · [Doelen](GameCenterAchievements.json)

## Verificatie

- De Xcode-build voor iOS Simulator bevat `ko.lproj` met 609 spelteksten en 3 systeemteksten.
- De gerichte kernsuite slaagde voor 11.231 controles. Ze dekt onder meer alle 1.440 tijdstippen, de gegenereerde oefeningen, goede en foute woordkaartjes, vraagteksten met verplaatsbare argumenten en tijdzones op verschillende referentiedata.
- De gedeelde lokalisatiesuite slaagde voor 181.265 controles.
- De Koreaanse instellingen en taalkiezer zijn bekeken op een iPhone- en iPad-simulator. De eerste UI-testrun liep op beide toestellen vast bij een wachtcontrole terwijl het verwachte label al zichtbaar was. Bij het opnieuw testen reageerde CoreSimulator niet meer op beide toestellen.
- De volledige kernsuite bleef wachten op `jungle-wrong.png` in de bestaande test voor het vrijspelen van dino’s. Het iCloud-bestand is lokaal opgehaald. De volledige run gaf daarna nog geen eindresultaat.
- Laat een Zuid-Koreaanse moedertaalspreker de kindertaal en de modelzinnen nakijken. Controleer op een fysiek toestel de Koreaanse voorleesstem, VoiceOver en de leesbaarheid met grote tekst.
