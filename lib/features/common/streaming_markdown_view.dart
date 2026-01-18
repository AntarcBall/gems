import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

/// Markdown view with throttled updates to prevent performance issues during streaming
class StreamingMarkdownView extends StatefulWidget {
  final String markdown;
  final bool isStreaming;
  final EdgeInsets? padding;

  const StreamingMarkdownView({
    super.key,
    required this.markdown,
    this.isStreaming = false,
    this.padding,
  });

  @override
  State<StreamingMarkdownView> createState() => _StreamingMarkdownViewState();
}

class _StreamingMarkdownViewState extends State<StreamingMarkdownView> {
  String _displayedMarkdown = '';
  Timer? _updateTimer;
  
  @override
  void initState() {
    super.initState();
    _displayedMarkdown = widget.markdown;
  }

  @override
  void didUpdateWidget(StreamingMarkdownView oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isStreaming) {
      if (widget.markdown != oldWidget.markdown) {
        // If no timer is active, schedule an update.
        // We don't cancel the existing timer because we want it to eventually fire
        // with the latest content. Resetting it on every call (debounce)
        // was causing it to skip all intermediate steps if chunks came fast.
        if (_updateTimer == null || !_updateTimer!.isActive) {
          _updateTimer = Timer(const Duration(milliseconds: 30), () {
            if (mounted) {
              setState(() {
                _displayedMarkdown = widget.markdown;
              });
            }
          });
        }
      }
    } else if (widget.markdown != _displayedMarkdown) {
      // Immediate update when streaming finishes
      _updateTimer?.cancel();
      setState(() {
        _displayedMarkdown = widget.markdown;
      });
    }
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MarkdownBody(
      data: _displayedMarkdown,
      selectable: true,
      onTapLink: (text, href, title) async {
        if (href == null) return;
        final uri = Uri.parse(href);
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      },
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
