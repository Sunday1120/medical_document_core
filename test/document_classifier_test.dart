import 'package:medical_document_core/src/document_classifier.dart';
import 'package:medical_document_core/src/document_type.dart';
import 'package:test/test.dart';

void main() {
  final DocumentClassifier classifier = DocumentClassifier();

  test('classifies discharge summary from either keyword', () {
    for (final String text in <String>['出院小结', '出院诊断：2型糖尿病']) {
      final result = classifier.classify(text);

      expect(result.type, DocumentType.dischargeSummary, reason: text);
      expect(result.confidence, 0.92);
    }
  });

  test('classifies outpatient record from either keyword', () {
    for (final String text in <String>['门诊病历', '主诉：头晕两周']) {
      final result = classifier.classify(text);

      expect(result.type, DocumentType.outpatientRecord, reason: text);
      expect(result.confidence, 0.88);
    }
  });

  test('classifies prescription documents', () {
    final result = classifier.classify('处方笺 阿司匹林 100mg');

    expect(result.type, DocumentType.prescription);
    expect(result.confidence, 0.85);
  });

  test('classifies lab reports from either keyword', () {
    for (final String text in <String>['检验报告单', '血常规化验结果']) {
      final result = classifier.classify(text);

      expect(result.type, DocumentType.labReport, reason: text);
      expect(result.confidence, 0.82);
    }
  });

  test('classifies imaging reports from any keyword', () {
    for (final String text in <String>['影像学报告', '胸部CT平扫', '颅脑MRI']) {
      final result = classifier.classify(text);

      expect(result.type, DocumentType.imagingReport, reason: text);
      expect(result.confidence, 0.82);
    }
  });

  test('falls back to other with low confidence for unmatched text', () {
    final result = classifier.classify('体检须知 请空腹前往');

    expect(result.type, DocumentType.other);
    expect(result.confidence, 0.4);
  });

  test('earlier rules win when multiple keywords are present', () {
    // 出院小结里常附带处方、检验内容；分类必须稳定取最高优先级规则。
    final result = classifier.classify('出院小结 出院带药处方 复查血常规化验');

    expect(result.type, DocumentType.dischargeSummary);
  });
}
