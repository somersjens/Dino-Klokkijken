# Russische lokalisatie

De app heet **Дино и время** onder het iOS-appicoon. In de taalkiezer staat **Русский**. De bundel en App Store Connect gebruiken `ru`. Kloknotatie, atlasdatum en de voorkeursstem gebruiken `ru-RU`. De externe contactpagina en het externe privacybeleid openen in het Engels. [Apple over lokalisatiecodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes)

## Kloktaal

Van :01 tot en met :30 oefenen kinderen het rangtelwoord van het volgende uur, zoals *четверть восьмого*. Vanaf :31 tellen ze de resterende minuten met *без* en noemen ze het volgende uur, zoals *без четверти восемь*. De hint telt tot en met :30 vanaf :00. Vanaf :31 telt de hint terug vanaf het volgende hele uur. De woordkaartjes oefenen per tijdstip één vaste formulering. [Onderzoek naar Russische tijdsaanduidingen](https://www.gramota.net/article/phil20250629/pdf#page=4) · [Woordenboek van het Instituut voor de Russische Taal](https://ruslang.ru/sites/default/files/2024-02/%D0%90%D0%BA%D1%82%D0%B8%D0%B2%D0%BD%D1%8B%D0%B9%20%D1%81%D0%BB%D0%BE%D0%B2%D0%B0%D1%80%D1%8C%20%D1%80%D1%83%D1%81%D1%81%D0%BA%D0%BE%D0%B3%D0%BE%20%D1%8F%D0%B7%D1%8B%D0%BA%D0%B0.%20%D0%A2%D0%BE%D0%BC%201.pdf#page=398)

| Tijd | Woordkaartjes |
| --- | --- |
| 07:00 | семь часов |
| 07:01 | одна минута восьмого |
| 07:15 | четверть восьмого |
| 07:30 | половина восьмого |
| 07:45 | без четверти восемь |
| 07:55 | без пяти восемь |
| 12:59 | без одной минуты час |

De 24-uursles leest 17:05 als *семнадцать часов пять минут*. Bij tijdsduur gebruikt de interface vormen zoals `1 минута`, `2 минуты` en `5 минут`. In een vraag als «Который час будет через 1 минуту?» verandert de naamval. Voor sterren en vrienden kiest de app ook de vorm die bij het aantal past, zoals `21 звезда`, `22 звезды` en `25 звёзд`. [Unicode CLDR over Russische meervouden](https://www.unicode.org/cldr/charts/46/supplemental/language_plural_rules.html#ru)

De tijdzonekaart vertrekt uit Moskou (`Europe/Moscow`). Een verschil met New Delhi van tweeënhalf uur wordt weergegeven als `+2,5 ч`.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Дино и время |
| Ondertitel | Учимся определять время |
| Zoekwoorden | часы,стрелки,минуты,дети,математика,школа,упражнения,часовые пояса,динозавры |
| Promotietekst | Исследуй 10 миров вместе с Дино! Определяй время по стрелкам, составляй его из слов и узнавай, который час в других городах. |
| Versietekst | Теперь можно играть на русском! Узнай, как читать время по стрелкам, и отправляйся из Москвы изучать часовые пояса. |

**Beschrijving**

Учись определять время вместе с Дино. Тебя ждут 100 уровней в 10 мирах. Читай время на часах со стрелками и на цифровых часах, переводи стрелки и собирай фразы из карточек.

Вычисляй, во сколько прибудет поезд или приземлится самолёт. Отправляйся из Москвы и узнай, почему в один и тот же момент часы в разных городах показывают разное время.

Выбирай задания, смотри примеры и тренируйся в своём темпе. Раскрась динозаврика и часы в любимые цвета.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Определяй время по стрелкам |
| Woordkaartjes | Составляй время из слов |
| Klok instellen | Устанавливай время |
| Wereldkaart | Исследуй 10 миров |
| Oefenmenu | Тренируйся в своём темпе |
| Tijdzonekaart | Изучай часовые пояса |

De Game Center-concepten dekken 16 prestaties en 25 ranglijsten. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json)

## Controles

- Xcode bundelt 604 spelsleutels en drie iOS-systeemteksten in `ru.lproj`. De gecompileerde catalogus geeft de verwachte meervouden voor 0, 1, 2, 5, 11, 21, 24 en 112.
- De Russische kernsuite en de gedeelde lokalisatiesuite slagen. De volledige kernsuite slaagt met 2.869.999 controles.
- Op de iPhone-simulator slagen de eerste start, taalwissel en herstart met opgeslagen taalkeuze, kwartierkaartjes met antwoordfeedback, de 24-uursles en de tijdzonekaart in portret en landschap.

Een moedertaalreview en een controle van de uitspraak op een fysiek toestel staan nog open.
