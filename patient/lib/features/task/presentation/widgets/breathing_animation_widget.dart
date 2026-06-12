import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum BreathingPhase { inhale, holdIn, exhale, holdOut }

class BreathingAnimationWidget extends StatefulWidget {
  final VoidCallback onComplete;

  const BreathingAnimationWidget({super.key, required this.onComplete});

  @override
  State<BreathingAnimationWidget> createState() => _BreathingAnimationWidgetState();
}

class _BreathingAnimationWidgetState extends State<BreathingAnimationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  
  BreathingPhase _currentPhase = BreathingPhase.inhale;
  bool _isPlaying = false;
  int _secondsRemaining = 4;
  int _completedCycles = 0;
  final int _targetCycles = 4; // 4 cycles is 64 seconds total
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 2.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed || status == AnimationStatus.dismissed) {
        if (_isPlaying) {
          _moveToNextPhase();
        }
      }
    });
  }

  void _startBreathing() {
    setState(() {
      _isPlaying = true;
    });
    _runTimer();
    _playPhaseAnimation();
  }

  void _pauseBreathing() {
    setState(() {
      _isPlaying = false;
    });
    _timer?.cancel();
    _controller.stop();
  }

  void _playPhaseAnimation() {
    switch (_currentPhase) {
      case BreathingPhase.inhale:
        _controller.forward(from: 0.0);
        break;
      case BreathingPhase.holdIn:
        // No movement, pulsing effect done by builder
        _controller.forward(from: 0.0);
        break;
      case BreathingPhase.exhale:
        _controller.reverse(from: 1.0);
        break;
      case BreathingPhase.holdOut:
        // No movement
        _controller.reverse(from: 0.0);
        break;
    }
  }

  void _runTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining > 1) {
          _secondsRemaining--;
        } else {
          _secondsRemaining = 4;
        }
      });
    });
  }

  void _moveToNextPhase() {
    if (!mounted) return;
    setState(() {
      _secondsRemaining = 4;
      switch (_currentPhase) {
        case BreathingPhase.inhale:
          _currentPhase = BreathingPhase.holdIn;
          break;
        case BreathingPhase.holdIn:
          _currentPhase = BreathingPhase.exhale;
          break;
        case BreathingPhase.exhale:
          _currentPhase = BreathingPhase.holdOut;
          break;
        case BreathingPhase.holdOut:
          _currentPhase = BreathingPhase.inhale;
          _completedCycles++;
          if (_completedCycles >= _targetCycles) {
            _isPlaying = false;
            _timer?.cancel();
            _controller.stop();
            _showCompletionDialog();
          }
          break;
      }
    });

    if (_isPlaying) {
      _playPhaseAnimation();
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.green,
                  size: 60,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Breathing Complete!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'You completed 4 cycles of Box Breathing. Great job calming your mind.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onComplete();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonColor,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Mark Task Done',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getPhaseText() {
    switch (_currentPhase) {
      case BreathingPhase.inhale:
        return 'Inhale';
      case BreathingPhase.holdIn:
        return 'Hold';
      case BreathingPhase.exhale:
        return 'Exhale';
      case BreathingPhase.holdOut:
        return 'Hold';
    }
  }

  String _getPhaseInstruction() {
    switch (_currentPhase) {
      case BreathingPhase.inhale:
        return 'Fill your lungs slowly with fresh air';
      case BreathingPhase.holdIn:
        return 'Hold the air in your lungs calmly';
      case BreathingPhase.exhale:
        return 'Release the breath completely';
      case BreathingPhase.holdOut:
        return 'Rest with empty lungs';
    }
  }

  Color _getPhaseColor() {
    switch (_currentPhase) {
      case BreathingPhase.inhale:
        return const Color(0xFF64B5F6); // Soft sky blue
      case BreathingPhase.holdIn:
        return const Color(0xFF4DB6AC); // Calm teal
      case BreathingPhase.exhale:
        return const Color(0xFF81C784); // Soft green
      case BreathingPhase.holdOut:
        return const Color(0xFFBA68C8); // Soft purple
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Visual progress bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress: $_completedCycles/$_targetCycles cycles',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    '${((_completedCycles / _targetCycles) * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _completedCycles / _targetCycles,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 60),

        // Breathing Circle Animation Area
        SizedBox(
          height: 260,
          child: Center(
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                double scale = _scaleAnimation.value;
                
                // Add a gentle pulse during Hold phases
                if (_isPlaying) {
                  if (_currentPhase == BreathingPhase.holdIn) {
                    scale = 2.2 + (0.05 * double.parse((_secondsRemaining % 2 == 0 ? 1 : -1).toString()));
                  } else if (_currentPhase == BreathingPhase.holdOut) {
                    scale = 1.0 + (0.03 * double.parse((_secondsRemaining % 2 == 0 ? 1 : -1).toString()));
                  }
                }

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer pulsating aura ring
                    Container(
                      width: 100 * scale,
                      height: 100 * scale,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _getPhaseColor().withAlpha(30),
                        border: Border.all(
                          color: _getPhaseColor().withAlpha(60),
                          width: 2,
                        ),
                      ),
                    ),
                    // Inner colored breathing ball
                    Container(
                      width: 80 * scale,
                      height: 80 * scale,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            _getPhaseColor(),
                            _getPhaseColor().withAlpha(180),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _getPhaseColor().withAlpha(100),
                            blurRadius: 15,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _isPlaying ? '$_secondsRemaining' : '4',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 40),

        // Current phase title & text
        Text(
          _isPlaying ? _getPhaseText() : 'Ready to begin?',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: _isPlaying ? _getPhaseColor() : AppColors.textDark,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            _isPlaying ? _getPhaseInstruction() : 'Tap the start button below to begin your Box Breathing exercise.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 60),

        // Controls
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: _isPlaying ? _pauseBreathing : _startBreathing,
              icon: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 28,
                color: Colors.white,
              ),
              label: Text(
                _isPlaying ? 'Pause' : 'Start',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonColor,
                minimumSize: const Size(160, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                elevation: 3,
                shadowColor: AppColors.primary.withAlpha(80),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
