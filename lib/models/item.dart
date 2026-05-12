class Item {
  final String id;
  final String name;
  final String containerId;
  final String locationId;
  final String ownerId;
  final String? category;
  final List<String> tags;
  final int quantity;
  final String? imageUrl;
  final String? notes;
  final String? status;
  final bool isQuickStash;
  final DateTime createdAt;
  final DateTime updatedAt;

  Item({
    required this.id,
    required this.name,
    required this.containerId,
    required this.locationId,
    required this.ownerId,
    this.category,
    this.tags = const [],
    this.quantity = 1,
    this.imageUrl,
    this.notes,
    this.status,
    this.isQuickStash = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    id: json['id'] as String,
    name: json['name'] as String,
    containerId: json['container_id'] as String,
    locationId: json['location_id'] as String,
    ownerId: (json['owner_user_id'] as String?) ?? (json['owner_id'] as String?) ?? '',
    category: json['category'] as String?,
    // Tags are stored in `tag_links` in Supabase. This list is populated by ItemService.
    tags: json['tags'] != null ? List<String>.from(json['tags'] as List) : const [],
    quantity: json['quantity'] as int? ?? 1,
    imageUrl: json['image_url'] as String?,
    notes: (json['notes'] as String?) ?? (json['description'] as String?),
    status: json['status'] as String?,
    isQuickStash: (json['is_quickstash'] as bool?) ?? false,
    createdAt: DateTime.tryParse((json['created_at'] as String?) ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse((json['updated_at'] as String?) ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'container_id': containerId,
    'location_id': locationId,
    'owner_user_id': ownerId,
    'category': category,
    // Do not persist tags array in Supabase; use tag_links.
    'quantity': quantity,
    'image_url': imageUrl,
    'description': notes,
    'status': status,
    'is_quickstash': isQuickStash,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  Item copyWith({
    String? id,
    String? name,
    String? containerId,
    String? locationId,
    String? ownerId,
    String? category,
    List<String>? tags,
    int? quantity,
    String? imageUrl,
    String? notes,
    String? status,
    bool? isQuickStash,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Item(
    id: id ?? this.id,
    name: name ?? this.name,
    containerId: containerId ?? this.containerId,
    locationId: locationId ?? this.locationId,
    ownerId: ownerId ?? this.ownerId,
    category: category ?? this.category,
    tags: tags ?? this.tags,
    quantity: quantity ?? this.quantity,
    imageUrl: imageUrl ?? this.imageUrl,
    notes: notes ?? this.notes,
    status: status ?? this.status,
    isQuickStash: isQuickStash ?? this.isQuickStash,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
