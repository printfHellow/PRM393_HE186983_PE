import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/feast.dart';
import '../../viewmodels/cooking/cooking_viewmodel.dart';
import '../../viewmodels/profile/profile_viewmodel.dart';
import '../widgets/timer_widget.dart';

class CookingModeScreen extends StatelessWidget {
  final Feast feast;

  const CookingModeScreen({super.key, required this.feast});

  Future<void> _showCompletionDialog(BuildContext context) async {
    // Cập nhật số lần nấu trong ProfileViewModel
    await context.read<ProfileViewModel>().incrementCookedCount();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            const Text(
              'Mâm cỗ hoàn tất!',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text('Bạn đã hoàn thành ${feast.name}!', textAlign: TextAlign.center),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Đóng dialog
                Navigator.pop(context); // Quay lại màn hình trước
              },
              child: const Text('Tuyệt vời! 🎊'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CookingViewModel>();

    // Nếu không có bước nào, thông báo và cho phép quay lại
    if (viewModel.steps.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF1A1210),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          title: Text(feast.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        body: const Center(
          child: Text(
            'Mâm cỗ này chưa có bước nấu nào.',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    final step = viewModel.currentStep;
    const primaryColor = Color(0xFFE67E22);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1210),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          feast.name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // === Progress indicator ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: List.generate(
                  viewModel.steps.length,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: index <= viewModel.currentStepIndex
                            ? primaryColor
                            : Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Bước ${viewModel.currentStepIndex + 1}/${viewModel.steps.length}',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
            ),

            // === Main content ===
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (step.timerMinutes != null) ...[
                      TimerWidget(
                        key: ValueKey('timer-${viewModel.currentStepIndex}'),
                        initialMinutes: step.timerMinutes!,
                        isLarge: true,
                        // BUG FIX: Thông báo ViewModel khi timer bắt đầu/dừng
                        onTimerStateChanged: viewModel.setTimerRunning,
                      ),
                      const SizedBox(height: 32),
                    ],
                    Text(
                      step.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // === Bottom navigation ===
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  if (!viewModel.isFirstStep)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: viewModel.previousStep,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Trước'),
                      ),
                    ),
                  if (!viewModel.isFirstStep) const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (viewModel.isLastStep) {
                          await _showCompletionDialog(context);
                        } else {
                          viewModel.nextStep();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(viewModel.isLastStep ? 'Hoàn thành' : 'Tiếp theo'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
