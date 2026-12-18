// Regenerates assets/cards/c001.webp … c100.webp from
// https://limitlessdreams.cz/cesko_spolu/img/{id}.webp (including 16 and 98).
//
// White paper is keyed to alpha and the ink is recoloured to Forest #35483C.
// Requires Python 3 with Pillow and NumPy (`pip install pillow numpy`).
//
// Usage: dart run tool/prepare_card_images.dart
import 'dart:io';

Future<void> main() async {
  final script = File('tool/prepare_card_images.py');
  if (!script.existsSync()) {
    stderr.writeln(
      'Missing ${script.path}. Run this from the repository root.',
    );
    exit(1);
  }
  final result = await Process.run(
    'python3',
    [script.path],
    stdoutEncoding: systemEncoding,
    stderrEncoding: systemEncoding,
  );
  stdout.write(result.stdout);
  stderr.write(result.stderr);
  exit(result.exitCode);
}
