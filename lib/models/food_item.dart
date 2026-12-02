/// A single menu item (name, category and cost) stored in the `food_items` table.
class FoodItem {
  const FoodItem({
    this.id,
    required this.name,
    required this.category,
    required this.cost,
  });

  final int? id;
  final String name;
  final String category;
  final double cost;

  factory FoodItem.fromMap(Map<String, Object?> map) {
    return FoodItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      cost: (map['cost'] as num).toDouble(),
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'category': category,
      'cost': cost,
    };
  }

  FoodItem copyWith({int? id, String? name, String? category, double? cost}) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      cost: cost ?? this.cost,
    );
  }

  @override
  bool operator ==(Object other) => other is FoodItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
