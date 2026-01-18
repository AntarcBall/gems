import '../../models/analysis_record.dart';

sealed class AnalysisState {}

final class AnalysisInitial extends AnalysisState {}
final class AnalysisLoading extends AnalysisState {}
final class AnalysisStreaming extends AnalysisState {
  final String partialText;
  final String? source;
  AnalysisStreaming(this.partialText, {this.source});
}
final class AnalysisSuccess extends AnalysisState {
  final AnalysisRecord record;
  AnalysisSuccess(this.record);
}
final class AnalysisError extends AnalysisState {
  final String message;
  final bool needsApiKey;
  final String? partialText;
  AnalysisError(this.message, {this.needsApiKey = false, this.partialText});
}
