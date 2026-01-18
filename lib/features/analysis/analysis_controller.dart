import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/native/native_bridge.dart';
import '../../core/providers.dart';
import '../../models/analysis_record.dart';
import 'analysis_state.dart';
import '../settings/settings_provider.dart';

final analysisControllerProvider = StreamNotifierProvider<AnalysisController, AnalysisState>(AnalysisController.new);

class AnalysisController extends StreamNotifier<AnalysisState> {
  final NativeBridge _native = NativeBridge();
  StreamSubscription<String>? _streamSubscription;

  @override
  AnalysisState build() {
    ref.onDispose(() {
      _streamSubscription?.cancel();
    });
    return AnalysisInitial();
  }

  Future<void> checkSharedText() async {
    final text = await _native.getSharedText();
    if (text != null && text.isNotEmpty) {
      final source = await _native.getSharedSource();
      analyzeText(text, source: source);
    }
  }

  Future<void> analyzeText(String text, {String? source}) async {
    // Cancel any ongoing stream
    await _streamSubscription?.cancel();
    
    state = AnalysisLoading();

    try {
      final storage = ref.read(storageServiceProvider);
      final db = ref.read(databaseHelperProvider);
      final api = ref.read(llmClientProvider);
      
      final apiKey = await storage.getApiKey();
      if (apiKey == null || apiKey.isEmpty) {
        state = AnalysisError("API Key is missing", needsApiKey: true);
        return;
      }

      final prompt = await storage.getSystemPrompt();
      final settings = ref.read(appSettingsProvider);
      
      final buffer = StringBuffer();
      
      _streamSubscription = api.analyzeStream(text, prompt, apiKey, settings.selectedModel).listen(
        (chunk) {
          buffer.write(chunk);
          final processedText = _processApiResponse(buffer.toString());
          state = AnalysisStreaming(processedText, source: source);
        },
        onError: (error) {
          state = AnalysisError(error.toString(), partialText: _processApiResponse(buffer.toString()));
        },
        onDone: () async {
          final fullText = buffer.toString();
          final processedAnswer = _processApiResponse(fullText);
          
          final record = AnalysisRecord(
            query: text,
            answer: processedAnswer,
            createdAt: DateTime.now(),
            source: source ?? 'Android Selection',
          );

          final savedRecord = await db.create(record);
          state = AnalysisSuccess(savedRecord);
        },
      );
    } catch (e) {
      state = AnalysisError(e.toString());
    }
  }

  void cancelStream() {
    _streamSubscription?.cancel();
    _streamSubscription = null;
  }

  String _processApiResponse(String text) {
    StringBuffer buffer = StringBuffer();
    int asteriskCount = 0;
    
    for (int i = 0; i < text.length; i++) {
        if (i < text.length - 1 && text[i] == '*' && text[i+1] == '*') {
            asteriskCount++;
            buffer.write('**');
            
            // 짝수 번째 ** (닫는 태그)인 경우
            if (asteriskCount % 2 == 0) {
                // 앞에 특수문자, 뒤에 한글 문자가 있는지 확인
                if (i > 0 && i + 2 < text.length) {
                    String charBefore = text[i - 1];
                    String charAfter = text[i + 2];
                    
                    if (_isSpecial(charBefore) && _isKorean(charAfter)) {
                        buffer.write(' ');
                    }
                }
            }
            i++; // 다음 '*' 건너뜀
        } else {
            buffer.write(text[i]);
        }
    }
    return buffer.toString();
  }

  bool _isSpecial(String char) {
    // 알파벳, 숫자, 한글, 공백이 아닌 경우 특수문자로 간주
    return RegExp(r'[^a-zA-Z0-9\s가-힣]').hasMatch(char);
  }

  bool _isKorean(String char) {
    // 한글 음절 범위 확인
    return RegExp(r'[가-힣]').hasMatch(char);
  }
}
