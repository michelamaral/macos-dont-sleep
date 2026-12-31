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
    let lowBattery, lowBatteryDetail, batteryTitle, batteryDetail, batteryLimit: String
    let internetTitle, internetDetail, lidTitle, lidDetail, lidWarning: String
    let soundTitle, soundChoice, soundVolume, soundPreview, chooseFile, chooseFileMessage, badFile: String
    let soundNames: [LidSound: String]
    let language, systemLanguage, openAtLogin, quit, hint: String
    let about, version, aboutDetail, whatsNew, website, license: String

    static let portuguese = Strings(
        normal: "Padrão", awake: "Nunca dorme", offline: "Sem internet", failed: "Erro",
        normalOption: "Padrão (dorme normalmente)", awakeOption: "Nunca dormir", awakeOnlineOption: "Nunca dormir (enquanto houver internet)",
        settings: "Configurações", optionsTitle: "Enquanto “Nunca dormir” estiver ligado",
        normalDetail: "Desligado. O Mac dorme normalmente.",
        awakeDetail: "Ligado. O Mac fica acordado; só a tela apaga.",
        offlineDetail: "Sem internet. O Mac pode dormir até a conexão voltar.",
        failedDetail: "O macOS não aceitou o bloqueio de repouso.",
        offlineTitle: "Dormir depois de quanto tempo sem internet?", minute: "minuto", minutes: "minutos",
        lowBattery: "Bateria fraca", lowBatteryDetail: "Bateria acabando. O Mac pode dormir até você ligar o carregador.",
        batteryTitle: "Dormir quando a bateria estiver acabando",
        batteryDetail: "Avisa em inglês, com a voz do som da tampa, e deixa o Mac dormir até você ligar o carregador.",
        batteryLimit: "Avisar com quanta bateria?",
        internetTitle: "Dormir quando ficar sem internet",
        internetDetail: "Desligue para ficar acordado mesmo sem conexão.",
        lidTitle: "Ficar acordado com a tampa fechada",
        lidDetail: "O Mac continua ligado mesmo com a tampa fechada.",
        lidWarning: "Não guarde o Mac na mochila com esta opção em uso: ele pode esquentar e gastar a bateria.",
        soundTitle: "Avisar com som ao fechar a tampa", soundChoice: "Qual som?", soundVolume: "Em qual volume?", soundPreview: "Ouvir o som",
        chooseFile: "Escolher arquivo…", chooseFileMessage: "Escolha um arquivo de áudio. Ele toca por até 30 segundos.",
        badFile: "Não consegui tocar esse arquivo.",
        soundNames: [.clown: "Palhaço", .squirrel: "Esquilo", .robot: "Robô", .monster: "Monstrinho", .ghost: "Fantasma",
                     .aliens: "Alienígenas", .bubbles: "Debaixo d’água", .giant: "Gigante", .grandma: "Vovó", .choir: "Coral"],
        language: "Idioma", systemLanguage: "Idioma do sistema", openAtLogin: "Abrir ao iniciar a sessão", quit: "Sair (volta ao padrão)",
        hint: "Clique para alternar. Clique direito para o menu.",
        about: "Sobre o Dont Sleep", version: "Versão", aboutDetail: "Mantém seu Mac acordado enquanto há internet.",
        whatsNew: "Novidades", website: "Site", license: "Licença MIT.")

    static let english = Strings(
        normal: "Default", awake: "Never sleeps", offline: "No internet", failed: "Error",
        normalOption: "Default (sleeps normally)", awakeOption: "Never sleep", awakeOnlineOption: "Never sleep (while online)",
        settings: "Settings", optionsTitle: "While “Never sleep” is on",
        normalDetail: "Off. The Mac sleeps as usual.",
        awakeDetail: "On. The Mac stays awake; only the display turns off.",
        offlineDetail: "No internet. The Mac can sleep until the connection returns.",
        failedDetail: "macOS did not accept the request to block sleep.",
        offlineTitle: "Sleep after how long without internet?", minute: "minute", minutes: "minutes",
        lowBattery: "Low battery", lowBatteryDetail: "Battery running low. The Mac can sleep until you plug it in.",
        batteryTitle: "Sleep when the battery is running low",
        batteryDetail: "Warns you with the voice of the lid sound, then lets the Mac sleep until you plug it in.",
        batteryLimit: "Warn at what battery level?",
        internetTitle: "Sleep when there is no internet",
        internetDetail: "Turn this off to stay awake even while offline.",
        lidTitle: "Stay awake with the lid closed",
        lidDetail: "The Mac keeps running even when the lid is closed.",
        lidWarning: "Do not put the Mac in a bag while this is in use: it can overheat and drain the battery.",
        soundTitle: "Play a sound when the lid closes", soundChoice: "Which sound?", soundVolume: "At what volume?", soundPreview: "Play the sound",
        chooseFile: "Choose a file…", chooseFileMessage: "Choose an audio file. It plays for up to 30 seconds.",
        badFile: "This file could not be played.",
        soundNames: [.clown: "Clown", .squirrel: "Squirrel", .robot: "Robot", .monster: "Little monster", .ghost: "Ghost",
                     .aliens: "Aliens", .bubbles: "Underwater", .giant: "Giant", .grandma: "Grandma", .choir: "Choir"],
        language: "Language", systemLanguage: "System language", openAtLogin: "Open at login", quit: "Quit (back to default)",
        hint: "Click to switch. Right-click for the menu.",
        about: "About Dont Sleep", version: "Version", aboutDetail: "Keeps your Mac awake while it is online.",
        whatsNew: "What’s new", website: "Website", license: "MIT License.")
}
