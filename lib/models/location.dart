class Location {
  final String id;
  final String name;
  final String type;
  final String? address;
  final String? imageUrl;
  final String ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Location({
    required this.id,
    required this.name,
    required this.type,
    this.address,
    this.imageUrl,
    required this.ownerId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    id: json['id'] as String,
    name: json['name'] as String,
    type: (json['type'] as String?) ?? '',
    address: json['address'] as String?,
    imageUrl: json['image_url'] as String?,
    ownerId: (json['owner_user_id'] as String?) ?? (json['owner_id'] as String?) ?? '',
    createdAt: DateTime.tryParse((json['created_at'] as String?) ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse((json['updated_at'] as String?) ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'address': address,
    'image_url': imageUrl,
    'owner_user_id': ownerId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  Location copyWith({
    String? id,
    String? name,
    String? type,
    String? address,
    String? imageUrl,
    String? ownerId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Location(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    address: address ?? this.address,
    imageUrl: imageUrl ?? this.imageUrl,
    ownerId: ownerId ?? this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
