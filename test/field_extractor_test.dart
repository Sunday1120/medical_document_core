import 'package:medical_document_core/src/field_extractor.dart';
import 'package:test/test.dart';

void main() {
  final FieldExtractor extractor = FieldExtractor();

  group('single-field capture', () {
    test('captures each diagnosis label variant', () {
      const Map<String, String> samples = <String, String>{
        '出院诊断：2型糖尿病': '2型糖尿病',
        '门诊诊断：高血压2级': '高血压2级',
        '急诊诊断：急性胃肠炎': '急性胃肠炎',
        '初步诊断：上呼吸道感染': '上呼吸道感染',
        '主要诊断：冠心病': '冠心病',
        '诊断：缺铁性贫血': '缺铁性贫血',
      };

      samples.forEach((String text, String expected) {
        final Map<String, String> fields = extractor.extract(text);

        expect(fields['diagnosis'], expected, reason: text);
      });
    });

    test('captures each advice label variant', () {
      const Map<String, String> samples = <String, String>{
        '出院医嘱：一月后复诊': '一月后复诊',
        '医嘱：按时服药': '按时服药',
        '复诊建议：两周后复查': '两周后复查',
        '建议：低盐饮食': '低盐饮食',
        '处理：补液观察': '补液观察',
        '诊疗计划：继续降压治疗': '继续降压治疗',
      };

      samples.forEach((String text, String expected) {
        final Map<String, String> fields = extractor.extract(text);

        expect(fields['advice'], expected, reason: text);
      });
    });

    test('captures hospital and both date label variants', () {
      final Map<String, String> withDate = extractor.extract('''
医院：示例医院
日期：2026-04-07
''');
      final Map<String, String> withTime = extractor.extract('时间：2026-05-01');

      expect(withDate['hospital'], '示例医院');
      expect(withDate['date'], '2026-04-07');
      expect(withTime['date'], '2026-05-01');
    });

    test('captures only to the end of the labeled line and trims spaces', () {
      final Map<String, String> fields = extractor.extract(
        '出院诊断： 2型糖尿病 \n出院医嘱：复诊',
      );

      expect(fields['diagnosis'], '2型糖尿病');
      expect(fields['advice'], '复诊');
    });

    test('returns an empty map when nothing matches', () {
      expect(extractor.extract('既往体健，无过敏史'), isEmpty);
    });

    test('ignores labels without a value after the colon', () {
      expect(extractor.extract('出院诊断：'), isEmpty);
    });
  });

  group('pattern priority (pinned current behavior)', () {
    // 这些用例钉住覆盖式抽取的现有语义：每个模式都对全文做 firstMatch，
    // 后评估的模式会覆盖先评估模式的结果。重构时如改变此语义需有意更新。

    test('generic 建议 overrides 出院医嘱 regardless of text order', () {
      final Map<String, String> adviceLast = extractor.extract('''
出院医嘱：一月后复诊
建议：低糖饮食
''');
      final Map<String, String> adviceFirst = extractor.extract('''
建议：低糖饮食
出院医嘱：一月后复诊
''');

      expect(adviceLast['advice'], '低糖饮食');
      expect(adviceFirst['advice'], '低糖饮食');
    });

    test('诊疗计划 overrides every other advice label', () {
      final Map<String, String> fields = extractor.extract('''
出院医嘱：一月后复诊
建议：低糖饮食
诊疗计划：继续胰岛素治疗
''');

      expect(fields['advice'], '继续胰岛素治疗');
    });

    test('with two diagnosis labels the one earliest in text wins', () {
      // 末位的通用「诊断」模式会重新匹配全文中最早出现的「…诊断：」，
      // 因此最终值取决于文本顺序而不是标签 specificity。
      final Map<String, String> dischargeFirst = extractor.extract('''
出院诊断：2型糖尿病
门诊诊断：高血压
''');
      final Map<String, String> outpatientFirst = extractor.extract('''
门诊诊断：高血压
出院诊断：2型糖尿病
''');

      expect(dischargeFirst['diagnosis'], '2型糖尿病');
      expect(outpatientFirst['diagnosis'], '高血压');
    });
  });
}
