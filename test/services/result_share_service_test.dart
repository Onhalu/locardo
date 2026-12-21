import 'package:flutter_test/flutter_test.dart';
import 'package:locardo/services/result_share_service.dart';

void main() {
  const service = ResultShareService();

  test('Facebook share URL points at the score-specific share.php page', () {
    final url = service.facebookSharerUrl(score: 12, best: 15, lang: 'cs');
    final encoded = Uri.encodeComponent(
      'https://locardo.limitlessdreams.cz/share.php?score=12&best=15&lang=cs',
    );

    expect(
      url,
      'https://www.facebook.com/sharer/sharer.php?u=$encoded',
    );
    expect(url, contains('share.php'));
    expect(
      url,
      isNot(
        'https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent('https://locardo.limitlessdreams.cz/')}',
      ),
    );
  });

  test('share page URI clamps scores and falls back to Czech', () {
    final uri = service.sharePageUri(score: -3, best: 12000, lang: 'fr');
    expect(
      uri.toString(),
      'https://locardo.limitlessdreams.cz/share.php?score=0&best=9999&lang=cs',
    );
  });
}
