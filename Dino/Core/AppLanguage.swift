import Foundation

/// Matching uses language, script and region. Formatting extensions belong to the formatter.
struct DinoLanguageTag {
    let language: String
    let script: String?
    let explicitScript: String?
    let region: String?

    init(_ identifier: String) {
        let identifier = identifier.replacingOccurrences(of: "_", with: "-")
        let components = Locale.Components(identifier: identifier).languageComponents
        let locale = Locale.Language(identifier: identifier)
        let languageCode = locale.maximalIdentifier.split(separator: "-").first.map(String.init)?.lowercased() ?? ""
        language = languageCode == "no" ? "nb" : languageCode
        let resolvedScript = locale.script?.identifier
        // Apple can identify Urdu's Nastaliq form as Aran and other Urdu resources as Arab.
        script = language == "ur" && resolvedScript == "Aran" ? "Arab" : resolvedScript
        explicitScript = components.script?.identifier
        region = components.region?.identifier
    }

    func matchSpecificity(for requested: Self) -> Int? {
        guard !language.isEmpty, language == requested.language, script == requested.script,
              region == nil || region == requested.region else { return nil }
        return (region == nil ? 0 : 2) + (explicitScript == nil ? 0 : 1)
    }
}

/// A shipped game language. Bundle resources, numeric presentation and speech can vary independently.
struct AppLanguage: Identifiable, Hashable, Sendable {
    let code: String
    let displayName: String
    let flag: String?
    let bundleCode: String
    let inheritedBundles: [String]
    let formatLocale: String
    let dateLocale: String
    let voiceLocale: String
    let timeZoneOrigin: String
    let privacyFragment: String
    let spokenTime: SpokenTimeLanguage
    let timeVocabulary: DinoTimeVocabulary
    var localDigitalClock = true
    var regionalTimeZoneCapitals: [DinoCapital] = []
    var regionalTimeZoneMinimum = 60
    var teaches24HourConversion = false
    var interfaceLocale: String? = nil
    var defaultDayPartSchedule: DinoDayPartSchedule = .standard

    var id: String { code }
    var resourceCodes: [String] { [bundleCode] + inheritedBundles + (bundleCode == "en" ? [] : ["en"]) }
    var runsRightToLeft: Bool { Locale.Language(identifier: code).characterDirection == .rightToLeft }

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.code == rhs.code }
    func hash(into hasher: inout Hasher) { hasher.combine(code) }

    // Keep the original preference and bundle codes as the generic NL/EN entries.
    static let english = AppLanguage(code: "en", displayName: "English", flag: "🇬🇧", bundleCode: "en",
        inheritedBundles: [], formatLocale: "en", dateLocale: "en-GB", voiceLocale: "en-GB",
        timeZoneOrigin: "london", privacyFragment: "en", spokenTime: .english, timeVocabulary: .english,
        localDigitalClock: false)
    static let americanEnglish = AppLanguage(code: "en-US", displayName: "English (U.S.)", flag: "🇺🇸", bundleCode: "en-US",
        inheritedBundles: [], formatLocale: "en-US", dateLocale: "en-US", voiceLocale: "en-US",
        timeZoneOrigin: "washington", privacyFragment: "en", spokenTime: .english, timeVocabulary: .english,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.americanCities, teaches24HourConversion: true)
    static let dutch = AppLanguage(code: "nl", displayName: "Nederlands", flag: "🇳🇱", bundleCode: "nl",
        inheritedBundles: [], formatLocale: "nl", dateLocale: "nl-NL", voiceLocale: "nl-NL",
        timeZoneOrigin: "amsterdam", privacyFragment: "nl", spokenTime: .dutch, timeVocabulary: .dutch,
        localDigitalClock: false)
    static let german = AppLanguage(code: "de", displayName: "Deutsch", flag: "🇩🇪", bundleCode: "de",
        inheritedBundles: [], formatLocale: "de-DE", dateLocale: "de-DE", voiceLocale: "de-DE",
        timeZoneOrigin: "berlin", privacyFragment: "en", spokenTime: .german, timeVocabulary: .german)
    static let canadianEnglish = AppLanguage(code: "en-CA", displayName: "English (Canada)", flag: "🇨🇦", bundleCode: "en-CA",
        inheritedBundles: [], formatLocale: "en-CA", dateLocale: "en-CA", voiceLocale: "en-CA",
        timeZoneOrigin: "ottawa", privacyFragment: "en", spokenTime: .english, timeVocabulary: .english,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.canadianCapitals)
    static let australianEnglish = AppLanguage(code: "en-AU", displayName: "English (Australia)", flag: "🇦🇺", bundleCode: "en-AU",
        inheritedBundles: [], formatLocale: "en-AU", dateLocale: "en-AU", voiceLocale: "en-AU",
        timeZoneOrigin: "canberra", privacyFragment: "en", spokenTime: .english, timeVocabulary: .english,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.australianCapitals, regionalTimeZoneMinimum: 30,
        teaches24HourConversion: true)
    static let saudiArabic = AppLanguage(code: "ar", displayName: "العربية (السعودية)", flag: "🇸🇦", bundleCode: "ar",
        inheritedBundles: [], formatLocale: "ar-SA", dateLocale: "ar-SA", voiceLocale: "ar-SA",
        timeZoneOrigin: "riyadh", privacyFragment: "en", spokenTime: .arabic, timeVocabulary: .arabic,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.saudiCapitals, regionalTimeZoneMinimum: 30,
        teaches24HourConversion: true, interfaceLocale: "ar-SA")
    static let japanese = AppLanguage(code: "ja", displayName: "日本語", flag: "🇯🇵", bundleCode: "ja",
        inheritedBundles: [], formatLocale: "ja-JP", dateLocale: "ja-JP", voiceLocale: "ja-JP",
        timeZoneOrigin: "tokyo", privacyFragment: "en", spokenTime: .japanese, timeVocabulary: .japanese,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.asiaPacificCapitals)
    static let korean = AppLanguage(code: "ko", displayName: "한국어", flag: "🇰🇷", bundleCode: "ko",
        inheritedBundles: [], formatLocale: "ko-KR", dateLocale: "ko-KR", voiceLocale: "ko-KR",
        timeZoneOrigin: "seoul", privacyFragment: "en", spokenTime: .korean, timeVocabulary: .korean,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.asiaPacificCapitals + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30, teaches24HourConversion: true, interfaceLocale: "ko-KR")
    static let simplifiedChinese = AppLanguage(code: "zh-Hans", displayName: "简体中文", flag: "🇨🇳", bundleCode: "zh-Hans",
        inheritedBundles: [], formatLocale: "zh-Hans-CN", dateLocale: "zh-Hans-CN", voiceLocale: "zh-CN",
        timeZoneOrigin: "beijing", privacyFragment: "en", spokenTime: .simplifiedChinese, timeVocabulary: .simplifiedChinese,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.asiaPacificCapitals, regionalTimeZoneMinimum: 30)
    static let traditionalChinese = AppLanguage(code: "zh-Hant", displayName: "繁體中文", flag: "🇹🇼", bundleCode: "zh-Hant",
        inheritedBundles: [], formatLocale: "zh-Hant-TW", dateLocale: "zh-Hant-TW", voiceLocale: "zh-TW",
        timeZoneOrigin: "taipei", privacyFragment: "en", spokenTime: .traditionalChinese, timeVocabulary: .traditionalChinese,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.taiwanCapitals, regionalTimeZoneMinimum: 30,
        interfaceLocale: "zh-Hant-TW")
    static let hebrew = AppLanguage(code: "he", displayName: "עברית", flag: "🇮🇱", bundleCode: "he",
        inheritedBundles: [], formatLocale: "he-IL", dateLocale: "he-IL", voiceLocale: "he-IL",
        timeZoneOrigin: "jerusalem", privacyFragment: "en", spokenTime: .hebrew, timeVocabulary: .hebrew,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.hebrewCapitals, regionalTimeZoneMinimum: 30,
        teaches24HourConversion: true, interfaceLocale: "he-IL")
    static let pakistaniUrdu = AppLanguage(code: "ur", displayName: "اردو", flag: "🇵🇰", bundleCode: "ur",
        inheritedBundles: [], formatLocale: "ur-PK", dateLocale: "ur-PK", voiceLocale: "ur-PK",
        timeZoneOrigin: "islamabad", privacyFragment: "en", spokenTime: .urdu, timeVocabulary: .urdu,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.pakistaniCapitals, regionalTimeZoneMinimum: 30,
        interfaceLocale: "ur-PK")
    static let hindi = AppLanguage(code: "hi", displayName: "हिन्दी", flag: "🇮🇳", bundleCode: "hi",
        inheritedBundles: [], formatLocale: "hi-IN", dateLocale: "hi-IN", voiceLocale: "hi-IN",
        timeZoneOrigin: "newDelhi", privacyFragment: "en", spokenTime: .hindi, timeVocabulary: .hindi,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.pakistaniCapitals + DinoTimeZoneJourney.asiaPacificCapitals
            + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30)
    static let bangla = AppLanguage(code: "bn", displayName: "বাংলা", flag: "🇧🇩", bundleCode: "bn",
        inheritedBundles: [], formatLocale: "bn_BD@numbers=beng", dateLocale: "bn_BD@numbers=beng", voiceLocale: "bn-BD",
        timeZoneOrigin: "dhaka", privacyFragment: "en", spokenTime: .bangla, timeVocabulary: .bangla,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.pakistaniCapitals + DinoTimeZoneJourney.asiaPacificCapitals,
        regionalTimeZoneMinimum: 30, interfaceLocale: "bn_BD@numbers=beng")
    static let malayalam = AppLanguage(code: "ml", displayName: "മലയാളം", flag: "🇮🇳", bundleCode: "ml",
        inheritedBundles: [], formatLocale: "ml-IN", dateLocale: "ml-IN", voiceLocale: "ml-IN",
        timeZoneOrigin: "thiruvananthapuram", privacyFragment: "en", spokenTime: .malayalam, timeVocabulary: .malayalam,
        regionalTimeZoneCapitals: [DinoTimeZoneJourney.thiruvananthapuram] + DinoTimeZoneJourney.pakistaniCapitals
            + DinoTimeZoneJourney.asiaPacificCapitals + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30)
    static let tamil = AppLanguage(code: "ta", displayName: "தமிழ்", flag: "🇮🇳", bundleCode: "ta",
        inheritedBundles: [], formatLocale: "ta-IN", dateLocale: "ta-IN", voiceLocale: "ta-IN",
        timeZoneOrigin: "chennai", privacyFragment: "en", spokenTime: .tamil, timeVocabulary: .tamil,
        regionalTimeZoneCapitals: [DinoTimeZoneJourney.chennai] + DinoTimeZoneJourney.pakistaniCapitals
            + DinoTimeZoneJourney.asiaPacificCapitals + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30, interfaceLocale: "ta-IN")
    static let telugu = AppLanguage(code: "te", displayName: "తెలుగు", flag: "🇮🇳", bundleCode: "te",
        inheritedBundles: [], formatLocale: "te-IN", dateLocale: "te-IN", voiceLocale: "te-IN",
        timeZoneOrigin: "hyderabad", privacyFragment: "en", spokenTime: .telugu, timeVocabulary: .telugu,
        regionalTimeZoneCapitals: [DinoTimeZoneJourney.hyderabad] + DinoTimeZoneJourney.pakistaniCapitals
            + DinoTimeZoneJourney.asiaPacificCapitals + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30, interfaceLocale: "te-IN")
    static let gujarati = AppLanguage(code: "gu", displayName: "ગુજરાતી", flag: "🇮🇳", bundleCode: "gu",
        inheritedBundles: [], formatLocale: "gu_IN@numbers=gujr", dateLocale: "gu_IN@numbers=gujr", voiceLocale: "gu-IN",
        timeZoneOrigin: "newDelhi", privacyFragment: "en", spokenTime: .gujarati, timeVocabulary: .gujarati,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.pakistaniCapitals + DinoTimeZoneJourney.asiaPacificCapitals
            + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30, interfaceLocale: "gu_IN@numbers=gujr")
    static let kannada = AppLanguage(code: "kn", displayName: "ಕನ್ನಡ", flag: "🇮🇳", bundleCode: "kn",
        inheritedBundles: [], formatLocale: "kn_IN@numbers=knda", dateLocale: "kn_IN@numbers=knda", voiceLocale: "kn-IN",
        timeZoneOrigin: "newDelhi", privacyFragment: "en", spokenTime: .kannada, timeVocabulary: .kannada,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.pakistaniCapitals + DinoTimeZoneJourney.asiaPacificCapitals
            + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30, interfaceLocale: "kn_IN@numbers=knda")
    static let odia = AppLanguage(code: "or", displayName: "ଓଡ଼ିଆ", flag: "🇮🇳", bundleCode: "or",
        inheritedBundles: [], formatLocale: "or_IN@numbers=orya", dateLocale: "or_IN@numbers=orya", voiceLocale: "or-IN",
        timeZoneOrigin: "bhubaneswar", privacyFragment: "en", spokenTime: .odia, timeVocabulary: .odia,
        regionalTimeZoneCapitals: [DinoTimeZoneJourney.bhubaneswar] + DinoTimeZoneJourney.pakistaniCapitals
            + DinoTimeZoneJourney.asiaPacificCapitals + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30, interfaceLocale: "or_IN@numbers=orya")
    static let marathi = AppLanguage(code: "mr", displayName: "मराठी", flag: "🇮🇳", bundleCode: "mr",
        inheritedBundles: [], formatLocale: "mr_IN@numbers=deva", dateLocale: "mr_IN@numbers=deva", voiceLocale: "mr-IN",
        timeZoneOrigin: "newDelhi", privacyFragment: "en", spokenTime: .marathi, timeVocabulary: .marathi,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.pakistaniCapitals + DinoTimeZoneJourney.asiaPacificCapitals
            + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30, interfaceLocale: "mr_IN@numbers=deva")
    static let punjabi = AppLanguage(code: "pa", displayName: "ਪੰਜਾਬੀ", flag: "🇮🇳", bundleCode: "pa",
        inheritedBundles: [], formatLocale: "pa-Guru-IN", dateLocale: "pa-Guru-IN", voiceLocale: "pa-IN",
        timeZoneOrigin: "newDelhi", privacyFragment: "en", spokenTime: .punjabi, timeVocabulary: .punjabi,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.pakistaniCapitals + DinoTimeZoneJourney.asiaPacificCapitals
            + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30, teaches24HourConversion: true)
    static let french = AppLanguage(code: "fr", displayName: "Français (France)", flag: "🇫🇷", bundleCode: "fr",
        inheritedBundles: [], formatLocale: "fr-FR", dateLocale: "fr-FR", voiceLocale: "fr-FR",
        timeZoneOrigin: "paris", privacyFragment: "en", spokenTime: .french, timeVocabulary: .french)
    static let canadianFrench = AppLanguage(code: "fr-CA", displayName: "Français (Canada)", flag: "🇨🇦", bundleCode: "fr-CA",
        inheritedBundles: ["fr"], formatLocale: "fr-CA", dateLocale: "fr-CA", voiceLocale: "fr-CA",
        timeZoneOrigin: "ottawa", privacyFragment: "en", spokenTime: .french, timeVocabulary: .french,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.canadianCapitals)
    static let italian = AppLanguage(code: "it", displayName: "Italiano", flag: "🇮🇹", bundleCode: "it",
        inheritedBundles: [], formatLocale: "it-IT", dateLocale: "it-IT", voiceLocale: "it-IT",
        timeZoneOrigin: "rome", privacyFragment: "en", spokenTime: .italian, timeVocabulary: .italian)
    static let spanish = AppLanguage(code: "es", displayName: "Español (España)", flag: "🇪🇸", bundleCode: "es",
        inheritedBundles: [], formatLocale: "es-ES", dateLocale: "es-ES", voiceLocale: "es-ES",
        timeZoneOrigin: "madrid", privacyFragment: "en", spokenTime: .spanish, timeVocabulary: .spanish)
    static let mexicanSpanish = AppLanguage(code: "es-MX", displayName: "Español (México)", flag: "🇲🇽", bundleCode: "es-MX",
        inheritedBundles: ["es"], formatLocale: "es-MX", dateLocale: "es-MX", voiceLocale: "es-MX",
        timeZoneOrigin: "mexicoCity", privacyFragment: "en", spokenTime: .mexicanSpanish, timeVocabulary: .mexicanSpanish,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.mexicanCities)
    static let europeanPortuguese = AppLanguage(code: "pt-PT", displayName: "Português (Portugal)", flag: "🇵🇹", bundleCode: "pt-PT",
        inheritedBundles: [], formatLocale: "pt-PT", dateLocale: "pt-PT", voiceLocale: "pt-PT",
        timeZoneOrigin: "lisbon", privacyFragment: "en", spokenTime: .europeanPortuguese, timeVocabulary: .europeanPortuguese)
    static let brazilianPortuguese = AppLanguage(code: "pt-BR", displayName: "Português (Brasil)", flag: "🇧🇷", bundleCode: "pt-BR",
        inheritedBundles: ["pt-PT"], formatLocale: "pt-BR", dateLocale: "pt-BR", voiceLocale: "pt-BR",
        timeZoneOrigin: "brasilia", privacyFragment: "en", spokenTime: .brazilianPortuguese, timeVocabulary: .brazilianPortuguese,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.brazilianCities)
    static let catalan = AppLanguage(code: "ca", displayName: "Català", flag: nil, bundleCode: "ca",
        inheritedBundles: [], formatLocale: "ca-ES", dateLocale: "ca-ES", voiceLocale: "ca-ES",
        timeZoneOrigin: "barcelona", privacyFragment: "en", spokenTime: .catalan, timeVocabulary: .catalan,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.catalanCities)
    static let czech = AppLanguage(code: "cs", displayName: "Čeština", flag: "🇨🇿", bundleCode: "cs",
        inheritedBundles: [], formatLocale: "cs-CZ", dateLocale: "cs-CZ", voiceLocale: "cs-CZ",
        timeZoneOrigin: "prague", privacyFragment: "en", spokenTime: .czech, timeVocabulary: .czech,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.czechCapitals)
    static let slovak = AppLanguage(code: "sk", displayName: "Slovenčina", flag: "🇸🇰", bundleCode: "sk",
        inheritedBundles: [], formatLocale: "sk-SK", dateLocale: "sk-SK", voiceLocale: "sk-SK",
        timeZoneOrigin: "bratislava", privacyFragment: "en", spokenTime: .slovak, timeVocabulary: .slovak,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.slovakCapitals)
    static let polish = AppLanguage(code: "pl", displayName: "Polski", flag: "🇵🇱", bundleCode: "pl",
        inheritedBundles: [], formatLocale: "pl-PL", dateLocale: "pl-PL", voiceLocale: "pl-PL",
        timeZoneOrigin: "warsaw", privacyFragment: "en", spokenTime: .polish, timeVocabulary: .polish,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.polishCapitals)
    static let danish = AppLanguage(code: "da", displayName: "Dansk", flag: "🇩🇰", bundleCode: "da",
        inheritedBundles: [], formatLocale: "da-DK", dateLocale: "da-DK", voiceLocale: "da-DK",
        timeZoneOrigin: "copenhagen", privacyFragment: "en", spokenTime: .danish, timeVocabulary: .danish,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.danishCapitals)
    static let norwegianBokmal = AppLanguage(code: "nb", displayName: "Norsk bokmål", flag: "🇳🇴", bundleCode: "nb",
        inheritedBundles: [], formatLocale: "nb-NO", dateLocale: "nb-NO", voiceLocale: "nb-NO",
        timeZoneOrigin: "oslo", privacyFragment: "en", spokenTime: .norwegianBokmal, timeVocabulary: .norwegianBokmal,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.norwegianCapitals)
    static let swedish = AppLanguage(code: "sv", displayName: "Svenska", flag: "🇸🇪", bundleCode: "sv",
        inheritedBundles: [], formatLocale: "sv-SE", dateLocale: "sv-SE", voiceLocale: "sv-SE",
        timeZoneOrigin: "stockholm", privacyFragment: "en", spokenTime: .swedish, timeVocabulary: .swedish,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.swedishCapitals)
    static let croatian = AppLanguage(code: "hr", displayName: "Hrvatski", flag: "🇭🇷", bundleCode: "hr",
        inheritedBundles: [], formatLocale: "hr-HR", dateLocale: "hr-HR", voiceLocale: "hr-HR",
        timeZoneOrigin: "zagreb", privacyFragment: "en", spokenTime: .croatian, timeVocabulary: .croatian,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.croatianCapitals)
    static let serbian = AppLanguage(code: "sr", displayName: "Српски", flag: "🇷🇸", bundleCode: "sr",
        inheritedBundles: [], formatLocale: "sr-Cyrl-RS", dateLocale: "sr-Cyrl-RS", voiceLocale: "sr-RS",
        timeZoneOrigin: "belgrade", privacyFragment: "en", spokenTime: .serbian, timeVocabulary: .serbian,
        regionalTimeZoneCapitals: [DinoTimeZoneJourney.belgrade], interfaceLocale: "sr-Cyrl-RS")
    static let finnish = AppLanguage(code: "fi", displayName: "Suomi", flag: "🇫🇮", bundleCode: "fi",
        inheritedBundles: [], formatLocale: "fi-FI", dateLocale: "fi-FI", voiceLocale: "fi-FI",
        timeZoneOrigin: "helsinki", privacyFragment: "en", spokenTime: .finnish, timeVocabulary: .finnish,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.swedishCapitals)
    static let slovenian = AppLanguage(code: "sl", displayName: "Slovenščina", flag: "🇸🇮", bundleCode: "sl",
        inheritedBundles: [], formatLocale: "sl-SI", dateLocale: "sl-SI", voiceLocale: "sl-SI",
        timeZoneOrigin: "ljubljana", privacyFragment: "en", spokenTime: .slovenian, timeVocabulary: .slovenian,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.slovenianCapitals)
    static let greek = AppLanguage(code: "el", displayName: "Ελληνικά", flag: "🇬🇷", bundleCode: "el",
        inheritedBundles: [], formatLocale: "el-GR", dateLocale: "el-GR", voiceLocale: "el-GR",
        timeZoneOrigin: "athens", privacyFragment: "en", spokenTime: .greek, timeVocabulary: .greek)
    static let hungarian = AppLanguage(code: "hu", displayName: "Magyar", flag: "🇭🇺", bundleCode: "hu",
        inheritedBundles: [], formatLocale: "hu-HU", dateLocale: "hu-HU", voiceLocale: "hu-HU",
        timeZoneOrigin: "budapest", privacyFragment: "en", spokenTime: .hungarian, timeVocabulary: .hungarian,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.hungarianCapitals)
    static let romanian = AppLanguage(code: "ro", displayName: "Română", flag: "🇷🇴", bundleCode: "ro",
        inheritedBundles: [], formatLocale: "ro-RO", dateLocale: "ro-RO", voiceLocale: "ro-RO",
        timeZoneOrigin: "bucharest", privacyFragment: "en", spokenTime: .romanian, timeVocabulary: .romanian,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.romanianCapitals)
    static let russian = AppLanguage(code: "ru", displayName: "Русский", flag: "🇷🇺", bundleCode: "ru",
        inheritedBundles: [], formatLocale: "ru-RU", dateLocale: "ru-RU", voiceLocale: "ru-RU",
        timeZoneOrigin: "moscow", privacyFragment: "en", spokenTime: .russian, timeVocabulary: .russian)
    static let ukrainian = AppLanguage(code: "uk", displayName: "Українська", flag: "🇺🇦", bundleCode: "uk",
        inheritedBundles: [], formatLocale: "uk-UA", dateLocale: "uk-UA", voiceLocale: "uk-UA",
        timeZoneOrigin: "kyiv", privacyFragment: "en", spokenTime: .ukrainian, timeVocabulary: .ukrainian,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.ukrainianCapitals)
    static let thai = AppLanguage(code: "th", displayName: "ภาษาไทย", flag: "🇹🇭", bundleCode: "th",
        inheritedBundles: [], formatLocale: "th-TH", dateLocale: "th-TH", voiceLocale: "th-TH",
        timeZoneOrigin: "bangkok", privacyFragment: "en", spokenTime: .thai, timeVocabulary: .thai,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.taiwanCapitals + DinoTimeZoneJourney.pakistaniCapitals,
        regionalTimeZoneMinimum: 30, interfaceLocale: "th-TH")
    static let malay = AppLanguage(code: "ms", displayName: "Bahasa Melayu", flag: "🇲🇾", bundleCode: "ms",
        inheritedBundles: [], formatLocale: "ms-MY", dateLocale: "ms-MY", voiceLocale: "ms-MY",
        timeZoneOrigin: "kualaLumpur", privacyFragment: "en", spokenTime: .malay, timeVocabulary: .malay,
        regionalTimeZoneCapitals: [DinoTimeZoneJourney.kualaLumpur] + DinoTimeZoneJourney.asiaPacificCapitals
            + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30, defaultDayPartSchedule: .init(night: 19, morning: 1, afternoon: 12, evening: 14))
    static let filipino = AppLanguage(code: "fil", displayName: "Filipino", flag: "🇵🇭", bundleCode: "fil",
        inheritedBundles: [], formatLocale: "fil-PH", dateLocale: "fil-PH", voiceLocale: "fil-PH",
        timeZoneOrigin: "manila", privacyFragment: "en", spokenTime: .filipino, timeVocabulary: .filipino,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.asiaPacificCapitals + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30, interfaceLocale: "fil-PH")
    static let turkish = AppLanguage(code: "tr", displayName: "Türkçe", flag: "🇹🇷", bundleCode: "tr",
        inheritedBundles: [], formatLocale: "tr-TR", dateLocale: "tr-TR", voiceLocale: "tr-TR",
        timeZoneOrigin: "ankara", privacyFragment: "en", spokenTime: .turkish, timeVocabulary: .turkish)
    static let vietnamese = AppLanguage(code: "vi", displayName: "Tiếng Việt", flag: "🇻🇳", bundleCode: "vi",
        inheritedBundles: [], formatLocale: "vi-VN", dateLocale: "vi-VN", voiceLocale: "vi-VN",
        timeZoneOrigin: "hanoi", privacyFragment: "en", spokenTime: .vietnamese, timeVocabulary: .vietnamese,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.asiaPacificCapitals)
    static let indonesian = AppLanguage(code: "id", displayName: "Bahasa Indonesia", flag: "🇮🇩", bundleCode: "id",
        inheritedBundles: [], formatLocale: "id-ID", dateLocale: "id-ID", voiceLocale: "id-ID",
        timeZoneOrigin: "jakarta", privacyFragment: "en", spokenTime: .indonesian, timeVocabulary: .indonesian,
        regionalTimeZoneCapitals: DinoTimeZoneJourney.indonesianCities + DinoTimeZoneJourney.asiaPacificCapitals
            + DinoTimeZoneJourney.pakistaniCapitals + DinoTimeZoneJourney.australianCapitals,
        regionalTimeZoneMinimum: 30)
    static let all = [dutch, english, americanEnglish, finnish, german, canadianEnglish, australianEnglish, saudiArabic, japanese, indonesian,
                      korean, thai, simplifiedChinese, traditionalChinese, hebrew, pakistaniUrdu, hindi, bangla, gujarati, malayalam,
                      kannada, marathi, odia, punjabi, tamil, telugu, french, canadianFrench, italian, spanish,
                      mexicanSpanish, europeanPortuguese, brazilianPortuguese, catalan, czech, slovak, polish, danish,
                      norwegianBokmal, swedish, croatian, serbian, slovenian, greek, hungarian, romanian, russian, ukrainian,
                      turkish, vietnamese, malay, filipino]
    private static let byCode = Dictionary(uniqueKeysWithValues: all.map { ($0.code, $0) })

    static func named(_ identifier: String) -> Self? {
        if let exact = byCode[identifier] { return exact }
        return match(identifier, among: all, code: \.code)
    }

    static func resolved(_ identifier: String) -> Self { named(identifier) ?? .english }

    static func match<T>(_ identifier: String, among choices: [T], code: KeyPath<T, String>) -> T? {
        if let exact = choices.first(where: { $0[keyPath: code].caseInsensitiveCompare(identifier) == .orderedSame }) {
            return exact
        }
        let requested = DinoLanguageTag(identifier)
        return choices.compactMap { choice in
            DinoLanguageTag(choice[keyPath: code]).matchSpecificity(for: requested).map { ($0, choice) }
        }.max { $0.0 < $1.0 }?.1
    }
}
