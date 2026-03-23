import 'package:sqflite/sqflite.dart';
import '../../dtos/feast_dto.dart';

abstract class IFeastApi {
  Future<List<FeastDto>> getAll();
  Future<FeastDto?> getById(String id, [DatabaseExecutor? txn]);
  Future<int> create(FeastDto feast, [DatabaseExecutor? txn]);
  Future<int> update(String id, FeastDto feast, [DatabaseExecutor? txn]);
  Future<int> delete(String id);

  Future<void> seedDemoIfEmpty();
}
