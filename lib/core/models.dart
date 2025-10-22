class Message {
  final String role; // 'user' o 'assistant'
  final String content;
  final DateTime timestamp;

  Message({required this.role, required this.content, DateTime? timestamp})
    : timestamp = timestamp ?? DateTime.now();

  // Convertir a formato para la API
  Map<String, String> toJson() {
    return {'role': role, 'content': content};
  }

  // Crear desde respuesta de la API
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      role: json['role'] as String,
      content: json['content'] as String,
    );
  }

  // Métodos de utilidad
  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
}

class ChatResponse {
  final String answer;
  final List<Message>? history;

  ChatResponse({required this.answer, this.history});

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      answer: json['answer'] as String,
      history: json['history'] != null
          ? (json['history'] as List)
                .map((m) => Message.fromJson(m as Map<String, dynamic>))
                .toList()
          : null,
    );
  }
}
