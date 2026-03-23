import '../../../domain/entities/personal_note.dart';

abstract class IPersonalNoteRepository {
  Future<void> seedDemoIfEmpty();
  
  Future<List<PersonalNote>> getAll();
  Future<List<PersonalNote>> getByFeastId(String feastId);
  Future<PersonalNote?> getById(String id);
  Future<PersonalNote> create(PersonalNote note);
  Future<void> delete(String id);
}
