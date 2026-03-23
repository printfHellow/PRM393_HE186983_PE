import '../../../domain/entities/shopping_item.dart';

abstract class IShoppingRepository {
  Future<void> seedDemoIfEmpty();
  
  Future<List<ShoppingItem>> getAll();
  Future<ShoppingItem?> getById(String id);
  Future<ShoppingItem> create(ShoppingItem item);
  Future<ShoppingItem> update(String id, ShoppingItem item);
  Future<void> delete(String id);
  Future<void> toggleStatus(String id, bool isChecked);
  Future<void> clearAll();
  
  Future<bool> hasBeenSeeded();
  Future<void> setSeeded(bool value);
}
