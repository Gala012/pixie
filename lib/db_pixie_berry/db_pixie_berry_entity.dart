class ColoringProgress {
  final int? id;
  final String imageId;
  final String? colorData;
  final String? customColors;
  final double completionRate;
  final int isFavorite;
  final int isCompleted;
  final int isFirstOpen;
  final String createdAt;
  final String updatedAt;
  const ColoringProgress({
    this.id,
    required this.imageId,
    this.colorData,
    this.customColors,
    required this.completionRate,
    required this.isFavorite,
    required this.isCompleted,
    required this.isFirstOpen,
    required this.createdAt,
    required this.updatedAt,
  });
  factory ColoringProgress.fromMap(Map<String, dynamic> map) {
    return ColoringProgress(
      id: map['id'] as int?,
      imageId: map['image_id'] as String,
      colorData: map['color_data'] as String?,
      customColors: map['custom_colors'] as String?,
      completionRate: (map['completion_rate'] as num).toDouble(),
      isFavorite: map['is_favorite'] as int,
      isCompleted: map['is_completed'] as int,
      isFirstOpen: map['is_first_open'] as int,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'image_id': imageId,
      'color_data': colorData,
      'custom_colors': customColors,
      'completion_rate': completionRate,
      'is_favorite': isFavorite,
      'is_completed': isCompleted,
      'is_first_open': isFirstOpen,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
  ColoringProgress copyWith({
    int? id,
    String? imageId,
    String? colorData,
    String? customColors,
    double? completionRate,
    int? isFavorite,
    int? isCompleted,
    int? isFirstOpen,
    String? createdAt,
    String? updatedAt,
  }) {
    return ColoringProgress(
      id: id ?? this.id,
      imageId: imageId ?? this.imageId,
      colorData: colorData ?? this.colorData,
      customColors: customColors ?? this.customColors,
      completionRate: completionRate ?? this.completionRate,
      isFavorite: isFavorite ?? this.isFavorite,
      isCompleted: isCompleted ?? this.isCompleted,
      isFirstOpen: isFirstOpen ?? this.isFirstOpen,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
class UserItem {
  final int? id;
  final String itemType;
  final int quantity;
  final String updatedAt;
  const UserItem({
    this.id,
    required this.itemType,
    required this.quantity,
    required this.updatedAt,
  });
  factory UserItem.fromMap(Map<String, dynamic> map) {
    return UserItem(
      id: map['id'] as int?,
      itemType: map['item_type'] as String,
      quantity: map['quantity'] as int,
      updatedAt: map['updated_at'] as String,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'item_type': itemType,
      'quantity': quantity,
      'updated_at': updatedAt,
    };
  }
  UserItem copyWith({
    int? id,
    String? itemType,
    int? quantity,
    String? updatedAt,
  }) {
    return UserItem(
      id: id ?? this.id,
      itemType: itemType ?? this.itemType,
      quantity: quantity ?? this.quantity,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
class CustomImage {
  final int? id;
  final String imageId;
  final String name;
  final String originalPath;
  final String pixelatedPath;
  final int gridSize;
  final String colorMap;
  final String numberMap;
  final String createdAt;
  const CustomImage({
    this.id,
    required this.imageId,
    required this.name,
    required this.originalPath,
    required this.pixelatedPath,
    required this.gridSize,
    required this.colorMap,
    required this.numberMap,
    required this.createdAt,
  });
  factory CustomImage.fromMap(Map<String, dynamic> map) {
    return CustomImage(
      id: map['id'] as int?,
      imageId: map['image_id'] as String,
      name: map['name'] as String,
      originalPath: map['original_path'] as String,
      pixelatedPath: map['pixelated_path'] as String,
      gridSize: map['grid_size'] as int,
      colorMap: map['color_map'] as String,
      numberMap: map['number_map'] as String,
      createdAt: map['created_at'] as String,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'image_id': imageId,
      'name': name,
      'original_path': originalPath,
      'pixelated_path': pixelatedPath,
      'grid_size': gridSize,
      'color_map': colorMap,
      'number_map': numberMap,
      'created_at': createdAt,
    };
  }
  CustomImage copyWith({
    int? id,
    String? imageId,
    String? name,
    String? originalPath,
    String? pixelatedPath,
    int? gridSize,
    String? colorMap,
    String? numberMap,
    String? createdAt,
  }) {
    return CustomImage(
      id: id ?? this.id,
      imageId: imageId ?? this.imageId,
      name: name ?? this.name,
      originalPath: originalPath ?? this.originalPath,
      pixelatedPath: pixelatedPath ?? this.pixelatedPath,
      gridSize: gridSize ?? this.gridSize,
      colorMap: colorMap ?? this.colorMap,
      numberMap: numberMap ?? this.numberMap,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
