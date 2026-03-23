class PersonalNote {
  final String id;
  final String feastId;
  final String content;
  final bool isHeirloom; // Đánh dấu bí kíp gia truyền
  final DateTime createdAt;

  const PersonalNote({
    required this.id,
    required this.feastId,
    required this.content,
    this.isHeirloom = false,
    required this.createdAt,
  });
}
