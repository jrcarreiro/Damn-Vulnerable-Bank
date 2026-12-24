import SwiftUI
import WebKit

struct HybridWebView: UIViewControllerRepresentable {
    @ObservedObject var model: HybridModel

    func makeUIViewController(context: Context) -> HybridViewController {
        let controller = HybridViewController(model: model)
        model.webViewController = controller
        return controller
    }

    func updateUIViewController(_ uiViewController: HybridViewController, context: Context) {}
}

final class HybridViewController: UIViewController, WKScriptMessageHandler, WKNavigationDelegate {
    private let model: HybridModel
    private var webView: WKWebView!
    private var showingCurrency = false
    private let currencyBackButton = UIButton(type: .system)

    init(model: HybridModel) {
        self.model = model
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let controller = WKUserContentController()
        controller.add(self, name: "dvb")
        let bridge = """
        window.dvb = {
          platform: 'ios',
          promptTouchID: function(reason) {
            return new Promise(function(resolve) {
              window.__dvbTouchResolve = resolve;
              window.webkit.messageHandlers.dvb.postMessage({ type: 'touchid', reason: reason || '' });
            });
          },
          request: function(url, options) {
            return new Promise(function(resolve) {
              var id = String(Date.now()) + Math.random();
              window.__dvbRequests = window.__dvbRequests || {};
              window.__dvbRequests[id] = resolve;
              window.webkit.messageHandlers.dvb.postMessage({
                type: 'request',
                id: id,
                url: url,
                method: (options && options.method) || 'GET',
                headers: (options && options.headers) || {},
                body: (options && options.body) || null
              });
            });
          },
          onDeepLink: function(handler) {
            window.__dvbDeepLink = handler;
          },
          openCurrency: function(url) {
            window.webkit.messageHandlers.dvb.postMessage({ type: 'currency', url: url || 'https://www.xe.com/' });
          }
        };
        """
        controller.addUserScript(WKUserScript(source: bridge, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let configuration = WKWebViewConfiguration()
        configuration.userContentController = controller
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true
        configuration.setURLSchemeHandler(BundleSchemeHandler(), forURLScheme: "dvblocal")
        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        currencyBackButton.setTitle("Back", for: .normal)
        currencyBackButton.setTitleColor(.white, for: .normal)
        currencyBackButton.backgroundColor = UIColor(red: 0.13, green: 0.59, blue: 0.95, alpha: 1)
        currencyBackButton.layer.cornerRadius = 16
        currencyBackButton.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        currencyBackButton.isHidden = true
        currencyBackButton.addTarget(self, action: #selector(closeCurrency), for: .touchUpInside)
        currencyBackButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(currencyBackButton)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            currencyBackButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            currencyBackButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16)
        ])
        if let index = URL(string: "dvblocal://app/renderer/index.html") {
            webView.load(URLRequest(url: index))
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if let message = model.runLaunchChecks() {
            let alert = UIAlertController(title: "Damn Vulnerable Bank", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .cancel))
            present(alert, animated: true)
        }
        if let link = model.pendingDeepLink {
            deliverDeepLink(link)
        }
    }

    @objc private func closeCurrency() {
        showingCurrency = false
        currencyBackButton.isHidden = true
        if let index = URL(string: "dvblocal://app/renderer/index.html") {
            webView.load(URLRequest(url: index))
        }
    }

    func deliverDeepLink(_ url: String) {
        let escaped = url.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "'", with: "\\'")
        Task { @MainActor in
            _ = try? await webView.evaluateJavaScript("window.__dvbDeepLink && window.__dvbDeepLink('\(escaped)')")
        }
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any], let type = body["type"] as? String else { return }
        if type == "currency" {
            let urlString = body["url"] as? String ?? "https://www.xe.com/"
            if let url = URL(string: urlString) {
                showingCurrency = true
                currencyBackButton.isHidden = false
                webView.load(URLRequest(url: url))
            }
            return
        }
        if type == "request" {
            Task { @MainActor in
                await self.performNativeRequest(body)
            }
            return
        }
        if type == "touchid" {
            let reason = body["reason"] as? String ?? "User fingerprint to Proceed"
            Task { @MainActor in
                let result = await model.promptTouchID(reason: reason)
                let ok = (result["ok"] as? Bool) == true
                let failReason = (result["reason"] as? String ?? "").replacingOccurrences(of: "'", with: "\\'")
                let js = "window.__dvbTouchResolve && window.__dvbTouchResolve({ ok: \(ok), reason: '\(failReason)' })"
                _ = try? await webView.evaluateJavaScript(js)
            }
        }
    }

    private func performNativeRequest(_ body: [String: Any]) async {
        let id = body["id"] as? String ?? ""
        guard let urlString = body["url"] as? String, let url = URL(string: urlString) else {
            await resolveRequest(id: id, ok: false, status: 0, text: "")
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = body["method"] as? String ?? "GET"
        if let headers = body["headers"] as? [String: String] {
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }
        if let payload = body["body"] as? String {
            request.httpBody = payload.data(using: .utf8)
        }
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            let text = String(data: data, encoding: .utf8) ?? ""
            await resolveRequest(id: id, ok: (200..<300).contains(status), status: status, text: text)
        } catch {
            await resolveRequest(id: id, ok: false, status: 0, text: "")
        }
    }

    private func resolveRequest(id: String, ok: Bool, status: Int, text: String) async {
        let payload: [String: Any] = ["ok": ok, "status": status, "text": text]
        guard let data = try? JSONSerialization.data(withJSONObject: payload),
              let json = String(data: data, encoding: .utf8) else { return }
        let escapedId = id.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "'", with: "\\'")
        let js = "window.__dvbRequests && window.__dvbRequests['\(escapedId)'] && window.__dvbRequests['\(escapedId)'](\(json))"
        _ = try? await webView.evaluateJavaScript(js)
    }
}
