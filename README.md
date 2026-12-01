# 医序 · 中文病历文本处理工具包

医序的纯 Dart 文本处理库接收 UTF-8 病历文本，例如设备本地 OCR 的结果。它用关键词判断文书类型，用规则提取文书中已有的字段，并遮盖部分常见个人标识。核心库和命令行在本地执行，运行时仅使用 Dart 标准库。

## 运行合成样例

在仓库根目录使用 Dart 3.10 或更新的 3.x 版本。

```sh
dart pub get
dart run medical_document_core example/data/outpatient.txt
dart run medical_document_core example/data/discharge.txt
```

首次 `dart pub get` 会解析并下载开发依赖。依赖准备好后，示例和工具无需模型账号、API Key 或网络访问。命令行把 UTF-8 JSON 写到标准输出。缺少参数、文件读取失败或编码无效会返回非零退出码。

## 在 Dart 中调用

```dart
import 'package:medical_document_core/medical_document_core.dart';

void main() {
  const analyzer = MedicalDocumentAnalyzer();
  final result = analyzer.analyze('门诊病历\n姓名：示例甲\n医院：示例医院');
  print(result.toJson());
}
```

运行完整示例可以使用 `dart run example/use_library.dart`。

| 输出 | 含义 |
| --- | --- |
| `documentType` | `outpatientRecord`、`dischargeSummary`、`prescription`、`labReport`、`imagingReport` 或 `other`。 |
| `documentTypeLabel` | 文书类型的中文名称。 |
| `fields` | 识别到的 `diagnosis`、`advice`、`hospital`、`date` 字段。缺失字段省略，日期保留原文形式。 |
| `redactedText` | 按规则遮盖后、去掉空行的文本。 |

## 输入和数据边界

输入应当是已经从图片或文件抽出的文本。图片识别、PDF 转文本、应用存储和界面由调用方负责。诊断与建议字段只摘取文书已有文字，用于整理和检索。

姓名规则处理带冒号且能按空白分隔的姓名字段，数字规则匹配常见中国大陆手机号格式和身份证号形态。OCR 错字、无标签姓名、地址、病案号和自由文本均可能残留个人信息。规则也可能把形状相似的检验单号遮盖。输出应按敏感数据处理，公开示例、CI 输出和问题报告请使用合成文本。

`example/data` 的文书由人工合成，供验证固定规则和输出格式使用。测试结果反映样例和边界行为。

## 本地验证

```sh
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```

Windows 和 Linux 的 GitHub Actions 配置见 `.github/workflows/ci.yml`。提交问题时请附 Dart 版本、运行命令、可复现的合成输入和期望输出。

## 许可证

源码采用 MIT 许可证。[许可证文本](LICENSE)
