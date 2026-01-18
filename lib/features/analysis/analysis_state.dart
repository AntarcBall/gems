import '../../models/analysis_record.dart';

abstract class AnalysisState {}

class AnalysisInitial extends AnalysisState {}
class AnalysisLoading extends AnalysisState {}
class AnalysisSuccess extends AnalysisState {
  final AnalysisRecord record;
  AnalysisSuccess(this.record);
}
class AnalysisError extends AnalysisState {
  final String message;
  final bool needsApiKey;
  AnalysisError(this.message, {this.needsApiKey = false});
}
