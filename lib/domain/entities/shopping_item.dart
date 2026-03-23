class ShoppingItem {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final String feastName;
  final bool isChecked;

  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.feastName,
    this.isChecked = false,
  });

  ShoppingItem copyWith({
    bool? isChecked,
  }) {
    return ShoppingItem(
      id: this.id,
      name: this.name,
      quantity: this.quantity,
      unit: this.unit,
      feastName: this.feastName,
      isChecked: isChecked ?? this.isChecked,
    );
  }
}
