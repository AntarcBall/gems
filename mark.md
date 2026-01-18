API 응답이 마크다운이면 Flutter에서 `flutter_markdown` 패키지로 바로 렌더링하는 게 가장 보편적입니다. [pub](https://pub.dev/documentation/flutter_markdown/latest/)

## 가장 간단한 적용(flutter_markdown)
1) `pubspec.yaml`에 추가: [pub](https://pub.dev/documentation/flutter_markdown/latest/)
```yaml
dependencies:
  flutter_markdown: ^0.7.0
  url_launcher: ^6.3.0
```

2) 출력 위젯(스크롤 + 선택 가능 + 패딩): `Markdown`은 자체 스크롤 컨테이너, `MarkdownBody`는 비스크롤입니다. [github](https://github.com/DavBfr/flutter_markdown)
```dart
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

class AnswerMarkdownView extends StatelessWidget {
  final String markdown;
  const AnswerMarkdownView({super.key, required this.markdown});

  @override
  Widget build(BuildContext context) {
    return Markdown(
      data: markdown,
      selectable: true, // 사용자가 복사/선택 가능 [web:115]
      padding: const EdgeInsets.all(12),
      onTapLink: (text, href, title) async {
        if (href == null) return;
        final uri = Uri.parse(href);
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      },
      // 필요하면 스타일 커스터마이즈
      styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
        blockquoteDecoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        codeblockPadding: const EdgeInsets.all(12),
        codeblockDecoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
```
- `selectable: true`로 마크다운 텍스트 선택/복사가 가능해집니다. [pub](https://pub.dev/documentation/flutter_markdown/latest/)
- 링크 클릭 처리는 `onTapLink`로 걸 수 있습니다. [github](https://github.com/DavBfr/flutter_markdown)

## 채팅 UI에 넣을 때(부모가 스크롤이면 MarkdownBody)
리스트(채팅 버블) 안에 넣을 땐 부모(ListView)가 스크롤을 담당하므로 `MarkdownBody`를 쓰는 게 안전합니다. [pub](https://pub.dev/documentation/flutter_markdown/latest/flutter_markdown/MarkdownBody-class.html)
```dart
MarkdownBody(
  data: markdown,
  selectable: true,
  styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)),
)
```

