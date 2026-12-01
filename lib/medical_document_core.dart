import 'src/document_classifier.dart';
import 'src/document_type.dart';
import 'src/field_extractor.dart';
import 'src/redaction_service.dart';

export 'src/document_type.dart' show DocumentType;

/// 对已经识别的中文病历文本运行本地规则。
class MedicalDocumentAnalyzer {
  const MedicalDocumentAnalyzer();

  /// 先按输入文本分类，再从规则遮盖后的文本中提取字段。
  MedicalDocumentResult analyze(String text) {
    final classification = DocumentClassifier().classify(text);
    final redactedText = RedactionService().redactSegments(text).join('\n');

    return MedicalDocumentResult._(
      type: classification.type,
      fields: Map.unmodifiable(FieldExtractor().extract(redactedText)),
      redactedText: redactedText,
    );
  }
}

/// 分类结果、文书记载的字段与经过规则遮盖的文本。
///
/// 输出仍可能包含个人信息，处理真实资料时应留在受控环境。
class MedicalDocumentResult {
  const MedicalDocumentResult._({
    required this.type,
    required this.fields,
    required this.redactedText,
  });

  final DocumentType type;
  final Map<String, String> fields;
  final String redactedText;

  Map<String, Object?> toJson() => {
    'documentType': type.name,
    'documentTypeLabel': type.label,
    'fields': fields,
    'redactedText': redactedText,
  };
}
