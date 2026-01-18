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
    
    if (widget.isStreaming && widget.markdown != oldWidget.markdown) {
      // Throttle updates to 50ms intervals during streaming
      _updateTimer?.cancel();
      _updateTimer = Timer(const Duration(milliseconds: 50), () {
        if (mounted) {
          setState(() {
            _displayedMarkdown = widget.markdown;
          });
        }
      });
    } else if (!widget.isStreaming && widget.markdown != _displayedMarkdown) {
      // Immediate update when not streaming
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
