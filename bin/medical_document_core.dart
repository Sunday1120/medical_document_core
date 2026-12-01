import 'dart:convert';
import 'dart:io';

import 'package:medical_document_core/medical_document_core.dart';

const _usage = '用法：dart run medical_document_core <UTF-8 文本文件>';

Future<void> main(List<String> args) async {
  if (args.length == 1 && (args.single == '--help' || args.single == '-h')) {
    stdout.encoding = utf8;
    stdout.writeln(_usage);
    return;
  }
  stderr.encoding = utf8;
  if (args.length != 1 || args.single.isEmpty) {
    stderr.writeln(_usage);
    exitCode = 64;
    return;
  }

  final String text;
  try {
    text = await File(args.single).readAsString(encoding: utf8);
  } on FileSystemException {
    stderr.writeln('无法读取输入文件。');
    exitCode = 66;
    return;
  } on FormatException {
    stderr.writeln('输入文件需使用 UTF-8 编码。');
    exitCode = 65;
    return;
  }

  const analyzer = MedicalDocumentAnalyzer();
  const encoder = JsonEncoder.withIndent('  ');
  stdout.encoding = utf8;
  stdout.writeln(encoder.convert(analyzer.analyze(text).toJson()));
}
