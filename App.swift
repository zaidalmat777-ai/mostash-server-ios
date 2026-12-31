import SwiftUI
import WebKit
import UIKit

@main
struct MostashServerApp: App {
    var body: some Scene {
        WindowGroup {
            ServerWebView()
                .preferredColorScheme(.dark)
        }
    }
}

struct ServerWebView: View {
    @State private var canGoBack = false
    @State private var isLoading = true
    @State private var reloadToken = UUID()

    private let homeURL = URL(string: "https://mostashsrv-ky8ow4ai.manus.space/")!

    var body: some View {
        ZStack(alignment: .top) {
            Color(red: 0.055, green: 0.06, blue: 0.085).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack(spacing: 18) {
                    Button { NotificationCenter.default.post(name: .mostashGoBack, object: nil) } label: {
                        Image(systemName: "chevron.backward").font(.system(size: 17, weight: .semibold))
                    }.disabled(!canGoBack).opacity(canGoBack ? 1 : 0.35)
                    Spacer()
                    Text("MOSTASH SERVER").font(.system(size: 14, weight: .bold, design: .rounded)).tracking(1.4)
                    Spacer()
                    Button { reloadToken = UUID() } label: {
                        Image(systemName: "arrow.clockwise").font(.system(size: 17, weight: .semibold))
                    }
                }
                .foregroundStyle(Color(red: 0.82, green: 0.75, blue: 1))
                .padding(.horizontal, 18).padding(.vertical, 13)
                .background(Color(red: 0.085, green: 0.075, blue: 0.13))
                ZStack {
                    WebView(url: homeURL, reloadToken: reloadToken, canGoBack: $canGoBack, isLoading: $isLoading)
                    if isLoading {
                        ProgressView().tint(Color.purple).padding(18)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct WebView: UIViewRepresentable {
    let url: URL
    let reloadToken: UUID
    @Binding var canGoBack: Bool
    @Binding var isLoading: Bool

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let view = WKWebView(frame: .zero, configuration: config)
        view.navigationDelegate = context.coordinator
        view.allowsBackForwardNavigationGestures = true
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.isOpaque = false
        view.backgroundColor = UIColor(red: 0.055, green: 0.06, blue: 0.085, alpha: 1)
        view.scrollView.backgroundColor = view.backgroundColor
        view.load(URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 45))
        context.coordinator.webView = view
        NotificationCenter.default.addObserver(context.coordinator, selector: #selector(Coordinator.goBack), name: .mostashGoBack, object: nil)
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        if context.coordinator.lastReloadToken != reloadToken {
            context.coordinator.lastReloadToken = reloadToken
            uiView.reload()
        }
        canGoBack = uiView.canGoBack
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebView
        weak var webView: WKWebView?
        var lastReloadToken = UUID()
        init(_ parent: WebView) { self.parent = parent }
        @objc func goBack() { if webView?.canGoBack == true { webView?.goBack() } }
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            DispatchQueue.main.async { self.parent.isLoading = true; self.parent.canGoBack = webView.canGoBack }
        }
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            DispatchQueue.main.async { self.parent.isLoading = false; self.parent.canGoBack = webView.canGoBack }
        }
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            DispatchQueue.main.async { self.parent.isLoading = false }
        }
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            DispatchQueue.main.async { self.parent.isLoading = false }
        }
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let target = navigationAction.request.url else { decisionHandler(.cancel); return }
            if target.scheme == "https" || target.scheme == "http" { decisionHandler(.allow) }
            else { decisionHandler(.cancel) }
        }
    }
}

extension Notification.Name { static let mostashGoBack = Notification.Name("mostashGoBack") }
