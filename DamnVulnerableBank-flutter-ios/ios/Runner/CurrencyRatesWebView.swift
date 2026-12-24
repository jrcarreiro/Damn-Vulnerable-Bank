import Flutter
import UIKit
import WebKit

final class CurrencyRatesWebViewFactory: NSObject, FlutterPlatformViewFactory {
  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    let params = args as? [String: Any]
    let url = params?["url"] as? String
    return CurrencyRatesWebView(frame: frame, url: url)
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }
}

final class CurrencyRatesWebView: NSObject, FlutterPlatformView {
  private let webView: WKWebView

  init(frame: CGRect, url: String?) {
    let configuration = WKWebViewConfiguration()
    configuration.defaultWebpagePreferences.allowsContentJavaScript = true
    webView = WKWebView(frame: frame, configuration: configuration)
    super.init()
    loadUrl(url)
  }

  func view() -> UIView {
    webView
  }

  /// Android `WebView.loadUrl`. A missing extras-present `url` query is null.
  private func loadUrl(_ url: String?) {
    if let url, let parsed = URL(string: url) {
      webView.load(URLRequest(url: parsed))
      return
    }
    loadNullUrl()
  }

  /// Null-URL load analog of Android `loadUrl(null)`.
  /// Uses a URL request whose URL is null and invokes the web view load.
  private func loadNullUrl() {
    let request = NSURLRequest()
    webView.perform(NSSelectorFromString("loadRequest:"), with: request)
  }
}
