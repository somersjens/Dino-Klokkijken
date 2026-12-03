# Italiaanse lokalisatie

De app heet **Dino e l’ora** onder het iOS-appicoon. In de taalkiezer staat **Italiano**. De appbundel en App Store Connect gebruiken `it`. De klok, de atlasdatum en de voorkeursstem gebruiken `it-IT`. Als er geen stem uit Italië beschikbaar is, kan de app een andere Italiaanse stem gebruiken. De contactpagina en het externe privacybeleid openen in het Engels. [Apple over lokalisatiecodes](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes)

## Kloktaal

Op de wijzerklok oefenen kinderen *in punto*, *e un quarto* en *e mezza*. Tot en met :30 noemen de kaartjes het huidige uur. Vanaf :31 oefenen ze het volgende uur met *meno*. Voor één uur gebruikt de les *l’una*. Zowel *e mezza* als *e mezzo* komt voor in standaard Italiaans. Ook *le sette e quarantacinque* is een gangbare lezing voor 07:45. De aangeboden kaartjes oefenen telkens één constructie. [Treccani over het klokkijken](https://www.treccani.it/vocabolario/ora2/) · [Accademia della Crusca over *mezzo* en *mezza*](https://accademiadellacrusca.it/it/consulenza/mezzo--mezza/48) · [Accademia della Crusca over *l’una*](https://accademiadellacrusca.it/it/consulenza/emalle-unaem-o-emall-unaem/236)

| Tijd | Woordkaartjes | Referentie op de klok |
| --- | --- | --- |
| 07:00 | le sette in punto | :00 |
| 07:01 | le sette e un minuto | :00 |
| 07:15 | le sette e un quarto | :00 |
| 07:23 | le sette e ventitré | :00 |
| 07:30 | le sette e mezza | :00 |
| 07:31 | le otto meno ventinove | :60 |
| 07:45 | le otto meno un quarto | :60 |
| 12:59 | l’una meno un minuto | :60 |
| 13:30 | l’una e mezza | :00 |

De digitale klok gebruikt `HH:mm` in de 24-uursstand. In de expliciete 12-uursstand staat `AM` of `PM` achter de tijd. De 24-uursles leest 17:05 als *le diciassette e cinque* en 23:59 als *le ventitré e cinquantanove*. Voor 12:00 en 00:00 gebruikt ze *mezzogiorno* en *mezzanotte*. Bij tijdsduur gebruikt de app *un’ora* en *un minuto* voor het enkelvoud en `h` en `min` in compacte labels. De dagdelen zijn *notte*, *mattina*, *pomeriggio* en *sera*. De aantallen sterren en vrienden hebben een enkelvouds- en een meervoudsvorm. [Unicode CLDR over Italiaanse meervouden](https://www.unicode.org/cldr/charts/48/supplemental/language_plural_rules.html#it)

De tijdzonekaart vertrekt uit Roma (`Europe/Rome`). Op 15 januari is het in Nuova Delhi 4,5 uur later en op 15 juli 3,5 uur later. Londra loopt één uur achter en Atene één uur voor.

## Concept voor de App Store

| Veld | Tekstvoorstel |
| --- | --- |
| Appnaam | Dino e l’ora |
| Ondertitel | Impara a leggere l’ora |
| Zoekwoorden | orologio,lancette,minuti,bambini,matematica,scuola,esercizi,fusi orari,dinosauri |
| Promotietekst | Esplora 10 mondi con Dino! Leggi le lancette, componi l’ora con le tessere e scopri che ore sono in altre città. |
| Versietekst | Ora puoi giocare in italiano! Impara a dire «le sette e mezza» e parti da Roma per esplorare i fusi orari. |

**Beschrijving**

Impara a leggere l’ora con Dino in 100 livelli e 10 mondi. Leggi gli orologi a lancette e quelli digitali, imposta l’ora e componila a parole con le tessere.

Calcola a che ora arriva il treno o atterra l’aereo. Parti da Roma e scopri perché nello stesso momento gli orologi di due città possono segnare ore diverse.

Scegli su quali orari e domande esercitarti, guarda un esempio e gioca con i tuoi tempi. Personalizza Dino e gli orologi con i tuoi colori preferiti.

| Screenshot | Tekstvoorstel |
| --- | --- |
| Wijzerklok | Leggi le lancette |
| Woordkaartjes | Componi l’ora a parole |
| Klok instellen | Imposta l’ora |
| Wereldkaart | Esplora 10 mondi |
| Oefenmenu | Allenati al tuo ritmo |
| Tijdzonekaart | Scopri i fusi orari |

De Game Center-concepten dekken 16 prestaties en 25 ranglijsten. [Prestaties](GameCenterAchievements.json) · [Ranglijsten](GameCenterLeaderboards.json) · [Apple-veldlimieten](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) · [Italiaanse termen in Apple Games](https://support.apple.com/it-it/101638)

## Controles

- De Xcode-cataloguscompiler verwerkt 603 Italiaanse spelsleutels en drie iOS-systeemteksten, inclusief de meervouden.
- De Italiaanse kernsuite slaagde met 11.492 controles, waaronder alle 1.440 kloktijden, alle twintig oefenvraagtypen in de zes tijdsoorten en tijdzonevragen vanuit Rome gedurende het hele jaar. De gedeelde lokalisatiesuite slaagde met 123.365 controles.
- De volledige kernsuite slaagde in een geoptimaliseerde Swift-build met 2.846.474 controles.
- De iPhone-simulator bevestigde de eerste start in het Italiaans, taalwissel en herstart met de opgeslagen keuze, kwartierkaartjes met antwoordfeedback, de 24-uursles en de tijdzonekaart in portret en landschap.
- Op de iPad-simulator slaagde de tijdzonekaart met Rome als vertrekpunt in portret en landschap.

Open voor release zijn een moedertaalreview van de schooltaal en ouderteksten, uitspraak op een fysiek toestel, Italiaanse webteksten en definitieve App Store-screenshots.
