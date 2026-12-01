enum DocumentType {
  outpatientRecord('门诊病历'),
  dischargeSummary('出院小结'),
  prescription('处方'),
  labReport('检验报告'),
  imagingReport('影像报告'),
  other('其他文书');

  const DocumentType(this.label);

  final String label;
}
