import 'package:bounce/bounce.dart';
import 'package:chat_app/helper/extensions.dart';
import 'package:chat_app/model/message.dart';
import 'package:chat_app/helper/vibration_manager.dart';
import 'package:flutter/material.dart';

typedef OnReplyCallback = void Function(Message message);
typedef OnTapReplyPreview = void Function(String replyToId);

class ChatBubble extends StatefulWidget {
  final Message message;
  final OnReplyCallback onReply;
  final OnTapReplyPreview? onTapReplyPreview;
  final double replyThreshold; // px

  const ChatBubble({
    super.key,
    required this.message,
    required this.onReply,
    this.onTapReplyPreview,
    this.replyThreshold = 40,
  });

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble>
    with SingleTickerProviderStateMixin {
  double _dx = 0.0;
  late AnimationController _animController;
  late Animation<double> _anim;

  bool _isExpanded = false;
  static const int _expandLineThreshold = 15;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _anim = Tween<double>(
      begin: 0,
      end: 0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _animateBack() {
    _anim =
        Tween<double>(begin: _dx, end: 0).animate(
          CurvedAnimation(parent: _animController, curve: Curves.easeOut),
        )..addListener(() {
          setState(() => _dx = _anim.value);
        });
    _animController.reset();
    _animController.forward();
  }

  String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _allowBreakLongWords(String text, {int chunkSize = 20}) {
    final parts = text.splitMapJoin(
      RegExp(r'\s+'),
      onMatch: (m) => m[0]!,
      onNonMatch: (token) {
        if (token.length <= chunkSize) return token;
        final buffer = StringBuffer();
        for (var i = 0; i < token.length; i += chunkSize) {
          final end = (i + chunkSize < token.length)
              ? i + chunkSize
              : token.length;
          buffer.write(token.substring(i, end));
          if (end < token.length) buffer.write('\u200B');
        }
        return buffer.toString();
      },
    );
    return parts;
  }

  int _calculateLineCount(String text, TextStyle style, double maxWidth) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: null,
    );
    tp.layout(maxWidth: maxWidth);
    return tp.computeLineMetrics().length;
  }

  @override
  Widget build(BuildContext context) {
    final isMe = widget.message.isMe;
    final maxBubbleWidth = context.media.size.width * 0.7;

    final processedText = _allowBreakLongWords(widget.message.text);
    final textStyle = TextStyle(color: isMe ? Colors.white : Colors.black87);

    final lineCount = _calculateLineCount(
      processedText,
      textStyle,
      maxBubbleWidth - 24,
    );
    final shouldShowExpand = lineCount >= _expandLineThreshold;

    final bubble = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxBubbleWidth),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Bounce(
          tilt: false,
          scaleFactor: 0.96,
          child: Material(
            color: isMe
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade200,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMe ? 16 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 16),
            ),
            child: InkWell(
              onLongPress: () {
                VibrationManager.instance.vibrate(durationInMs: 45);
              },
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMe ? 16 : 4),
                bottomRight: Radius.circular(isMe ? 4 : 16),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.message.replyToText != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Material(
                          color: isMe
                              ? Colors.white.withValues(alpha: 0.15)
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            onTap: () {
                              if (widget.message.replyToId != null &&
                                  widget.onTapReplyPreview != null) {
                                widget.onTapReplyPreview!(
                                  widget.message.replyToId!,
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                _allowBreakLongWords(
                                  widget.message.replyToText!,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isMe ? Colors.white70 : Colors.black87,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],

                    Builder(
                      builder: (context) {
                        if (shouldShowExpand && !_isExpanded) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                processedText,
                                style: textStyle,
                                maxLines: _expandLineThreshold,
                                overflow: TextOverflow.ellipsis,
                                softWrap: true,
                              ),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _isExpanded = true;
                                  });
                                },
                                child: Text(
                                  'Baca selengkapnya',
                                  style: TextStyle(
                                    color: isMe ? Colors.white : Colors.blue,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                    decorationColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                processedText,
                                style: textStyle,
                                softWrap: true,
                              ),
                              if (shouldShowExpand && _isExpanded) ...[
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: () {
                                    setState(() => _isExpanded = false);
                                  },
                                  child: Text(
                                    'Sembunyikan',
                                    style: TextStyle(
                                      color: isMe ? Colors.white : Colors.blue,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isMe)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              _formatTime(widget.message.time),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white70,
                              ),
                            ),
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(
                              _formatTime(widget.message.time),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) {
          // if (isMe) {
          //   if (details.delta.dx < 0 || _dx < 0) {
          //     setState(() {
          //       _dx += details.delta.dx;
          //       if (_dx < -200) _dx = -200;
          //       if (_dx > 0) _dx = 0;
          //     });
          //   }
          // } else {
          //   if (details.delta.dx > 0 || _dx > 0) {
          //     setState(() {
          //       _dx += details.delta.dx;
          //       if (_dx > 200) _dx = 200;
          //       if (_dx < 0) _dx = 0;
          //     });
          //   }
          // }
          if (details.delta.dx > 0 || _dx > 0) {
            setState(() {
              _dx += details.delta.dx;
              if (_dx > 150) _dx = 150;
              if (_dx < 0) _dx = 0;
            });
          }
        },
        onHorizontalDragEnd: (details) async {
          // final triggered =
          //     (isMe && _dx <= -widget.replyThreshold) ||
          //     (!isMe && _dx >= widget.replyThreshold);
          final triggered = _dx >= widget.replyThreshold;
          if (triggered) {
            try {
              await VibrationManager.instance.vibrate(durationInMs: 50);
            } catch (_) {}
            widget.onReply(widget.message);
          }
          _animateBack();
        },
        child: Transform.translate(
          offset: Offset(_dx, 0),
          child: Row(
            mainAxisAlignment: isMe
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [bubble],
          ),
        ),
      ),
    );
  }
}
