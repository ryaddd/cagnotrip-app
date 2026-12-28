import SwiftUI
import WebKit

@main
struct CagnotripApp: App {
    var body: some Scene {
        WindowGroup {
            PageCagnotrip()
                .ignoresSafeArea() // la photo monte sous l'heure ; la page garde elle-même ses marges
                .preferredColorScheme(.dark) // heure et batterie en blanc, sur la photo
                .background(Color("Fond").ignoresSafeArea())
        }
    }
}

/// Affiche la version visiteurs, embarquée dans l'app : elle s'ouvre donc sans connexion.
struct PageCagnotrip: UIViewRepresentable {
    func makeCoordinator() -> Liens { Liens() }

    func makeUIView(context: Context) -> WKWebView {
        let vue = WKWebView()
        vue.navigationDelegate = context.coordinator
        vue.uiDelegate = context.coordinator
        vue.overrideUserInterfaceStyle = .light // la page et ses menus restent clairs
        vue.isOpaque = false
        vue.backgroundColor = UIColor(named: "Fond")
        vue.scrollView.contentInsetAdjustmentBehavior = .never // la page gère elle-même le bas de l'écran
        if let dossier = Bundle.main.url(forResource: "en-ligne", withExtension: nil) {
            vue.loadFileURL(dossier.appendingPathComponent("index.html"), allowingReadAccessTo: dossier)
        }
        return vue
    }

    func updateUIView(_ vue: WKWebView, context: Context) {}
}

/// Les liens de réservation s'ouvrent dans Safari ou dans l'app du site (Booking, Ryanair…).
final class Liens: NSObject, WKNavigationDelegate, WKUIDelegate {
    private func ouvre(_ url: URL?) {
        if let url, ["https", "http"].contains(url.scheme) { UIApplication.shared.open(url) }
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if action.targetFrame != nil, action.request.url?.isFileURL == false {
            ouvre(action.request.url)
            decisionHandler(.cancel)
        } else {
            decisionHandler(.allow)
        }
    }

    // Liens qui demandent un nouvel onglet
    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        ouvre(action.request.url)
        return nil
    }
}
