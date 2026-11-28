import SwiftUI
import CoreText

@main struct MyApp: App {
    init() {
        if let url = Bundle.main.url(forResource: "NotoSansKR", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
