// Code rules a script can catch. Run: dart run tool/check.dart
import 'dart:io';

const maxLines = 150; // CODE-1

void main() {
  final problems = <String>[];
  for (final f in Directory(
    'lib',
  ).listSync(recursive: true).whereType<File>()) {
    if (!f.path.endsWith('.dart')) continue;
    final n = f.readAsLinesSync().length;
    if (n > maxLines) {
      problems.add('${f.path}  [CODE-1] $n lines; split it (max $maxLines)');
    }
    // CODE-3: colours are set only in core/brand/colors.dart.
    if (!f.path.contains('core/brand/') &&
        RegExp(
          r'Color\(0x|(?<![A-Za-z])Colors\.(?!transparent)',
        ).hasMatch(f.readAsStringSync())) {
      problems.add('${f.path}  [CODE-3] colour set here; use VonkyColors');
    }
  }
  if (problems.isEmpty) {
    stdout.writeln('Code rules: no problems.');
  } else {
    stderr.writeln(problems.join('\n'));
    exit(1);
  }
}
