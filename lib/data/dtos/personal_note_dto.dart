class PersonalNoteDto {
  final String id;
  final String feastId;
  final String content;
  final int isHeirloom; // SQLite dùng int cho bool
  final String createdAt; // SQLite dùng String cho DateTime

  PersonalNoteDto({
    required this.id,
    required this.feastId,
    required this.content,
    required this.isHeirloom,
    required this.createdAt,
  });

  // Chuyển từ Map (SQLite) sang DTO
  factory PersonalNoteDto.fromMap(Map<String, dynamic> map) {
    return PersonalNoteDto(
      id: map['id'] as String,
      feastId: map['feast_id'] as String,
      content: map['content'] as String,
      isHeirloom: map['is_heirloom'] as int,
      createdAt: map['created_at'] as String,
    );
  }

  // Chuyển từ DTO sang Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'feast_id': feastId,
      'content': content,
      'is_heirloom': isHeirloom,
      'created_at': createdAt,
    };
  }
}
