class RedactionService {
  // 顺序敏感：先长证件号（18 位、15 位），再手机号，避免证件号被
  // 手机号规则截断成明文残段。误伤方向统一偏保守（多脱敏）。
  static final RegExp _nameLabel = RegExp(r'(姓名|患者)[:：][ \t]*[^ \t\r\n]+');
  static final RegExp _id18 = RegExp(r'\b\d{17}[\dXx]\b');
  static final RegExp _id15 = RegExp(r'\b\d{15}\b');
  static final RegExp _phone = RegExp(r'1\d{2}[ -]?\d{4}[ -]?\d{4}');

  List<String> redactSegments(String rawText) {
    final String redacted = rawText
        .replaceAllMapped(_nameLabel, (Match m) => '${m[1]}：[PATIENT]')
        .replaceAllMapped(_id18, (_) => '[ID]')
        .replaceAllMapped(_id15, (_) => '[ID]')
        .replaceAllMapped(_phone, (_) => '[PHONE]');

    return redacted
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList(growable: false);
  }
}
