import 'package:app_links/app_links.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'deeplink/deep_link.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Uri? initialLink;
  try {
    initialLink = await AppLinks().getInitialLink();
  } catch (_) {
    initialLink = null;
  }
  initialLink ??= _linkFromDefaultRoute();
  runApp(BankApp(initialLink: initialLink));
}

Uri? _linkFromDefaultRoute() {
  final route =
      WidgetsBinding.instance.platformDispatcher.defaultRouteName;
  final target = parseDeepLinkString(route);
  if (!target.isColdStartTarget) {
    return null;
  }
  return Uri.tryParse(route);
}
