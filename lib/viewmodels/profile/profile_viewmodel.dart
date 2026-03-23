import 'package:flutter/foundation.dart';
import '../../data/implementations/local/app_database.dart';
import '../../data/interfaces/repositories/ifeast_repository.dart';
import '../../data/interfaces/repositories/ipersonal_note_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  final IFeastRepository feastRepo;
  final IPersonalNoteRepository noteRepo;
  final AppDatabase _db;

  ProfileViewModel({
    required this.feastRepo,
    required this.noteRepo,
  }) : _db = AppDatabase.instance;

  // ── Settings (persisted to app_settings) ──
  bool isDarkMode = false;
  bool notificationsEnabled = true;
  String language = 'vi'; // 'vi' | 'en'

  // ── Stats ──
  int cookedFeastsCount = 0;
  int favoriteFeastsCount = 0;
  int personalNotesCount = 0;

  bool loading = false;
  String? error;

  Future<void> init() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      // Load stats từ DB
      final feasts = await feastRepo.getAll();
      favoriteFeastsCount = feasts.where((f) => f.isFavorite).length;

      final allNotes = await noteRepo.getAll();
      personalNotesCount = allNotes.length;

      final savedCooked = await _db.getSetting('cookedFeastsCount');
      cookedFeastsCount = int.tryParse(savedCooked ?? '0') ?? 0;

      // Load settings từ DB
      final savedDark = await _db.getSetting('isDarkMode');
      isDarkMode = savedDark == 'true';

      final savedNotif = await _db.getSetting('notificationsEnabled');
      notificationsEnabled = savedNotif != 'false'; // default true

      final savedLang = await _db.getSetting('language');
      language = savedLang ?? 'vi';

    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // ── Dark mode — thay đổi thực sự apply toàn app qua MaterialApp ──
  Future<void> toggleDarkMode(bool value) async {
    isDarkMode = value;
    notifyListeners(); // MaterialApp rebuild ngay lập tức
    await _db.setSetting('isDarkMode', value.toString());
  }

  // ── Thông báo — lưu preference, UI dùng để quyết định có notify không ──
  Future<void> toggleNotifications(bool value) async {
    notificationsEnabled = value;
    notifyListeners();
    await _db.setSetting('notificationsEnabled', value.toString());
  }

  // ── Ngôn ngữ ──
  Future<void> setLanguage(String langCode) async {
    language = langCode;
    notifyListeners();
    await _db.setSetting('language', langCode);
  }

  // ── Stats helpers ──
  void incrementFavoriteCount() {
    favoriteFeastsCount++;
    notifyListeners();
  }

  void decrementFavoriteCount() {
    if (favoriteFeastsCount > 0) favoriteFeastsCount--;
    notifyListeners();
  }

  void incrementNoteCount() {
    personalNotesCount++;
    notifyListeners();
  }

  void decrementNoteCount() {
    if (personalNotesCount > 0) personalNotesCount--;
    notifyListeners();
  }

  Future<void> incrementCookedCount() async {
    cookedFeastsCount++;
    notifyListeners();
    await _db.setSetting('cookedFeastsCount', cookedFeastsCount.toString());
  }
}
