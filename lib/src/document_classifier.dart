import 'document_type.dart';

class DocumentClassifier {
  ({DocumentType type, double confidence}) classify(String text) {
    if (text.contains('出院小结') || text.contains('出院诊断')) {
      return (type: DocumentType.dischargeSummary, confidence: 0.92);
    }
    if (text.contains('门诊病历') || text.contains('主诉')) {
      return (type: DocumentType.outpatientRecord, confidence: 0.88);
    }
    if (text.contains('处方')) {
      return (type: DocumentType.prescription, confidence: 0.85);
    }
    if (text.contains('检验') || text.contains('化验')) {
      return (type: DocumentType.labReport, confidence: 0.82);
    }
    if (text.contains('影像') || text.contains('CT') || text.contains('MRI')) {
      return (type: DocumentType.imagingReport, confidence: 0.82);
    }
    return (type: DocumentType.other, confidence: 0.4);
  }
}
