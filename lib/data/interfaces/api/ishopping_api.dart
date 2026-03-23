import '../../dtos/shopping_item_dto.dart';

abstract class IShoppingApi {
  Future<List<ShoppingItemDto>> getAll();
  Future<ShoppingItemDto?> getById(String id);
  Future<int> create(ShoppingItemDto item);
  Future<int> update(String id, ShoppingItemDto item);
  Future<int> delete(String id);
  Future<int> toggleStatus(String id, bool isChecked);
  Future<void> clearAll();
  
  // Quản lý trạng thái đã từng seed dữ liệu hay chưa
  Future<bool> getHasSeeded();
  Future<void> setHasSeeded(bool value);
}
