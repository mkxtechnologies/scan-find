class Container {
  final String id;
  final String name;
  final String qrCodeId;
  final String locationId;
  final String ownerId;
  final String? room;
  final String? category;
  final String? colorKey;
  final String? size;
  final String? imageUrl;
  final String? description;
  final String status;
  final DateTime? lastScanned;
  final DateTime createdAt;
  final DateTime updatedAt;

  Container({
    required this.id,
    required this.name,
    required this.qrCodeId,
    required this.locationId,
    required this.ownerId,
    this.room,
    this.category,
    this.colorKey,
    this.size,
    this.imageUrl,
    this.description,
    this.status = 'actief',
    this.lastScanned,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Container.fromJson(Map<String, dynamic> json) => Container(
    id: json['id'] as String,
    name: json['name'] as String,
    qrCodeId: (json['qr_code_id'] as String?) ?? (json['qr_code'] as String?) ?? '',
    locationId: json['location_id'] as String,
    ownerId: (json['owner_user_id'] as String?) ?? (json['owner_id'] as String?) ?? '',
    room: (json['room'] as String?) ?? (json['zone'] as String?),
    category: json['category'] as String? ?? (json['type'] as String?),
    colorKey: (json['color_key'] as String?) ?? (json['color'] as String?),
    size: json['size'] as String?,
    imageUrl: json['image_url'] as String?,
    description: json['description'] as String?,
    status: json['status'] as String? ?? 'actief',
    lastScanned: json['last_scanned'] != null ? DateTime.tryParse(json['last_scanned'] as String) : null,
    createdAt: DateTime.tryParse((json['created_at'] as String?) ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse((json['updated_at'] as String?) ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    // Supabase schema uses `qr_code`.
    'qr_code': qrCodeId,
    'location_id': locationId,
    'owner_user_id': ownerId,
    // Supabase schema uses `zone`.
    'zone': room,
    // Supabase schema uses `type`.
    'type': category,
    'color_key': colorKey,
    'size': size,
    'image_url': imageUrl,
    'description': description,
    'status': status,
    'last_scanned': lastScanned?.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  Container copyWith({
    String? id,
    String? name,
    String? qrCodeId,
    String? locationId,
    String? ownerId,
    String? room,
    String? category,
    String? colorKey,
    String? size,
    String? imageUrl,
    String? description,
    String? status,
    DateTime? lastScanned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Container(
    id: id ?? this.id,
    name: name ?? this.name,
    qrCodeId: qrCodeId ?? this.qrCodeId,
    locationId: locationId ?? this.locationId,
    ownerId: ownerId ?? this.ownerId,
    room: room ?? this.room,
    category: category ?? this.category,
    colorKey: colorKey ?? this.colorKey,
    size: size ?? this.size,
    imageUrl: imageUrl ?? this.imageUrl,
    description: description ?? this.description,
    status: status ?? this.status,
    lastScanned: lastScanned ?? this.lastScanned,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
