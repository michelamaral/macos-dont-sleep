import Foundation

enum Language: String, CaseIterable {
    case portuguese = "pt-BR"
    case english = "en"

    static var system: Language {
        (Locale.preferredLanguages.first ?? "").lowercased().hasPrefix("pt") ? .portuguese : .english
    }

    static var chosen: Language? {
        get { UserDefaults.standard.string(forKey: "language").flatMap(Language.init) }
        set {
            if let newValue {
                UserDefaults.standard.set(newValue.rawValue, forKey: "language")
            } else {
                UserDefaults.standard.removeObject(forKey: "language")
            }
        }
    }

    static var current: Language { chosen ?? system }

    var name: String { self == .portuguese ? "Português (Brasil)" : "English" }
    var text: Strings { self == .portuguese ? .portuguese : .english }
}

struct Strings {
    let normal, awake, offline, failed: String
    let normalOption, awakeOption, awakeOnlineOption: String
    let settings, settingsNote: String
    let offlineTitle, minutes: String
    let internetTitle, internetDetail, lidTitle, lidDetail, lidWarning: String
    let language, systemLanguage, quit, hint: String

    static let portuguese = Strings(
        normal: "Padrão", awake: "Nunca dorme", offline: "Sem internet", failed: "Erro",
        normalOption: "Padrão (dorme normalmente)", awakeOption: "Nunca dormir", awakeOnlineOption: "Nunca dormir (enquanto houver internet)",
        settings: "Configurações", settingsNote: "Estas opções só valem no modo “Nunca dorme”.",
        offlineTitle: "Tempo sem conexão antes de dormir", minutes: "min",
        internetTitle: "Dormir quando ficar sem internet",
        internetDetail: "Quando a conexão cai, o Mac volta a dormir normalmente. Desligue para ignorar a internet.",
        lidTitle: "Ficar acordado com a tampa fechada",
        lidDetail: "O Mac continua ligado mesmo com a tampa fechada.",
        lidWarning: "Não guarde o Mac na mochila com esta opção em uso: ele pode esquentar e gastar a bateria.",
        language: "Idioma", systemLanguage: "Idioma do sistema", quit: "Sair (volta ao padrão)",
        hint: "Clique para alternar. Clique direito para o menu.")

    static let english = Strings(
        normal: "Default", awake: "Never sleeps", offline: "No internet", failed: "Error",
        normalOption: "Default (sleeps normally)", awakeOption: "Never sleep", awakeOnlineOption: "Never sleep (while online)",
        settings: "Settings", settingsNote: "These options only apply in “Never sleeps” mode.",
        offlineTitle: "Time offline before sleeping", minutes: "min",
        internetTitle: "Sleep when there is no internet",
        internetDetail: "When the connection drops, the Mac sleeps as usual again. Turn this off to ignore the connection.",
        lidTitle: "Stay awake with the lid closed",
        lidDetail: "The Mac keeps running even when the lid is closed.",
        lidWarning: "Do not put the Mac in a bag while this is in use: it can overheat and drain the battery.",
        language: "Language", systemLanguage: "System language", quit: "Quit (back to default)",
        hint: "Click to switch. Right-click for the menu.")
}
