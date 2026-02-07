class JournalModel {
  final int? id;
  final String content;
  final String mood; // happy | neutral | sad
  final String sentiment; // positive | neutral | negative
  final DateTime createdAt;

  // ✅ جديد: نتيجة تحليل الوجه
  final String? faceEmotion; // e.g. happy / sad ...
  final double? faceConfidence; // 0..1

  JournalModel({
    this.id,
    required this.content,
    required this.mood,
    required this.sentiment,
    required this.createdAt,
    this.faceEmotion,
    this.faceConfidence,
  });

  JournalModel copyWith({
    int? id,
    String? content,
    String? mood,
    String? sentiment,
    DateTime? createdAt,
    String? faceEmotion,
    double? faceConfidence,
  }) {
    return JournalModel(
      id: id ?? this.id,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      sentiment: sentiment ?? this.sentiment,
      createdAt: createdAt ?? this.createdAt,
      faceEmotion: faceEmotion ?? this.faceEmotion,
      faceConfidence: faceConfidence ?? this.faceConfidence,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'mood': mood,
      'sentiment': sentiment,
      'created_at': createdAt.toIso8601String(),

      // ✅ جديد
      'face_emotion': faceEmotion,
      'face_confidence': faceConfidence,
    };
  }

  factory JournalModel.fromMap(Map<String, dynamic> map) {
    // ✅ face_confidence قد تجي int أو double أو String حسب التخزين
    double? conf;
    final raw = map['face_confidence'];
    if (raw is num) conf = raw.toDouble();
    if (raw is String) conf = double.tryParse(raw);

    return JournalModel(
      id: map['id'] as int?,
      content: map['content'] as String? ?? '',
      mood: map['mood'] as String? ?? 'neutral',
      sentiment: map['sentiment'] as String? ?? 'neutral',
      createdAt: DateTime.parse(map['created_at'] as String),

      // ✅ جديد مع fallback آمن
      faceEmotion: map['face_emotion'] as String?,
      faceConfidence: conf,
    );
  }
}
