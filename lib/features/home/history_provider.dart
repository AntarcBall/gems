import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../models/analysis_record.dart';

final historyProvider = FutureProvider<List<AnalysisRecord>>((ref) async {
  final db = ref.watch(databaseHelperProvider);
  return db.readAllRecords();
});
