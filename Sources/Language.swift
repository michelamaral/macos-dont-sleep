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
    let normalOption, awakeOption: String
    let language, systemLanguage, quit, hint: String

    static let portuguese = Strings(
        normal: "Padrão", awake: "Nunca dorme", offline: "Sem internet", failed: "Erro",
        normalOption: "Padrão (dorme normalmente)", awakeOption: "Nunca dormir (enquanto houver internet)",
        language: "Idioma", systemLanguage: "Idioma do sistema", quit: "Sair (volta ao padrão)",
        hint: "Clique para alternar. Clique direito para o menu.")

    static let english = Strings(
        normal: "Default", awake: "Never sleeps", offline: "No internet", failed: "Error",
        normalOption: "Default (sleeps normally)", awakeOption: "Never sleep (while online)",
        language: "Language", systemLanguage: "System language", quit: "Quit (back to default)",
        hint: "Click to switch. Right-click for the menu.")
}
