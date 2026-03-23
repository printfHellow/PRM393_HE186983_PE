import '../../../domain/entities/personal_note.dart';
import '../../dtos/personal_note_dto.dart';
import '../../interfaces/mapper/imapper.dart';

class PersonalNoteMapper implements Imapper<PersonalNoteDto, PersonalNote> {
  @override
  PersonalNote map(PersonalNoteDto input) {
    return PersonalNote(
      id: input.id,
      feastId: input.feastId,
      content: input.content,
      isHeirloom: input.isHeirloom == 1,
      createdAt: DateTime.parse(input.createdAt),
    );
  }
}
