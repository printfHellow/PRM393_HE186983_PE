import '../../../domain/entities/shopping_item.dart';
import '../../dtos/shopping_item_dto.dart';
import '../../interfaces/api/ishopping_api.dart';
import '../../interfaces/mapper/imapper.dart';
import '../../interfaces/repositories/ishopping_repository.dart';

class ShoppingRepository implements IShoppingRepository {
  final IShoppingApi api;
  final Imapper<ShoppingItemDto, ShoppingItem> mapper;

  ShoppingRepository({required this.api, required this.mapper});

  @override
  Future<void> seedDemoIfEmpty() async {
    // Kiểm tra xem đã từng seed dữ liệu chưa
    final hasSeeded = await api.getHasSeeded();
    if (hasSeeded) return;

    final list = await api.getAll();
    if (list.isNotEmpty) {
      await api.setHasSeeded(true);
      return;
    }

    final demoItems = [
      ShoppingItem(id: 's1', name: 'Thịt ba chỉ', quantity: 500, unit: 'g', feastName: 'Mâm Cỗ Tết', isChecked: false),
      ShoppingItem(id: 's2', name: 'Trứng vịt', quantity: 5, unit: 'quả', feastName: 'Mâm Cỗ Tết', isChecked: true),
    ];

    for (var item in demoItems) {
      await create(item);
    }
    
    // Đánh dấu đã seed thành công
    await api.setHasSeeded(true);
  }

  @override
  Future<bool> hasBeenSeeded() => api.getHasSeeded();

  @override
  Future<void> setSeeded(bool value) => api.setHasSeeded(value);

  @override
  Future<List<ShoppingItem>> getAll() async {
    final dtos = await api.getAll();
    return dtos.map(mapper.map).toList();
  }

  @override
  Future<ShoppingItem?> getById(String id) async {
    final dto = await api.getById(id);
    return dto == null ? null : mapper.map(dto);
  }

  @override
  Future<ShoppingItem> create(ShoppingItem item) async {
    final dto = ShoppingItemDto(
      id: item.id,
      name: item.name,
      quantity: item.quantity,
      unit: item.unit,
      feastName: item.feastName,
      isChecked: item.isChecked ? 1 : 0,
    );
    await api.create(dto);
    final savedDto = await api.getById(item.id);
    if (savedDto == null) throw Exception('Create failed');
    return mapper.map(savedDto);
  }

  @override
  Future<ShoppingItem> update(String id, ShoppingItem item) async {
    final dto = ShoppingItemDto(
      id: id,
      name: item.name,
      quantity: item.quantity,
      unit: item.unit,
      feastName: item.feastName,
      isChecked: item.isChecked ? 1 : 0,
    );
    await api.update(id, dto);
    final updatedDto = await api.getById(id);
    if (updatedDto == null) throw Exception('Update failed');
    return mapper.map(updatedDto);
  }

  @override
  Future<void> delete(String id) async {
    await api.delete(id);
  }

  @override
  Future<void> toggleStatus(String id, bool isChecked) async {
    await api.toggleStatus(id, isChecked);
  }

  @override
  Future<void> clearAll() async {
    await api.clearAll();
  }
}
