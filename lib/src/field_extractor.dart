class FieldExtractor {
  Map<String, String> extract(String text) {
    final Map<String, String> fields = <String, String>{};

    _capture(
      text,
      RegExp(r'出院诊断[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'diagnosis',
      fields,
    );
    _capture(
      text,
      RegExp(r'门诊诊断[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'diagnosis',
      fields,
    );
    _capture(
      text,
      RegExp(r'急诊诊断[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'diagnosis',
      fields,
    );
    _capture(
      text,
      RegExp(r'初步诊断[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'diagnosis',
      fields,
    );
    _capture(
      text,
      RegExp(r'主要诊断[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'diagnosis',
      fields,
    );
    _capture(
      text,
      RegExp(r'诊断[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'diagnosis',
      fields,
    );
    _capture(
      text,
      RegExp(r'出院医嘱[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'advice',
      fields,
    );
    _capture(
      text,
      RegExp(r'医嘱[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'advice',
      fields,
    );
    _capture(
      text,
      RegExp(r'复诊建议[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'advice',
      fields,
    );
    _capture(
      text,
      RegExp(r'建议[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'advice',
      fields,
    );
    _capture(
      text,
      RegExp(r'处理[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'advice',
      fields,
    );
    _capture(
      text,
      RegExp(r'诊疗计划[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'advice',
      fields,
    );
    _capture(
      text,
      RegExp(r'医院[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'hospital',
      fields,
    );
    _capture(
      text,
      RegExp(r'(日期|时间)[:：][ \t]*([^ \t\r\n][^\r\n]*)'),
      'date',
      fields,
      group: 2,
    );

    return fields;
  }

  void _capture(
    String text,
    RegExp pattern,
    String key,
    Map<String, String> fields, {
    int group = 1,
  }) {
    final RegExpMatch? match = pattern.firstMatch(text);
    final String? value = match?.group(group)?.trim();
    if (value != null && value.isNotEmpty) {
      fields[key] = value;
    }
  }
}
