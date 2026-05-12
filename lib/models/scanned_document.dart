class ScannedDocument {
  final String id;
  final String title;
  final List<String> tags;
  final String? imagePath;
  final String ocrText;
  final DateTime? reminderDate;
  final String reminderType;
  final DateTime createdAt;
  final DateTime updatedAt;

  ScannedDocument({
    required this.id,
    required this.title,
    this.tags = const [],
    this.imagePath,
    required this.ocrText,
    this.reminderDate,
    required this.reminderType,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ScannedDocument.fromJson(Map<String, dynamic> json) => ScannedDocument(
    id: json['id'] as String,
    title: json['title'] as String,
    tags: json['tags'] != null ? List<String>.from(json['tags'] as List) : const [],
    imagePath: json['image_path'] as String?,
    ocrText: json['ocr_text'] as String? ?? '',
    reminderDate: json['reminder_date'] != null ? DateTime.tryParse(json['reminder_date'] as String) : null,
    reminderType: json['reminder_type'] as String? ?? 'Overig',
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'tags': tags,
    'image_path': imagePath,
    'ocr_text': ocrText,
    'reminder_date': reminderDate?.toIso8601String(),
    'reminder_type': reminderType,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  ScannedDocument copyWith({
    String? id,
    String? title,
    List<String>? tags,
    String? imagePath,
    String? ocrText,
    DateTime? reminderDate,
    String? reminderType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ScannedDocument(
    id: id ?? this.id,
    title: title ?? this.title,
    tags: tags ?? this.tags,
    imagePath: imagePath ?? this.imagePath,
    ocrText: ocrText ?? this.ocrText,
    reminderDate: reminderDate ?? this.reminderDate,
    reminderType: reminderType ?? this.reminderType,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
