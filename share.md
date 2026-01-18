아래는 `ACTION_PROCESS_TEXT`가 안 뜨는 앱을 위해, 같은 “분석” 기능을 **공유(Share / ACTION_SEND)** 경로로도 받도록 추가하는 핵심 솔루션입니다. (결론: Manifest에 `ACTION_SEND` 필터 추가 + MainActivity에서 `ACTION_SEND`/`ACTION_PROCESS_TEXT` 둘 다 파싱 + Flutter는 동일 채널로 텍스트를 받으면 됨) [developer.android](https://developer.android.com/training/sharing/send)

## 핵심 아이디어
- 전역 선택 메뉴에서 “분석”이 안 보이는 앱에서도, 대부분 “공유”는 있습니다. [developer.android](https://developer.android.com/training/sharing/send)
- 따라서 사용자는 `텍스트 선택 → 공유 → 내 앱(분석)`으로 들어오고, 앱은 **PROCESS_TEXT와 동일한 분석 플로우**를 실행합니다. [docs.flutter](https://docs.flutter.dev/flutter-for/android-devs)

## 1) AndroidManifest.xml: PROCESS_TEXT + SEND 둘 다 등록
`android/app/src/main/AndroidManifest.xml`의 MainActivity에 아래를 추가하세요. [docs.flutter](https://docs.flutter.dev/flutter-for/android-devs)

```xml
<activity
    android:name=".MainActivity"
    android:exported="true"
    android:launchMode="singleTop"
    android:theme="@style/LaunchTheme"
    android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
    android:hardwareAccelerated="true"
    android:windowSoftInputMode="adjustResize">

    <!-- (A) 텍스트 선택 메뉴용: "분석" -->
    <intent-filter android:label="분석">
        <action android:name="android.intent.action.PROCESS_TEXT" />
        <category android:name="android.intent.category.DEFAULT" />
        <data android:mimeType="text/plain" />
    </intent-filter>

    <!-- (B) 공유 시트(Share)로 들어오는 텍스트 수신 -->
    <intent-filter android:label="분석">
        <action android:name="android.intent.action.SEND" />
        <category android:name="android.intent.category.DEFAULT" />
        <data android:mimeType="text/plain" />
    </intent-filter>
</activity>
```

> 참고: Android에서 텍스트 공유는 보통 `ACTION_SEND` + `EXTRA_TEXT` + `text/plain`으로 전달합니다. [developer.android](https://developer.android.com/training/sharing/send)

## 2) MainActivity.kt: 두 인텐트를 모두 같은 변수로 수집
`ACTION_PROCESS_TEXT`는 `Intent.EXTRA_PROCESS_TEXT`, `ACTION_SEND`는 `Intent.EXTRA_TEXT`에서 꺼냅니다. [docs.flutter](https://docs.flutter.dev/flutter-for/android-devs)

```kotlin
package your.package.name

import android.content.Intent
import android.os.Bundle
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var sharedText: String? = null
    private var sharedSource: String? = null // "process_text" | "share"
    private val CHANNEL = "app.channel.analyze"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIncomingIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIncomingIntent(intent)
    }

    private fun handleIncomingIntent(intent: Intent) {
        val action = intent.action
        val type = intent.type

        if (type == "text/plain") {
            when (action) {
                Intent.ACTION_PROCESS_TEXT -> {
                    sharedText = intent.getStringExtra(Intent.EXTRA_PROCESS_TEXT)
                    sharedSource = "process_text"
                }
                Intent.ACTION_SEND -> {
                    sharedText = intent.getStringExtra(Intent.EXTRA_TEXT)
                    sharedSource = "share"
                }
            }
        }
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getSharedText" -> {
                        result.success(sharedText)
                        sharedText = null
                    }
                    "getSharedSource" -> {
                        result.success(sharedSource)
                        sharedSource = null
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
```

이 구조는 Flutter 공식 문서가 설명하는 “네이티브에서 인텐트 처리 → Flutter가 채널로 가져감” 패턴과 동일합니다. [docs.flutter](https://docs.flutter.dev/flutter-for/android-devs)

## 3) Flutter(Dart): 동일 함수로 처리(공유/분석 공통)
Flutter는 이제 “어떤 경로로 들어왔든 텍스트만 있으면” 같은 분석 파이프라인을 실행하면 됩니다. [docs.flutter](https://docs.flutter.dev/flutter-for/android-devs)

```dart
import 'package:flutter/services.dart';

const _ch = MethodChannel('app.channel.analyze');

Future<void> tryHandleIncomingText() async {
  final text = await _ch.invokeMethod<String>('getSharedText');
  if (text == null || text.trim().isEmpty) return;

  final source = await _ch.invokeMethod<String>('getSharedSource'); // optional

  // 공통 분석 파이프라인
  // - API Key 로드
  // - 프롬프트 로드
  // - API 호출
  // - 히스토리 저장
  await runAnalyzeFlow(text.trim(), source: source ?? 'unknown');
}
