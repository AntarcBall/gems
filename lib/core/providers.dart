import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database/db_helper.dart';
import 'storage/storage_service.dart';
import 'api/llm_client.dart';

final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

final databaseHelperProvider = Provider<DatabaseHelper>((ref) => DatabaseHelper.instance);

final llmClientProvider = Provider<LlmClient>((ref) => OpenAiLlmClient());
