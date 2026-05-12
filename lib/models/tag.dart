class Tag {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Tag({required this.id, required this.name, required this.createdAt, required this.updatedAt});

  Tag copyWith({String? id, String? name, DateTime? createdAt, DateTime? updatedAt}) => Tag(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  static Tag? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final createdAtRaw = json['created_at'] ?? json['createdAt'];
    final updatedAtRaw = json['updated_at'] ?? json['updatedAt'];
    if (id is! String || id.isEmpty) return null;
    if (name is! String || name.trim().isEmpty) return null;
    if (createdAtRaw is! String || updatedAtRaw is! String) return null;

    final createdAt = DateTime.tryParse(createdAtRaw);
    final updatedAt = DateTime.tryParse(updatedAtRaw);
    if (createdAt == null || updatedAt == null) return null;

    return Tag(id: id, name: name.trim(), createdAt: createdAt, updatedAt: updatedAt);
  }
}
