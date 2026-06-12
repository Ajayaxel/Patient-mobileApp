// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:patient/core/theme/app_colors.dart';
import 'package:patient/core/widgets/app_toast.dart';
import '../bloc/mood_bloc/mood_bloc.dart';
import '../bloc/mood_bloc/mood_state.dart';
import '../bloc/mood_bloc/mood_event.dart';
import '../bloc/checkin_bloc/checkin_bloc.dart';
import '../bloc/checkin_bloc/checkin_event.dart';
import '../bloc/checkin_bloc/checkin_state.dart';
import 'mood_history_page.dart';

class MoodLoggingPage extends StatefulWidget {
  final int? initialMoodIndex;

  const MoodLoggingPage({super.key, this.initialMoodIndex});

  @override
  State<MoodLoggingPage> createState() => _MoodLoggingPageState();
}

class _MoodLoggingPageState extends State<MoodLoggingPage> {
  int? _selectedMoodIndex;
  final TextEditingController _noteController = TextEditingController();
  final Set<String> _selectedTags = {};
  bool _sharedWithDoctor = true;

  @override
  void initState() {
    super.initState();
    _selectedMoodIndex = widget.initialMoodIndex;
    _noteController.text = "";
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    final weekday = weekdays[now.weekday - 1];
    final month = months[now.month - 1];
    final day = now.day;
    
    final hour24 = now.hour;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    
    return "$weekday, $day $month • $hour12:$minute $period";
  }

  IconData _getFeelingEmoji(String name) {
    switch (name.toLowerCase()) {
      case 'awful':
        return Icons.sentiment_very_dissatisfied_outlined;
      case 'low':
      case 'down':
        return Icons.sentiment_dissatisfied_outlined;
      case 'ok':
      case 'okay':
        return Icons.sentiment_neutral_outlined;
      case 'good':
        return Icons.sentiment_satisfied_outlined;
      case 'great':
        return Icons.sentiment_very_satisfied_outlined;
      default:
        return Icons.sentiment_satisfied_outlined;
    }
  }

  Color _getFeelingColor(String name) {
    switch (name.toLowerCase()) {
      case 'awful':
        return const Color(0xFFE53935);
      case 'low':
      case 'down':
        return const Color(0xFFFB8C00);
      case 'ok':
      case 'okay':
        return const Color(0xFF757575);
      case 'good':
        return const Color(0xFF43A047);
      case 'great':
        return const Color(0xFF1E88E5);
      default:
        return AppColors.primary;
    }
  }

  Gradient _getOrbGradient(String name) {
    switch (name.toLowerCase()) {
      case 'awful':
        return const RadialGradient(
          center: Alignment(-0.25, -0.25),
          radius: 0.85,
          colors: [
            Color(0xFFFF897A), // Highlight
            Color(0xFFE53935), // Base
            Color(0xFFB71C1C), // Shadow edge
          ],
          stops: [0.0, 0.6, 1.0],
        );
      case 'low':
      case 'down':
        return const RadialGradient(
          center: Alignment(-0.25, -0.25),
          radius: 0.85,
          colors: [
            Color(0xFFFFB37C),
            Color(0xFFFB8C00),
            Color(0xFFE65100),
          ],
          stops: [0.0, 0.6, 1.0],
        );
      case 'ok':
      case 'okay':
        return const RadialGradient(
          center: Alignment(-0.25, -0.25),
          radius: 0.85,
          colors: [
            Color(0xFFE0E0E0),
            Color(0xFF757575),
            Color(0xFF424242),
          ],
          stops: [0.0, 0.6, 1.0],
        );
      case 'good':
        // Golden-orange gradient matching the first image
        return const RadialGradient(
          center: Alignment(-0.25, -0.25),
          radius: 0.85,
          colors: [
            Color(0xFFFBBF24), // Highlight
            Color(0xFFE08B35), // Base
            Color(0xFFB45309), // Shadow edge
          ],
          stops: [0.0, 0.6, 1.0],
        );
      case 'great':
        return const RadialGradient(
          center: Alignment(-0.25, -0.25),
          radius: 0.85,
          colors: [
            Color(0xFF4FC3F7),
            Color(0xFF1E88E5),
            Color(0xFF0D47A1),
          ],
          stops: [0.0, 0.6, 1.0],
        );
      default:
        // Default to the golden-orange gradient
        return const RadialGradient(
          center: Alignment(-0.25, -0.25),
          radius: 0.85,
          colors: [
            Color(0xFFFBBF24),
            Color(0xFFE08B35),
            Color(0xFFB45309),
          ],
          stops: [0.0, 0.6, 1.0],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final moodState = context.watch<MoodBloc>().state;

    if (moodState is MoodLoadingState) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: CircularProgressIndicator(color: AppColors.buttonColor),
          ),
        ),
      );
    }

    if (moodState is MoodFailureState) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text(
                  moodState.error,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    context.read<MoodBloc>().add(FetchMoodOptionsEvent());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final dynamicMoods = moodState is MoodSuccessState
        ? moodState.options.feelings.map((f) {
            final label = f.name.toLowerCase() == 'ok'
                ? 'Okay'
                : '${f.name[0].toUpperCase()}${f.name.substring(1)}';
            return {
              "label": label,
              "emoji": _getFeelingEmoji(f.name),
              "color": _getFeelingColor(f.name),
            };
          }).toList()
        : <Map<String, dynamic>>[];

    final dynamicTags = moodState is MoodSuccessState
        ? moodState.options.tags.map((t) {
            final normalizedLabel =
                '${t[0].toUpperCase()}${t.substring(1).toLowerCase()}';
            return {"label": normalizedLabel};
          }).toList()
        : <Map<String, dynamic>>[];

    final selectedMoodLabel = (moodState is MoodSuccessState &&
            _selectedMoodIndex != null &&
            _selectedMoodIndex! < dynamicMoods.length)
        ? dynamicMoods[_selectedMoodIndex!]["label"]
        : (dynamicMoods.isNotEmpty ? dynamicMoods[2]["label"] : 'Okay');
    
    final selectedMoodName = (moodState is MoodSuccessState &&
            _selectedMoodIndex != null &&
            _selectedMoodIndex! < moodState.options.feelings.length)
        ? moodState.options.feelings[_selectedMoodIndex!].name
        : (moodState is MoodSuccessState && moodState.options.feelings.isNotEmpty
            ? moodState.options.feelings[2].name
            : 'ok');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocListener<CheckInBloc, CheckInState>(
          listener: (context, checkinState) {
            if (checkinState is CheckInSuccessState) {
              AppToast.showSuccess(context, checkinState.message);
              Future.delayed(const Duration(milliseconds: 1500), () {
                if (context.mounted) {
                  Navigator.pop(context);
                }
              });
            } else if (checkinState is CheckInFailureState) {
              AppToast.showError(context, checkinState.error);
            }
          },
          child: Column(
            children: [
              // 1. Navigation header (Symmetric design matching reference image)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.close,
                            color: AppColors.textDark,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Mood Check-In',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getFormattedDate(),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MoodHistoryPage(),
                          ),
                        );
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.history,
                            color: AppColors.textDark,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // 2. Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 3D Sphere / Glowing Orb Section
                      Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Soft floating shadow underneath
                            Padding(
                              padding: const EdgeInsets.only(top: 228),
                              child: Container(
                                width: 170,
                                height: 12,
                                decoration: BoxDecoration(
                                  shape: BoxShape.rectangle,
                                  borderRadius: const BorderRadius.all(Radius.elliptical(85, 6)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 14,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Main Orb with radial 3D gradient
                            Container(
                              width: 230,
                              height: 230,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: _getOrbGradient(selectedMoodName),
                              ),
                            ),
                            // Semi-transparent glowing white spot highlight inside bottom-right
                            Positioned(
                              bottom: 38,
                              right: 38,
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.35),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.2),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // YOU FEEL Label
                      Center(
                        child: Column(
                          children: [
                            Text(
                              'YOU FEEL',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.grey.shade500,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              selectedMoodLabel,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Mood Selection Card Box
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.01),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(dynamicMoods.length, (index) {
                            final mood = dynamicMoods[index];
                            final isSelected = _selectedMoodIndex == index;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedMoodIndex = index;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected ? AppColors.primary : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      mood["emoji"],
                                      color: isSelected ? AppColors.primary : Colors.grey.shade500,
                                      size: 28,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      mood["label"],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                        color: isSelected ? AppColors.primary : Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // WHAT'S GOING ON Section (Tags)
                      Text(
                        'WHAT\'S GOING ON',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.grey.shade500,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: dynamicTags.map((tag) {
                          final isSelected = _selectedTags.contains(tag["label"]);
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  _selectedTags.remove(tag["label"]);
                                } else {
                                  _selectedTags.add(tag["label"]);
                                }
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF332E2B) : Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: isSelected ? Colors.transparent : Colors.grey.shade300,
                                  width: 1,
                                ),
                                boxShadow: [
                                  if (!isSelected)
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.01),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                ],
                              ),
                              child: Text(
                                tag["label"],
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? Colors.white : const Color(0xFF332E2B),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 28),

                      // ONE LINE, IF IT HELPS Section (Note field)
                      Text(
                        'ONE LINE, IF IT HELPS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.grey.shade500,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        color: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: TextField(
                            controller: _noteController,
                            maxLines: 3,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                              height: 1.4,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Walk before work helped — the heaviness lifted by 9.',
                              hintStyle: TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.w400,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Shared with doctor toggle
                      Card(
                        color: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(
                                  Icons.shortcut_outlined,
                                  color: Colors.grey,
                                  size: 22,
                                ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      'Shared with Dr. Mehta',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Default for mood • change in Settings',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch.adaptive(
                                value: _sharedWithDoctor,
                                activeColor: AppColors.buttonColor,
                                onChanged: (val) {
                                  setState(() {
                                    _sharedWithDoctor = val;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),

              // Bottom Save Button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                child: BlocBuilder<CheckInBloc, CheckInState>(
                  builder: (context, checkinState) {
                    final isLoading = checkinState is CheckInLoadingState;
                    return ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              if (moodState is MoodSuccessState) {
                                final selectedFeeling = moodState
                                    .options
                                    .feelings[_selectedMoodIndex ?? 2]
                                    .name;
                                context.read<CheckInBloc>().add(
                                  SubmitCheckInEvent(
                                    feeling: selectedFeeling,
                                    note: _noteController.text,
                                    tags: _selectedTags.toList(),
                                    shared: _sharedWithDoctor,
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Save',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
