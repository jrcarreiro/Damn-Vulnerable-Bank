import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../deeplink/deep_link.dart';

class CurrencyRatesScreen extends StatelessWidget {
  const CurrencyRatesScreen({super.key, this.launch});

  /// Null extras analog when opened from the dashboard.
  final DeepLinkTarget? launch;

  static const String viewType = 'damnvulnerablebank/currency_webview';

  @override
  Widget build(BuildContext context) {
    final target =
        launch ??
        DeepLinkTarget.currency(
          uri: Uri(scheme: 'dvbflutter', host: 'xe.com'),
          extrasPresent: false,
          missingDataUri: false,
        );
    final url = currencyUrlToLoad(target);
    return Scaffold(
      body: UiKitView(
        viewType: viewType,
        creationParams: <String, dynamic>{'url': url},
        creationParamsCodec: const StandardMessageCodec(),
      ),
    );
  }
}
