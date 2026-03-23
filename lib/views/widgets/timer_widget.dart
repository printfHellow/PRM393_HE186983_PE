import 'dart:async';
import 'package:flutter/material.dart';

class TimerWidget extends StatefulWidget {
  final int initialMinutes;
  final bool isLarge;
  final VoidCallback? onComplete;
  // BUG FIX: Callback để thông báo trạng thái timer lên ViewModel
  final ValueChanged<bool>? onTimerStateChanged;

  const TimerWidget({
    super.key,
    required this.initialMinutes,
    this.isLarge = false,
    this.onComplete,
    this.onTimerStateChanged,
  });

  @override
  State<TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends State<TimerWidget>
    with SingleTickerProviderStateMixin {
  late int _totalSeconds;
  late int _remainingSeconds;
  Timer? _timer;
  bool _isRunning = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.initialMinutes * 60;
    _remainingSeconds = _totalSeconds;

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _startTimer() {
    setState(() => _isRunning = true);
    widget.onTimerStateChanged?.call(true);
    _pulseController.repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _pauseTimer();
        widget.onComplete?.call();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    _pulseController.stop();
    _pulseController.reset();
    setState(() => _isRunning = false);
    widget.onTimerStateChanged?.call(false);
  }

  void _resetTimer() {
    _timer?.cancel();
    _pulseController.stop();
    _pulseController.reset();
    setState(() {
      _remainingSeconds = _totalSeconds;
      _isRunning = false;
    });
    widget.onTimerStateChanged?.call(false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  double get _progress {
    if (_totalSeconds == 0) return 0;
    return (_totalSeconds - _remainingSeconds) / _totalSeconds;
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFE67E22);
    final size = widget.isLarge ? 200.0 : 80.0;
    final fontSize = widget.isLarge ? 42.0 : 16.0;
    final strokeWidth = widget.isLarge ? 8.0 : 4.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: _isRunning ? _pulseAnimation : const AlwaysStoppedAnimation(1.0),
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: size,
                  height: size,
                  child: CircularProgressIndicator(
                    value: 1,
                    strokeWidth: strokeWidth,
                    color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                SizedBox(
                  width: size,
                  height: size,
                  child: CircularProgressIndicator(
                    value: _progress,
                    strokeWidth: strokeWidth,
                    color: primaryColor,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  _formatTime(_remainingSeconds),
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: widget.isLarge ? 24 : 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildControlButton(
              icon: _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
              onTap: _isRunning ? _pauseTimer : _startTimer,
              isPrimary: true,
              size: widget.isLarge ? 56 : 36,
            ),
            const SizedBox(width: 12),
            _buildControlButton(
              icon: Icons.replay_rounded,
              onTap: _resetTimer,
              isPrimary: false,
              size: widget.isLarge ? 48 : 32,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isPrimary,
    required double size,
  }) {
    const primaryColor = Color(0xFFE67E22);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isPrimary
              ? primaryColor
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          color: isPrimary ? Colors.white : Theme.of(context).colorScheme.onSurface,
          size: size * 0.5,
        ),
      ),
    );
  }
}
