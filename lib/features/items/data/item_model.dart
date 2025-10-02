class ItemModel {
  final int id;
  final int userId;
  final String name;
  final String category;
  final String? description;
  final DateTime? purchaseDate;
  final double? value;
  final String? imagePath;

  ItemModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    this.description,
    this.purchaseDate,
    this.value,
    this.imagePath,
  });
}
