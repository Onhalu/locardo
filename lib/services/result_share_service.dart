import '../core/providers.dart';

/// Builds public share URLs for a finished Locardo run.
class ResultShareService {
  const ResultShareService();

  static const facebookSharer = 'https://www.facebook.com/sharer/sharer.php';

  /// Canonical landing page Facebook crawls for a score-specific preview.
  Uri sharePageUri({
    required int score,
    required int best,
    required String lang,
  }) {
    final safeLang = supportedLanguageCodes.contains(lang) ? lang : 'cs';
    return Uri.parse('$gameUrl/share.php').replace(
      queryParameters: {
        'score': '${score.clamp(0, 9999)}',
        'best': '${best.clamp(0, 9999)}',
        'lang': safeLang,
      },
    );
  }

  /// Facebook sharer URL whose `u` parameter is the encoded [sharePageUri].
  String facebookSharerUrl({
    required int score,
    required int best,
    required String lang,
  }) {
    final page = sharePageUri(score: score, best: best, lang: lang);
    return '$facebookSharer?u=${Uri.encodeComponent(page.toString())}';
  }
}
