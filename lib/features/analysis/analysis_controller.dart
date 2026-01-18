import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/native/native_bridge.dart';
import '../../core/providers.dart';
import '../../models/analysis_record.dart';
import 'analysis_state.dart';

final analysisControllerProvider = NotifierProvider<AnalysisController, AnalysisState>(AnalysisController.new);

class AnalysisController extends Notifier<AnalysisState> {
  final NativeBridge _native = NativeBridge();

  @override
  AnalysisState build() {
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
      
      final answer = await api.analyze(text, prompt, apiKey);
      
      final record = AnalysisRecord(
        query: text,
        answer: answer,
        createdAt: DateTime.now(),
        source: source ?? 'Android Selection',
      );

      final savedRecord = await db.create(record);
      state = AnalysisSuccess(savedRecord);
    } catch (e) {
      state = AnalysisError(e.toString());
    }
  }
}
