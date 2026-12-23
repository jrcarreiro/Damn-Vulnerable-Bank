import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../deeplink/deep_link.dart';

class CurrencyRatesScreen extends StatefulWidget {
  const CurrencyRatesScreen({super.key, this.launch});

  /// Null extras analog when opened from the dashboard.
  final DeepLinkTarget? launch;

  @override
  State<CurrencyRatesScreen> createState() => _CurrencyRatesScreenState();
}

class _CurrencyRatesScreenState extends State<CurrencyRatesScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);
    final target = widget.launch ??
        DeepLinkTarget.currency(
          uri: Uri(scheme: 'dvbflutter', host: 'xe.com'),
          extrasPresent: false,
          missingDataUri: false,
        );
    final url = currencyUrlToLoad(target);
    if (url != null) {
      _controller.loadRequest(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WebViewWidget(controller: _controller),
    );
  }
}
