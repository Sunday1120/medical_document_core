import 'package:medical_document_core/src/redaction_service.dart';
import 'package:test/test.dart';

void main() {
  final RedactionService service = RedactionService();

  group('redactSegments identity replacement', () {
    test('replaces labeled patient names with [PATIENT]', () {
      final List<String> segments = service.redactSegments('''
姓名：示例甲
出院诊断：2型糖尿病
''');

      expect(segments, contains('姓名：[PATIENT]'));
      expect(segments.join('\n'), isNot(contains('示例甲')));
    });

    test('normalizes half-width name labels and keeps trailing fields', () {
      final List<String> segments = service.redactSegments('姓名: 示例甲 性别：男');

      expect(segments.single, '姓名：[PATIENT] 性别：男');
    });

    test('replaces every labeled name occurrence', () {
      final List<String> segments = service.redactSegments('''
姓名：示例甲
姓名：李四
''');

      expect(segments, hasLength(2));
      expect(segments.toSet(), <String>{'姓名：[PATIENT]'});
    });

    test('replaces 18-digit identity numbers with [ID]', () {
      final List<String> segments = service.redactSegments('''
身份证号：000000199001011234
出院诊断：2型糖尿病
''');

      expect(segments, contains('身份证号：[ID]'));
      expect(segments.join('\n'), isNot(contains('000000199001011234')));
    });

    test('replaces identity numbers with X or x checksum suffix', () {
      final List<String> segments = service.redactSegments('''
身份证号：00000019900101123X
家属证件：00000019900101123x
''');

      expect(segments, <String>['身份证号：[ID]', '家属证件：[ID]']);
    });

    test('replaces mobile numbers with [PHONE]', () {
      final List<String> segments = service.redactSegments('''
联系电话：10000000000
出院诊断：2型糖尿病
''');

      expect(segments, contains('联系电话：[PHONE]'));
      expect(segments.join('\n'), isNot(contains('10000000000')));
    });

    test('redacts mobile numbers behind a +86 country prefix', () {
      final List<String> segments = service.redactSegments(
        '联系电话：+8610000000000',
      );

      expect(segments.single, '联系电话：+86[PHONE]');
    });

    test('replaces 患者-labeled names with [PATIENT]', () {
      final List<String> segments = service.redactSegments('患者：李四');

      expect(segments.single, '患者：[PATIENT]');
    });

    test('replaces 15-digit legacy identity numbers with [ID]', () {
      final List<String> segments = service.redactSegments(
        '身份证号：000000900101123',
      );

      expect(segments.single, '身份证号：[ID]');
    });

    test('redacts phone numbers split by space or hyphen separators', () {
      final List<String> segments = service.redactSegments('''
电话：138 1234 5678
备用：138-1234-5678
''');

      expect(segments, <String>['电话：[PHONE]', '备用：[PHONE]']);
    });

    test('redacts name, id and phone together on mixed text', () {
      final List<String> segments = service.redactSegments('''
姓名：示例甲 电话10000000000
身份证号：000000199001011234
出院诊断：2型糖尿病
''');

      expect(segments, <String>[
        '姓名：[PATIENT] 电话[PHONE]',
        '身份证号：[ID]',
        '出院诊断：2型糖尿病',
      ]);
    });
  });

  group('redactSegments segmentation', () {
    test('drops empty lines and trims surrounding whitespace', () {
      final List<String> segments = service.redactSegments(
        '出院小结\n\n  出院诊断：2型糖尿病  \n\n',
      );

      expect(segments, <String>['出院小结', '出院诊断：2型糖尿病']);
    });

    test('returns an empty list for whitespace-only input', () {
      expect(service.redactSegments(' \n \n'), isEmpty);
    });
  });

  group('redactSegments known limitations (pinned current behavior)', () {
    // 这些用例钉住当前实现的已知局限。若以后增强了脱敏规则，
    // 应当有意识地更新这些断言，而不是无感知地改变行为。

    test('does not redact labeled names without a colon', () {
      final List<String> segments = service.redactSegments('姓名 示例甲');

      expect(segments, contains('姓名 示例甲'));
    });

    test('over-redacts 1-leading digit runs such as specimen numbers', () {
      // `1\d{10}` 没有词边界：以 1 开头的 11 位连续数字（如检验单号）
      // 会被整体当成手机号替换。这是偏保守（多脱敏）方向的误伤。
      final List<String> segments = service.redactSegments('检验单号：12345678901');

      expect(segments.single, '检验单号：[PHONE]');
    });
  });
}
