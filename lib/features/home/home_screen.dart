import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../analysis/analysis_controller.dart';
import '../analysis/analysis_state.dart';
import 'history_provider.dart';
import '../common/answer_markdown_view.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Check on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(analysisControllerProvider.notifier).checkSharedText();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(analysisControllerProvider.notifier).checkSharedText();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(analysisControllerProvider, (previous, next) {
      if (next is AnalysisError) {
        if (next.needsApiKey) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('API Key required. Please set it in Settings.')),
          );
          context.push('/settings');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${next.message}')),
          );
        }
      } else if (next is AnalysisSuccess) {
        // Refresh history
        ref.invalidate(historyProvider);
        // Show detail dialog
        showDialog(context: context, builder: (_) => AlertDialog(
          title: Text(next.record.query),
          content: SingleChildScrollView(child: AnswerMarkdownView(markdown: next.record.answer)),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
        ));
      }
    });

    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gems Analysis'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: historyAsync.when(
        data: (records) {
            if (records.isEmpty) {
                return const Center(child: Text("No history yet. Select text in any app -> Analyze"));
            }
            return ListView.builder(
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
                return ListTile(
                  title: Text(record.query, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                      DateFormat.yMMMd().add_jm().format(record.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                  ),
                  onTap: () {
                     showDialog(context: context, builder: (_) => AlertDialog(
                        title: Text(record.query),
                        content: SingleChildScrollView(child: AnswerMarkdownView(markdown: record.answer)),
                        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
                      ));
                  },
                );
              },
            );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      // Show loading overlay
      bottomSheet: ref.watch(analysisControllerProvider) is AnalysisLoading 
          ? const LinearProgressIndicator() 
          : null,
    );
  }
}
