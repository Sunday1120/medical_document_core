import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('命令行可用仓库内样例输出 UTF-8 JSON', () async {
    final result = await _run(['example/data/outpatient.txt']);
    expect(result.exitCode, 0, reason: result.stderr.toString());
    expect(result.stderr, isEmpty);
    final payload = jsonDecode(result.stdout as String) as Map;
    expect(payload['documentType'], 'outpatientRecord');
    expect(payload['redactedText'], contains('姓名：[PATIENT]'));
  });

  test('命令行处理帮助、缺少参数和读取失败', () async {
    final help = await _run(['--help']);
    expect(help.exitCode, 0);
    expect(help.stdout, contains('UTF-8'));

    final usage = await _run([]);
    expect(usage.exitCode, 64);
    expect(usage.stdout, isEmpty);

    final missing = await _run(['example/data/missing.txt']);
    expect(missing.exitCode, 66);
    expect(missing.stdout, isEmpty);
    expect(missing.stderr, contains('无法读取'));
  });
}

Future<ProcessResult> _run(List<String> args) => Process.run(
  Platform.resolvedExecutable,
  ['run', 'bin/medical_document_core.dart', ...args],
  stdoutEncoding: utf8,
  stderrEncoding: utf8,
);
