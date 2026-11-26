class MessageModel {
  final int? id;
  final String chatRoomId;
  final String senderId;
  final String recipientId;
  final String content;
  final DateTime timestamp;
  final String status;

  MessageModel({
    this.id,
    required this.chatRoomId,
    required this.senderId,
    required this.recipientId,
    required this.content,
    required this.timestamp,
    required this.status,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      chatRoomId: json['chatRoomId'] ?? '',
      senderId: json['senderId'] ?? '',
      recipientId: json['recipientId'] ?? '',
      content: json['content'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      status: json['status'] ?? 'SENT',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chatRoomId': chatRoomId,
      'senderId': senderId,
      'recipientId': recipientId,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'status': status,
    };
  }
}
