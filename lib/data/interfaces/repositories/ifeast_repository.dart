import '../../../domain/entities/feast.dart';

abstract class IFeastRepository {
  Future<void> seedDemoIfEmpty();
  
  Future<List<Feast>> getAll();
  Future<Feast?> getById(String id);
  Future<Feast> create(Feast feast);
  Future<Feast> update(String id, Feast feast);
  Future<void> delete(String id);
  
  Future<void> toggleFavorite(String id, bool isFavorite);
}
