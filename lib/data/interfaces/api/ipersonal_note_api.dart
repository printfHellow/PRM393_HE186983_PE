import '../../dtos/personal_note_dto.dart';

abstract class IPersonalNoteApi {
  Future<List<PersonalNoteDto>> getAll();
  Future<List<PersonalNoteDto>> getByFeastId(String feastId);
  Future<PersonalNoteDto?> getById(String id);
  Future<int> create(PersonalNoteDto note);
  Future<int> delete(String id);
}
