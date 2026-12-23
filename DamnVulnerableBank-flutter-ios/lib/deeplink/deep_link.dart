/// Parsed `dvbflutter` launch. Currency extras follow the Android extras rule.
class DeepLinkTarget {
  const DeepLinkTarget._({
    required this.kind,
    this.currencyUri,
    this.extrasPresent = false,
    this.missingDataUri = false,
  });

  const DeepLinkTarget.none() : this._(kind: DeepLinkKind.none);

  const DeepLinkTarget.balance() : this._(kind: DeepLinkKind.balance);

  const DeepLinkTarget.transfer() : this._(kind: DeepLinkKind.transfer);

  const DeepLinkTarget.currency({
    required Uri uri,
    required bool extrasPresent,
    required bool missingDataUri,
  }) : this._(
         kind: DeepLinkKind.currency,
         currencyUri: uri,
         extrasPresent: extrasPresent,
         missingDataUri: missingDataUri,
       );

  final DeepLinkKind kind;
  final Uri? currencyUri;
  final bool extrasPresent;
  final bool missingDataUri;

  bool get isColdStartTarget => kind != DeepLinkKind.none;
}

enum DeepLinkKind { none, balance, transfer, currency }

DeepLinkTarget parseDeepLink(Uri? uri) {
  if (uri == null) {
    return const DeepLinkTarget.none();
  }
  final parsed = uri.scheme.isEmpty && uri.toString().startsWith('dvbflutter:')
      ? Uri.parse(uri.toString())
      : uri;
  if (parsed.scheme != 'dvbflutter') {
    return const DeepLinkTarget.none();
  }
  final host = parsed.host;
  if (host == 'balance') {
    return const DeepLinkTarget.balance();
  }
  if (host == 'transfer') {
    return const DeepLinkTarget.transfer();
  }
  if (host == 'xe.com' || host == 'missing-data') {
    final extrasPresent = parsed.queryParameters['extras'] == '1';
    final missingDataUri = extrasPresent && host == 'missing-data';
    return DeepLinkTarget.currency(
      uri: parsed,
      extrasPresent: extrasPresent,
      missingDataUri: missingDataUri,
    );
  }
  return const DeepLinkTarget.none();
}

DeepLinkTarget parseDeepLinkString(String? value) {
  if (value == null || value.isEmpty || value == '/') {
    return const DeepLinkTarget.none();
  }
  return parseDeepLink(Uri.tryParse(value));
}

/// Currency Rates URL selection matching Android extras behavior.
///
/// Returns `https://www.xe.com/` when extras are null.
/// Returns the query `url` when extras are present, including a null URL
/// when that query is missing.
/// Throws when extras are present and the data URI is missing.
String? currencyUrlToLoad(DeepLinkTarget target) {
  if (target.kind != DeepLinkKind.currency) {
    return 'https://www.xe.com/';
  }
  if (!target.extrasPresent) {
    return 'https://www.xe.com/';
  }
  if (target.missingDataUri) {
    throw StateError('Currency Rates data URI is missing');
  }
  return target.currencyUri?.queryParameters['url'];
}

/// How Currency Rates applies [currencyUrlToLoad].
/// A null URL is a null-URL load, matching Android `loadUrl(null)`.
enum CurrencyLoadKind { request, nullUrl }

CurrencyLoadKind currencyLoadKind(String? url) {
  return url == null ? CurrencyLoadKind.nullUrl : CurrencyLoadKind.request;
}
