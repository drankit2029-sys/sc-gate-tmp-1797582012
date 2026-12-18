/// Content compiler CLI: templates in, verified question pack + manifest out.
///
/// Usage (from the package root):
///   dart run tool/generate_pack.dart --in content/templates \
///     --out assets/question_bank/generated_v1.json \
///     --manifest content/manifest_v1.json --pack-id generated_v1
///
/// `--in` accepts a directory of template JSON files or a single file holding
/// one object or an array of objects. `--max-per-template` caps variants per
/// template (default: the template's own maxVariants).
library;

import 'dart:convert';
import 'dart:io';

import 'package:study_companion/core/question/content_compiler.dart';

Future<void> main(List<String> args) async {
  String? inPath;
  String? outPath;
  String? manifestPath;
  var packId = 'generated_v1';
  var maxPerTemplate = 0;

  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--in':
        inPath = args[++i];
      case '--out':
        outPath = args[++i];
      case '--manifest':
        manifestPath = args[++i];
      case '--pack-id':
        packId = args[++i];
      case '--max-per-template':
        maxPerTemplate = int.parse(args[++i]);
      default:
        stderr.writeln('Unknown argument: ${args[i]}');
        exit(64);
    }
  }
  if (inPath == null || outPath == null) {
    stderr.writeln(
      'usage: dart run tool/generate_pack.dart --in <dir|file> --out <pack.json> '
      '[--manifest <manifest.json>] [--pack-id <id>] [--max-per-template <n>]',
    );
    exit(64);
  }

  final templates = _readTemplates(inPath);
  final report = compilePack(
    packId,
    templates,
    maxPerTemplateOverride: maxPerTemplate,
  );
  final pack = packJson(report);
  final outFile = File(outPath)..createSync(recursive: true);
  outFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(pack));

  final manifest = report.manifest();
  if (manifestPath != null) {
    File(manifestPath)
      ..createSync(recursive: true)
      ..writeAsStringSync(const JsonEncoder.withIndent('  ').convert(manifest));
  }

  stdout.writeln(
    'templates: ${manifest['templates']}  variants: ${manifest['variants']}',
  );
  stdout.writeln('by subject: ${manifest['by_subject']}');
  stdout.writeln('by type: ${manifest['by_type']}');
  stdout.writeln('by difficulty: ${manifest['by_difficulty']}');
  final errors = manifest['errors']! as List;
  if (errors.isNotEmpty) {
    stdout.writeln('errors (${errors.length}):');
    for (final e in errors.take(10)) {
      stdout.writeln('  $e');
    }
  }
  if (report.questions.isEmpty) exit(1);
}

List<Map<String, Object?>> _readTemplates(String path) {
  final entity = FileSystemEntity.typeSync(path);
  final files = <File>[];
  if (entity == FileSystemEntityType.directory) {
    for (final entry in Directory(path).listSync()) {
      if (entry is File && entry.path.endsWith('.json')) files.add(entry);
    }
    files.sort((a, b) => a.path.compareTo(b.path));
  } else if (entity == FileSystemEntityType.file) {
    files.add(File(path));
  } else {
    stderr.writeln('No such file or directory: $path');
    exit(66);
  }

  final templates = <Map<String, Object?>>[];
  for (final file in files) {
    final decoded = jsonDecode(file.readAsStringSync());
    if (decoded is List) {
      for (final item in decoded) {
        if (item is Map<String, Object?>) templates.add(item);
      }
    } else if (decoded is Map<String, Object?>) {
      templates.add(decoded);
    } else {
      stderr.writeln('${file.path}: expected an object or an array');
      exit(65);
    }
  }
  return templates;
}
