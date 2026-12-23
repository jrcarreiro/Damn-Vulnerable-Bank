import 'package:damn_vulnerable_bank_flutter/crypto/encrypt_decrypt.dart';
import 'package:damn_vulnerable_bank_flutter/deeplink/deep_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('XOR plus Base64 round trip matches the health blob secret', () {
    const payload = '{"username":"alice","password":"secret"}';
    final encrypted = EncryptDecrypt.encrypt(payload);
    expect(EncryptDecrypt.decrypt(encrypted), payload);

    const blob =
        'GmdBWksdEwAZFAlLVEdDX1FKS0JtQU1DHggaBkNXQQFjTkdBTUMJBgMCFQUIFA5MXUFPDxUdBg4PCkNWY05HQU1DFAYaDwgDBlhTTkUSAgwfHQcJBk9rWkkTbRw=';
    final decrypted = EncryptDecrypt.decrypt(blob);
    expect(decrypted.contains('status'), isTrue);
  });

  test('currency extras-null launches ignore the url query', () {
    expect(
      currencyUrlToLoad(parseDeepLink(Uri.parse('dvbflutter://xe.com'))),
      'https://www.xe.com/',
    );
    expect(
      currencyUrlToLoad(
        parseDeepLink(
          Uri.parse('dvbflutter://xe.com/?url=https://example.test'),
        ),
      ),
      'https://www.xe.com/',
    );
  });

  test('currency extras-present launches load url or a null url', () {
    expect(
      currencyUrlToLoad(
        parseDeepLink(
          Uri.parse('dvbflutter://xe.com/?extras=1&url=https://example.test'),
        ),
      ),
      'https://example.test',
    );
    expect(
      currencyUrlToLoad(
        parseDeepLink(Uri.parse('dvbflutter://xe.com/?extras=1')),
      ),
      isNull,
    );
    expect(
      currencyLoadKind(
        currencyUrlToLoad(
          parseDeepLink(Uri.parse('dvbflutter://xe.com/?extras=1')),
        ),
      ),
      CurrencyLoadKind.nullUrl,
    );
  });

  test('missing-data extras launch fails like the Android null data crash', () {
    final target = parseDeepLink(
      Uri.parse('dvbflutter://missing-data?extras=1'),
    );
    expect(target.missingDataUri, isTrue);
    expect(() => currencyUrlToLoad(target), throwsStateError);
  });

  test('empty transfer fields reach integer parse and throw', () {
    expect(() => int.parse(''), throwsFormatException);
    expect(() => int.parse('12.5'), throwsFormatException);
  });

  test(
    'ungated balance and transfer routes parse without a transactions route',
    () {
      expect(
        parseDeepLink(Uri.parse('dvbflutter://balance')).kind,
        DeepLinkKind.balance,
      );
      expect(
        parseDeepLink(Uri.parse('dvbflutter://transfer')).kind,
        DeepLinkKind.transfer,
      );
      expect(
        parseDeepLink(Uri.parse('dvbflutter://transactions')).kind,
        DeepLinkKind.none,
      );
    },
  );
}
