class ScheduleModel {
  final int? id;
  final String type; // medication | prayer | general
  final String title;
  final String notes;
  final DateTime dateTime;
  final String repeat; // none | daily | weekly
  final bool enabled;

  ScheduleModel({
    this.id,
    required this.type,
    required this.title,
    required this.notes,
    required this.dateTime,
    required this.repeat,
    required this.enabled,
  });

  ScheduleModel copyWith({
    int? id,
    String? type,
    String? title,
    String? notes,
    DateTime? dateTime,
    String? repeat,
    bool? enabled,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dateTime: dateTime ?? this.dateTime,
      repeat: repeat ?? this.repeat,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'notes': notes,
      'date_time': dateTime.toIso8601String(),
      'repeat': repeat,
      'enabled': enabled ? 1 : 0,
    };
  }

  factory ScheduleModel.fromMap(Map<String, dynamic> map) {
    return ScheduleModel(
      id: map['id'] as int?,
      type: map['type'] as String? ?? 'general',
      title: map['title'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      dateTime: DateTime.parse(map['date_time'] as String),
      repeat: map['repeat'] as String? ?? 'none',
      enabled: (map['enabled'] as int? ?? 0) == 1,
    );
  }
}
