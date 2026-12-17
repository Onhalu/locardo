// Downloads card illustrations from `obrazek_url` into assets/cards/cNNN.webp
// so the game works offline. The images are git-ignored until their licenses
// are verified (see instruction.md, section 12.3).
//
// Usage: dart run tool/fetch_card_images.dart [--force]
import 'dart:io';

import 'package:locardo/data/card_parser.dart';

Future<void> main(List<String> args) async {
  final force = args.contains('--force');
  final parsed = parseCards(
    File('karetni_vyslap_karty.json').readAsStringSync(),
  );
  final client = HttpClient()..userAgent = 'locardo-dev';
  var downloaded = 0, skipped = 0, failed = 0, missing = 0;

  for (final card in parsed.cards) {
    final url = card.imageUrl;
    if (url == null) {
      missing++;
      stdout.writeln('– ${card.id} ${card.name}: no obrazek_url');
      continue;
    }
    final file = File(card.assetPath);
    if (!force && file.existsSync() && file.lengthSync() > 0) {
      skipped++;
      continue;
    }
    try {
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
      }
      final bytes = await response.fold<List<int>>(
        [],
        (all, chunk) => all..addAll(chunk),
      );
      await file.writeAsBytes(bytes);
      downloaded++;
      stdout.writeln('✓ ${card.id} ${card.name}');
    } on Exception catch (e) {
      failed++;
      stderr.writeln('✗ ${card.id} ${card.name}: $e');
    }
  }
  client.close();
  stdout.writeln(
    '\nDownloaded $downloaded, already present $skipped, '
    'without URL $missing, failed $failed.',
  );
  if (failed > 0) exitCode = 1;
}
