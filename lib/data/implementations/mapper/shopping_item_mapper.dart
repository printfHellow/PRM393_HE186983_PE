import '../../../domain/entities/shopping_item.dart';
import '../../dtos/shopping_item_dto.dart';
import '../../interfaces/mapper/imapper.dart';

class ShoppingItemMapper implements Imapper<ShoppingItemDto, ShoppingItem> {
  @override
  ShoppingItem map(ShoppingItemDto input) {
    return ShoppingItem(
      id: input.id,
      name: input.name,
      quantity: input.quantity,
      unit: input.unit,
      feastName: input.feastName,
      isChecked: input.isChecked == 1,
    );
  }
}
