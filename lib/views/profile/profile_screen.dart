import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/profile/profile_viewmodel.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileViewModel>().init();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<ProfileViewModel>().init();
    }
  }

  // ── Language bottom sheet ──
  void _showLanguageSheet(BuildContext context, ProfileViewModel vm) {
    const languages = [
      {'code': 'vi', 'label': 'Tiếng Việt', 'flag': '🇻🇳', 'available': true},
      {'code': 'en', 'label': 'English',    'flag': '🇬🇧', 'available': false},
      {'code': 'zh', 'label': '中文',        'flag': '🇨🇳', 'available': false},
      {'code': 'ko', 'label': '한국어',       'flag': '🇰🇷', 'available': false},
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40, height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                'Chọn ngôn ngữ',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              ...languages.map((lang) {
                final isSelected = vm.language == lang['code'];
                final isAvailable = lang['available'] as bool;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Text(lang['flag'] as String,
                      style: const TextStyle(fontSize: 28)),
                  title: Text(lang['label'] as String,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                        color: isAvailable ? null : Colors.grey,
                      )),
                  trailing: isAvailable
                      ? (isSelected
                          ? const Icon(Icons.check_circle_rounded,
                              color: Color(0xFFE67E22))
                          : null)
                      : Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Sắp ra mắt',
                              style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ),
                  onTap: isAvailable
                      ? () async {
                          await vm.setLanguage(lang['code'] as String);
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Đã chuyển sang ${lang['label']}'),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                backgroundColor: const Color(0xFFE67E22),
                              ),
                            );
                          }
                        }
                      : null,
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    const primaryColor = Color(0xFFE67E22);
    const primaryDark = Color(0xFFD35400);

    final langLabels = {'vi': 'Tiếng Việt 🇻🇳', 'en': 'English 🇬🇧'};

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 12),

            // ── Avatar card ──
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor, primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4), width: 2),
                    ),
                    child: const Center(
                      child: Text('👨‍🍳', style: TextStyle(fontSize: 36)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Đầu bếp Gia đình',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700)),
                        SizedBox(height: 4),
                        Text('Yêu bếp, yêu gia đình ❤️',
                            style:
                                TextStyle(color: Colors.white, fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Stats ──
            Row(
              children: [
                _buildStatCard(context,
                    icon: Icons.restaurant_outlined,
                    label: 'Đã nấu',
                    value: '${vm.cookedFeastsCount}',
                    color: primaryColor),
                const SizedBox(width: 12),
                _buildStatCard(context,
                    icon: Icons.auto_stories_outlined,
                    label: 'Bí kíp',
                    value: '${vm.personalNotesCount}',
                    color: const Color(0xFF2ECC71)),
                const SizedBox(width: 12),
                _buildStatCard(context,
                    icon: Icons.favorite_outline,
                    label: 'Yêu thích',
                    value: '${vm.favoriteFeastsCount}',
                    color: const Color(0xFFE74C3C)),
              ],
            ),
            const SizedBox(height: 28),

            // ── Settings ──
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Cài đặt',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 12),

            // Dark mode — Switch hoạt động thực sự
            _buildSettingTile(
              context,
              icon: vm.isDarkMode
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              title: 'Chế độ tối',
              subtitle: vm.isDarkMode ? 'Đang bật' : 'Đang tắt',
              trailing: Switch(
                value: vm.isDarkMode,
                onChanged: (value) async {
                  await vm.toggleDarkMode(value);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(value
                          ? 'Đã bật chế độ tối 🌙'
                          : 'Đã tắt chế độ tối ☀️'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      backgroundColor: value
                          ? const Color(0xFF2C3E50)
                          : const Color(0xFFE67E22),
                      duration: const Duration(seconds: 1),
                    ));
                  }
                },
                activeColor: primaryColor,
              ),
            ),

            // Thông báo — lưu preference, hiển thị xác nhận
            _buildSettingTile(
              context,
              icon: vm.notificationsEnabled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
              title: 'Thông báo',
              subtitle: vm.notificationsEnabled
                  ? 'Đang nhận thông báo'
                  : 'Đã tắt thông báo',
              trailing: Switch(
                value: vm.notificationsEnabled,
                onChanged: (value) async {
                  await vm.toggleNotifications(value);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(value
                          ? 'Đã bật thông báo 🔔'
                          : 'Đã tắt thông báo 🔕'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      backgroundColor: value
                          ? const Color(0xFF27AE60)
                          : const Color(0xFF7F8C8D),
                      duration: const Duration(seconds: 1),
                    ));
                  }
                },
                activeColor: primaryColor,
              ),
            ),

            // Ngôn ngữ — mở bottom sheet chọn
            _buildSettingTile(
              context,
              icon: Icons.language_rounded,
              title: 'Ngôn ngữ',
              subtitle: langLabels[vm.language] ?? 'Tiếng Việt 🇻🇳',
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: () => _showLanguageSheet(context, vm),
            ),

            // Về ứng dụng
            _buildSettingTile(
              context,
              icon: Icons.info_outline_rounded,
              title: 'Về ứng dụng',
              subtitle: 'Phiên bản 1.0.0',
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Sổ tay Mâm cỗ',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2025 Sổ tay Mâm cỗ',
                children: [
                  const SizedBox(height: 16),
                  const Text(
                      'Ứng dụng lưu giữ công thức nấu ăn truyền thống Việt Nam.'),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context,
      {required IconData icon,
      required String label,
      required String value,
      required Color color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                    )),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .surfaceContainerHighest
                .withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFFE67E22)),
        ),
        title: Text(title,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                )),
        trailing: trailing,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
