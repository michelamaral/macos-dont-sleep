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
    let settings, optionsTitle: String
    let normalDetail, awakeDetail, offlineDetail, failedDetail: String
    let offlineTitle, minute, minutes: String
    let internetTitle, internetDetail, lidTitle, lidDetail, lidWarning: String
    let soundTitle, soundPreview: String
    let language, systemLanguage, quit, hint: String

    static let portuguese = Strings(
        normal: "Padrão", awake: "Nunca dorme", offline: "Sem internet", failed: "Erro",
        normalOption: "Padrão (dorme normalmente)", awakeOption: "Nunca dormir", awakeOnlineOption: "Nunca dormir (enquanto houver internet)",
        settings: "Configurações", optionsTitle: "Enquanto “Nunca dormir” estiver ligado",
        normalDetail: "Desligado. O Mac dorme normalmente.",
        awakeDetail: "Ligado. O Mac fica acordado; só a tela apaga.",
        offlineDetail: "Sem internet. O Mac pode dormir até a conexão voltar.",
        failedDetail: "O macOS não aceitou o bloqueio de repouso.",
        offlineTitle: "Dormir depois de quanto tempo sem internet?", minute: "minuto", minutes: "minutos",
        internetTitle: "Dormir quando ficar sem internet",
        internetDetail: "Desligue para ficar acordado mesmo sem conexão.",
        lidTitle: "Ficar acordado com a tampa fechada",
        lidDetail: "O Mac continua ligado mesmo com a tampa fechada.",
        lidWarning: "Não guarde o Mac na mochila com esta opção em uso: ele pode esquentar e gastar a bateria.",
        soundTitle: "Avisar com som ao fechar a tampa", soundPreview: "Ouvir o som",
        language: "Idioma", systemLanguage: "Idioma do sistema", quit: "Sair (volta ao padrão)",
        hint: "Clique para alternar. Clique direito para o menu.")

    static let english = Strings(
        normal: "Default", awake: "Never sleeps", offline: "No internet", failed: "Error",
        normalOption: "Default (sleeps normally)", awakeOption: "Never sleep", awakeOnlineOption: "Never sleep (while online)",
        settings: "Settings", optionsTitle: "While “Never sleep” is on",
        normalDetail: "Off. The Mac sleeps as usual.",
        awakeDetail: "On. The Mac stays awake; only the display turns off.",
        offlineDetail: "No internet. The Mac can sleep until the connection returns.",
        failedDetail: "macOS did not accept the request to block sleep.",
        offlineTitle: "Sleep after how long without internet?", minute: "minute", minutes: "minutes",
        internetTitle: "Sleep when there is no internet",
        internetDetail: "Turn this off to stay awake even while offline.",
        lidTitle: "Stay awake with the lid closed",
        lidDetail: "The Mac keeps running even when the lid is closed.",
        lidWarning: "Do not put the Mac in a bag while this is in use: it can overheat and drain the battery.",
        soundTitle: "Play a sound when the lid closes", soundPreview: "Play the sound",
        language: "Language", systemLanguage: "System language", quit: "Quit (back to default)",
        hint: "Click to switch. Right-click for the menu.")
}
