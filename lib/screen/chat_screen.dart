import 'package:chat_app/helper/extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:uuid/uuid.dart';

import '../widgets/chat_bubble.dart';
import '../helper/logger.dart';
import '../model/message.dart';
import '../widgets/reply_preview.dart';

List<Message> _generateDefChats(Uuid uuid) => [
  Message(
    id: uuid.v4(),
    text: 'Halo! Coba swipe kanan untuk reply.',
    isMe: false,
    time: DateTime.now().subtract(const Duration(minutes: 5)),
  ),
  Message(
    id: uuid.v4(),
    text: 'Atau kirim pesanmu dulu.',
    isMe: true,
    time: DateTime.now().subtract(const Duration(minutes: 3)),
  ),
];

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<Message> _messages = [];
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Message? _replyingTo;

  final _uuid = const Uuid();

  final _kReplyPreviewAnimationMs = 220;

  final _itemScrollController = ItemScrollController();
  final _itemPositionsListener = ItemPositionsListener.create();

  final Map<String, bool> _highlighted = {};

  @override
  void initState() {
    super.initState();
    _messages.addAll(_generateDefChats(_uuid));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onReply(Message message) {
    setState(() => _replyingTo = message);

    log("mencoba focus (postFrame -> delay animasi)");
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(
        Duration(milliseconds: _kReplyPreviewAnimationMs + 30),
        () {
          log("requesting focus now");
          if (mounted) context.requestFocus(_focusNode);

          SystemChannels.textInput.invokeMethod('TextInput.show');
          log("focus berhasil");
        },
      );
    });
  }

  void _scrollToMessage(String replyToId) async {
    final idx = _messages.indexWhere((m) => m.id == replyToId);
    if (idx == -1) {
      log('reply target id not found: $replyToId');
      return;
    }

    try {
      await _itemScrollController.scrollTo(
        index: idx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        alignment: 0.12,
      );

      _flashHighlight(replyToId);
    } catch (e) {
      log('scrollTo failed: $e');
    }
  }

  void _flashHighlight(String id) {
    if (!mounted) return;
    setState(() => _highlighted[id] = true);

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() => _highlighted[id] = false);
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final newMsg = Message(
      id: _uuid.v4(),
      text: text,
      isMe: true,
      replyToId: _replyingTo?.id,
      replyToText: _replyingTo?.text,
      time: DateTime.now(),
    );
    setState(() {
      _messages.insert(0, newMsg);
      _controller.clear();
      _replyingTo = null;
    });

    _itemScrollController.scrollTo(
      index: 0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _resetChat() {
    final generatedChats = _generateDefChats(_uuid);
    if (_messages.length == generatedChats.length) return;
    setState(() => _messages = generatedChats);
  }

  @override
  Widget build(BuildContext context) {
    final highlightColor = context.theme.colorScheme.primary.withValues(
      alpha: 0.25,
    );
    const highlightPadding = EdgeInsets.symmetric(horizontal: 8);
    const animationDuration = Duration(milliseconds: 1000);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jokowi'),
        actionsPadding: EdgeInsets.only(right: 12),
        actions: [TextButton(onPressed: _resetChat, child: Text("Reset Chat"))],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.unfocus(),
                child: ScrollablePositionedList.builder(
                  reverse: true,
                  itemCount: _messages.length,
                  itemScrollController: _itemScrollController,
                  itemPositionsListener: _itemPositionsListener,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    final isHighlighted = _highlighted[msg.id] ?? false;
                    return AnimatedContainer(
                      duration: animationDuration,
                      curve: Curves.easeOut,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      padding: highlightPadding,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: isHighlighted
                            ? highlightColor
                            : Colors.transparent,
                      ),
                      child: ChatBubble(
                        key: ValueKey(msg.id),
                        message: msg,
                        onReply: _onReply,
                        onTapReplyPreview: (replyId) {
                          log("replyId = $replyId");
                          _scrollToMessage(replyId);
                        },
                      ),
                    );
                  },
                ),
              ),
            ),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) {
                final offsetAnimation =
                    Tween<Offset>(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(parent: animation, curve: Curves.easeOut),
                    );
                return ClipRect(
                  child: SlideTransition(
                    position: offsetAnimation,
                    child: child,
                  ),
                );
              },
              child: _replyingTo != null
                  ? ReplyPreview(
                      key: ValueKey(_replyingTo!.id),
                      message: _replyingTo!,
                      onCancel: () {
                        setState(() => _replyingTo = null);
                      },
                    )
                  : const SizedBox.shrink(),
            ),

            Container(
              padding: EdgeInsets.fromLTRB(16, 6, 12, 10),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: Material(
                      borderRadius: BorderRadius.circular(100),
                      color: context.theme.colorScheme.primary.withValues(
                        alpha: 0.1,
                      ),
                      child: InkWell(
                        onTap: () {},
                        borderRadius: BorderRadius.circular(100),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            minLines: 1,
                            maxLines: 4,
                            decoration: InputDecoration.collapsed(
                              hintText: 'Ketik pesan...',
                              hintStyle: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
