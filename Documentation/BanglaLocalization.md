# Bangla-lokalisatie

De app heet **ডিনোর ঘড়ি** onder het iOS-appicoon. In de taalkiezer staat **বাংলা**. De bundel gebruikt `bn`. Bangladesh is de redactionele basis en `bn-BD` is de code voor de App Store, klok, datum en voorkeursstem. Ook een Bangla-systeemtaal uit India opent de Bangla-bundel. De stemkiezer probeert een andere Bangla-stem als de voorkeursstem ontbreekt. Zonder Bangla-stem blijft de vraag leesbaar op het scherm. De externe privacy- en contactverwijzingen gebruiken Engels. [Apple over lokalisatiecodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes)

## Kloktaal

In de wijzerles gebruikt de app per tijdstip één vaste formulering. Tot en met :44 noemt de app het huidige uur. Vanaf :45 noemt ze het volgende uur en rekent de uitleg terug vanaf dat volle uur. Bangla kan ook de verstreken minuten bij het huidige uur noemen, bijvoorbeeld *সাতটা বেজে পঁয়তাল্লিশ মিনিট* voor 07:45. De woordkaartjes voor die klok oefenen *পৌনে আটটা*. Bij de halve uren van één en twee gebruikt de les de vaste vormen *দেড়টা* en *আড়াইটা*. [University of Texas at Austin over Bangla-kloktaal](https://bangla.la.utexas.edu/resources/telling-time-in-bangla/) · [Rekenboek uit Bangladesh, klas 3](https://cdlb.com.bd/wp-content/uploads/2025/02/Ibtadiea-Math-Class-3-final-pdf-for-2025_11zon.pdf#page=133)

| Tijd | Woordkaartjes |
| --- | --- |
| 07:00 | সাতটা |
| 07:05 | সাতটা বেজে পাঁচ মিনিট |
| 07:15 | সোয়া সাতটা |
| 07:30 | সাড়ে সাতটা |
| 07:45 | পৌনে আটটা |
| 07:55 | আটটা বাজতে পাঁচ মিনিট বাকি |
| 01:30 | দেড়টা |
| 02:30 | আড়াইটা |

De klok, instellingen en atlas vragen met `bn_BD@numbers=beng` expliciet om Bangla-cijfers, zoals `১৭:০৫` en `১৫ জানুয়ারি`. Ook het resultaatscherm gebruikt deze cijfers, bijvoorbeeld `৪/৫`. De 24-uursles leest het volledige uur, bijvoorbeeld *সতেরোটা বেজে পাঁচ মিনিট*. Bij minutenopgaven volgt *থেকে* op de begintijd en *পর্যন্ত* op de eindtijd. Tijdsduur gebruikt de eenheden *ঘণ্টা* en *মিনিট*, bijvoorbeeld `১ ঘণ্টা ৫ মিনিট`. Bij dagdelen volgt de les de tijdgrenzen in de instellingen. [Unicode CLDR voor Bangla](https://unicode.org/cldr/charts/49/summary/bn.html) · [Rekenboek uit Bangladesh, klas 5](https://file-chittagong.portal.gov.bd/media/39dcb672-e11c-404f-a348-f2ff72fe4977/uploaded-files/5-MATH.pdf#page=144)

De tijdzonekaart vertrekt uit Dhaka (`Asia/Dhaka`). De vraag noemt eerst de plaatselijke tijd en geeft daarna aan hoeveel de andere stad voorloopt (*এগিয়ে*) of achterloopt (*পিছিয়ে*). New Delhi ligt een halfuur achter Dhaka en kan verschijnen bij oefeningen waarin een halfuurverschil past.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | ডিনোর ঘড়ি |
| Ondertitel | ঘড়ি পড়তে শেখো |
| Zoekwoorden | সময়,কাঁটা,মিনিট,গণিত,শিশু |
| Promotietekst | ডিনোর সঙ্গে ১০টি জগৎ ঘুরে দেখো! কাঁটা দেখে সময় বলো, শব্দ সাজাও আর অন্য শহরে কয়টা বাজে তা বের করো। |
| Versietekst | এখন বাংলায় খেলতে পারো! ঘড়ি পড়ো, শব্দ সাজিয়ে সময় বলো আর ঢাকা থেকে সময় অঞ্চলের অভিযানে বেরিয়ে পড়ো। |

**Beschrijving**

ডিনোর সঙ্গে ঘড়ি পড়তে শেখো। ১০টি জগতে আছে ১০০টি লেভেল। কাঁটাওয়ালা আর ডিজিটাল ঘড়ি পড়ো, কাঁটা ঘুরিয়ে সময় বসাও আর শব্দের কার্ড সাজিয়ে বলো কয়টা বাজে।

ট্রেন বা বিমান কয়টায় পৌঁছাবে, তা হিসাব করো। ঢাকা থেকে যাত্রা শুরু করে দেখো, একই মুহূর্তে অন্য শহরের ঘড়িতে কেন অন্য সময় দেখা যায়।

নিজের পছন্দের প্রশ্ন বেছে নাও, উদাহরণ দেখো আর নিজের গতিতে অনুশীলন করো। ডিনো আর ঘড়ি সাজাও তোমার প্রিয় রঙে।

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | কাঁটা দেখে সময় পড়ো |
| Woordkaartjes | শব্দ সাজিয়ে সময় বলো |
| Klok instellen | ঘড়িতে সময় বসাও |
| Wereldkaart | ১০টি জগৎ ঘুরে দেখো |
| Oefenmenu | নিজের গতিতে অনুশীলন করো |
| Tijdzonekaart | অন্য শহরে কয়টা বাজে? |

De concepten bevatten 16 Game Center-prestaties en 25 ranglijsten. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json)

Voor de winkelpagina staan gelokaliseerde screenshots en verificatie van de live ondersteunings- en privacylinks open. [Apple over de winkelvelden](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

## Controles

- Xcode compileert de spelteksten en de drie iOS-systeemteksten voor `bn.lproj`. In beide catalogi komen de typen en posities van de invulvelden overeen met de brontekst.
- De Bangla-suite, de gedeelde lokalisatiesuite en de volledige kernsuite slagen. De Bangla-suite controleert ook volledige vragen over verstreken minuten en tijdzones, met een verschil van dertig minuten in beide richtingen.
- Op de iPhone SE-simulator slagen de taalwissel, de woordkaartjes, de 24-uursles, de Bangla-cijfers op het resultaatscherm en de tijdzonekaart in staande en liggende weergave.

De taalreview door een Bangla-moedertaalspreker uit Bangladesh en de uitspraakcontrole op een fysiek toestel staan open.
