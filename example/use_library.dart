import 'dart:convert';

import 'package:medical_document_core/medical_document_core.dart';

void main() {
  const analyzer = MedicalDocumentAnalyzer();
  final result = analyzer.analyze('门诊病历\n姓名：示例甲\n医院：示例医院');
  print(const JsonEncoder.withIndent('  ').convert(result.toJson()));
}
