import '../../../domain/entities/personal_note.dart';
import '../../dtos/personal_note_dto.dart';
import '../../interfaces/api/ipersonal_note_api.dart';
import '../../interfaces/mapper/imapper.dart';
import '../../interfaces/repositories/ipersonal_note_repository.dart';

class PersonalNoteRepository implements IPersonalNoteRepository {
  final IPersonalNoteApi api;
  final Imapper<PersonalNoteDto, PersonalNote> mapper;

  PersonalNoteRepository({required this.api, required this.mapper});

  @override
  Future<void> seedDemoIfEmpty() async {
    // Logic seed demo notes if needed
  }

  @override
  Future<List<PersonalNote>> getAll() async {
    final dtos = await api.getAll();
    return dtos.map(mapper.map).toList();
  }

  @override
  Future<List<PersonalNote>> getByFeastId(String feastId) async {
    final dtos = await api.getByFeastId(feastId);
    return dtos.map(mapper.map).toList();
  }

  @override
  Future<PersonalNote?> getById(String id) async {
    final dto = await api.getById(id);
    return dto == null ? null : mapper.map(dto);
  }

  @override
  Future<PersonalNote> create(PersonalNote note) async {
    final dto = PersonalNoteDto(
      id: note.id,
      feastId: note.feastId,
      content: note.content,
      isHeirloom: note.isHeirloom ? 1 : 0,
      createdAt: note.createdAt.toIso8601String(),
    );
    await api.create(dto);
    final savedDto = await api.getById(note.id);
    if (savedDto == null) throw Exception('Create note failed');
    return mapper.map(savedDto);
  }

  @override
  Future<void> delete(String id) async {
    await api.delete(id);
  }
}
