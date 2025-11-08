class Message {
  final String id;
  final String text;
  final bool isMe;
  final String? replyToId;
  final String? replyToText;
  final DateTime time;

  Message({
    required this.id,
    required this.text,
    required this.isMe,
    this.replyToId,
    this.replyToText,
    DateTime? time,
  }) : time = time ?? DateTime.now();
}
