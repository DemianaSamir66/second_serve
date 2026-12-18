
class FoodItem {
  final String id;
  final String name;
  final String imageUrl;
  final double distanceKm;
  final int itemsLeft;

  const FoodItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.distanceKm,
    required this.itemsLeft,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    final image = json['image'];

    String imageUrl = '';

    if (image is Map) {
      imageUrl = (image['secure_url'] ?? '').toString();
    } else if (image is String) {
      imageUrl = image;
    }

    return FoodItem(
      id: (json['id'] ?? '').toString(),
      name: (json['title'] ?? '').toString(),
      imageUrl: imageUrl,
      distanceKm: 0.0,
      itemsLeft: int.tryParse(
        (json['quantityLeft'] ?? 0).toString(),
      ) ??
          0,
    );
  }
}
