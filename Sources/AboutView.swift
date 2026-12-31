import SwiftUI

enum AppInfo {
    static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    static let website = "https://michelamaral.github.io/macos-dont-sleep/"
    static let repository = "https://github.com/michelamaral/macos-dont-sleep"
    static let releaseNotes = "\(repository)/releases/tag/v\(version)"
}

struct AboutView: View {
    let text: Strings
    let websitePath: String

    var body: some View {
        VStack(spacing: 0) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 112, height: 112)
                .accessibilityHidden(true)
            Text("Dont Sleep")
                .font(.system(size: 22, weight: .bold))
                .padding(.top, 6)
            Text("\(text.version) \(AppInfo.version)")
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
                .padding(.top, 2)
            Text(text.aboutDetail)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
            HStack(spacing: 18) {
                link(text.whatsNew, AppInfo.releaseNotes)
                link(text.website, AppInfo.website + websitePath)
                link("GitHub", AppInfo.repository)
            }
            .padding(.top, 16)
            Text("© 2026 Michel Amaral. \(text.license)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 18)
        }
        .padding(.horizontal, 28)
        .padding(.top, 14)
        .padding(.bottom, 22)
        .frame(width: 340)
    }

    private func link(_ title: String, _ address: String) -> some View {
        Link(title, destination: URL(string: address)!)
    }
}
