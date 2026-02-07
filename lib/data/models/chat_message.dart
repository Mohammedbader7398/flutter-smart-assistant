enum MessageSender { user, ai }

class ChatMessage {
  final String text;
  final MessageSender sender;
  final DateTime time;

  ChatMessage({
    required this.text,
    required this.sender,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
        'text': text,
        'sender': sender == MessageSender.user ? 'user' : 'ai',
        'time': time.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final senderStr = (json['sender'] ?? 'ai') as String;
    return ChatMessage(
      text: (json['text'] ?? '') as String,
      sender: senderStr == 'user' ? MessageSender.user : MessageSender.ai,
      time: DateTime.parse((json['time'] ?? DateTime.now().toIso8601String()) as String),
    );
  }
}
