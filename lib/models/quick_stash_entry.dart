class QuickStashEntry {
  final String id;
  final String itemDescription;
  final List<String> itemTags;
  final String? itemImagePath;
  final String locationDescription;
  final List<String> locationTags;
  final String? locationImagePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  QuickStashEntry({
    required this.id,
    required this.itemDescription,
    this.itemTags = const [],
    this.itemImagePath,
    required this.locationDescription,
    this.locationTags = const [],
    this.locationImagePath,
    required this.createdAt,
    required this.updatedAt,
  });

  factory QuickStashEntry.fromJson(Map<String, dynamic> json) => QuickStashEntry(
    id: json['id'] as String,
    itemDescription: json['item_description'] as String,
    itemTags: json['item_tags'] != null ? List<String>.from(json['item_tags'] as List) : const [],
    itemImagePath: json['item_image_path'] as String?,
    locationDescription: json['location_description'] as String,
    locationTags: json['location_tags'] != null ? List<String>.from(json['location_tags'] as List) : const [],
    locationImagePath: json['location_image_path'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'item_description': itemDescription,
    'item_tags': itemTags,
    'item_image_path': itemImagePath,
    'location_description': locationDescription,
    'location_tags': locationTags,
    'location_image_path': locationImagePath,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  QuickStashEntry copyWith({
    String? id,
    String? itemDescription,
    List<String>? itemTags,
    String? itemImagePath,
    String? locationDescription,
    List<String>? locationTags,
    String? locationImagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => QuickStashEntry(
    id: id ?? this.id,
    itemDescription: itemDescription ?? this.itemDescription,
    itemTags: itemTags ?? this.itemTags,
    itemImagePath: itemImagePath ?? this.itemImagePath,
    locationDescription: locationDescription ?? this.locationDescription,
    locationTags: locationTags ?? this.locationTags,
    locationImagePath: locationImagePath ?? this.locationImagePath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
