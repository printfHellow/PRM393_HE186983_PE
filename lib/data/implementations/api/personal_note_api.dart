import '../../dtos/personal_note_dto.dart';
import '../../interfaces/api/ipersonal_note_api.dart';
import '../local/app_database.dart';

class PersonalNoteApi implements IPersonalNoteApi {
  final AppDatabase database;

  PersonalNoteApi({required this.database});

  @override
  Future<List<PersonalNoteDto>> getAll() async {
    final db = await database.db;
    final List<Map<String, dynamic>> maps = await db.query('personal_notes');
    return maps.map((map) => PersonalNoteDto.fromMap(map)).toList();
  }

  @override
  Future<List<PersonalNoteDto>> getByFeastId(String feastId) async {
    final db = await database.db;
    final List<Map<String, dynamic>> maps = await db.query(
      'personal_notes',
      where: 'feast_id = ?',
      whereArgs: [feastId],
    );
    return maps.map((map) => PersonalNoteDto.fromMap(map)).toList();
  }

  @override
  Future<PersonalNoteDto?> getById(String id) async {
    final db = await database.db;
    final List<Map<String, dynamic>> maps = await db.query(
      'personal_notes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return PersonalNoteDto.fromMap(maps.first);
  }

  @override
  Future<int> create(PersonalNoteDto note) async {
    final db = await database.db;
    return await db.insert('personal_notes', note.toMap());
  }

  @override
  Future<int> delete(String id) async {
    final db = await database.db;
    return await db.delete('personal_notes', where: 'id = ?', whereArgs: [id]);
  }
}
