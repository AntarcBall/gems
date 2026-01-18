import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../analysis/analysis_controller.dart';
import '../analysis/analysis_state.dart';
import 'history_provider.dart';
import '../common/answer_markdown_view.dart';
import '../common/streaming_markdown_view.dart';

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
    final analysisState = ref.watch(analysisControllerProvider);
    final historyAsync = ref.watch(historyProvider);
    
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
        // Dialog will be shown by the analysisState watcher below
      }
    });

    // Show streaming dialog
    if (analysisState is AnalysisStreaming) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showStreamingDialog(context, analysisState);
      });
    }

    // Show success dialog when analysis is complete
    if (analysisState is AnalysisSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSuccessDialog(context, analysisState);
      });
    }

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
      // Show loading/streaming overlay
      bottomSheet: (analysisState is AnalysisLoading || analysisState is AnalysisStreaming)
          ? const LinearProgressIndicator()
          : null,
    );
  }

  void _showStreamingDialog(BuildContext context, AnalysisStreaming initialState) {
    if (!context.mounted) return;
    
    // Check if dialog is already showing
    if (Navigator.of(context).canPop()) {
      // Dialog is already showing, don't show another one
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          final state = ref.watch(analysisControllerProvider);
          String markdown = '';
          String title = initialState.source ?? 'Analyzing...';
          
          if (state is AnalysisStreaming) {
            markdown = state.partialText;
          } else if (state is AnalysisSuccess) {
            markdown = state.record.answer;
          } else if (state is AnalysisError) {
            markdown = state.partialText ?? state.message;
          }

          return AlertDialog(
            title: Text(title),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: StreamingMarkdownView(
                  markdown: markdown,
                  isStreaming: state is AnalysisStreaming,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  ref.read(analysisControllerProvider.notifier).cancelStream();
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, AnalysisSuccess state) {
    if (!context.mounted) return;
    
    // Close any existing dialog first
    if (Navigator.of(context).canPop()) {
      Navigator.pop(context);
    }

    // Add a small delay to ensure the dialog closes before showing the new one
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!context.mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(state.record.query),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: AnswerMarkdownView(markdown: state.record.answer),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    });
  }
}
