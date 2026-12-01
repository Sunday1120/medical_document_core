import 'package:medical_document_core/medical_document_core.dart';
import 'package:test/test.dart';

void main() {
  const analyzer = MedicalDocumentAnalyzer();

  test('返回文书类型、原文字段和经过规则处理的文本', () {
    final result = analyzer.analyze(
      '门诊病历\n'
      '姓名：示例甲\n'
      '医院：示例医院\n'
      '日期：2026-01-12\n'
      '门诊诊断：示例诊断记录\n'
      '联系电话：10000000000\n',
    );

    expect(result.type, DocumentType.outpatientRecord);
    expect(result.fields, {
      'hospital': '示例医院',
      'date': '2026-01-12',
      'diagnosis': '示例诊断记录',
    });
    expect(result.redactedText, contains('姓名：[PATIENT]'));
    expect(result.redactedText, contains('联系电话：[PHONE]'));
    expect(result.toJson().toString(), isNot(contains('示例甲')));
    expect(result.toJson().toString(), isNot(contains('10000000000')));
  });

  test('遮盖也应用于抽取的字段', () {
    final result = analyzer.analyze('门诊病历\n医嘱：联系 10000000000');
    expect(result.fields['advice'], '联系 [PHONE]');
  });

  test('空字段与空姓名标签不会吞掉下一行', () {
    final result = analyzer.analyze(
      '姓名：\r\n'
      '门诊病历\r\n'
      '诊断： \r\n'
      '医院：示例医院',
    );
    expect(result.type, DocumentType.outpatientRecord);
    expect(result.fields, {'hospital': '示例医院'});
    expect(result.redactedText, '姓名：\n门诊病历\n诊断：\n医院：示例医院');
  });

  test('空文本返回可序列化的空结果', () {
    expect(analyzer.analyze(' \n ').toJson(), {
      'documentType': 'other',
      'documentTypeLabel': '其他文书',
      'fields': <String, String>{},
      'redactedText': '',
    });
  });
}
