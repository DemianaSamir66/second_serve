class FoodItem {
  final String id;
  final String name;
  final String imageUrl; // رابط من الـ backend (فاضي  placeholder)
  final double distanceKm;
  final int itemsLeft;

  const FoodItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.distanceKm,
    required this.itemsLeft,
  });

//   API
// factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(...);
}