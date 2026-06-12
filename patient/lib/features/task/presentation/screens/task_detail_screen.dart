import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../data/models/task_model.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../widgets/breathing_animation_widget.dart';
import '../widgets/exercise_timer_widget.dart';
import '../widgets/journaling_widget.dart';

class TaskDetailScreen extends StatelessWidget {
  final TaskModel task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textDark),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          task.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Task Type metadata label
            Container(
              color: Colors.white,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: [
                  _getTypeBadge(task.type),
                  const SizedBox(width: 12),
                  const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textLight),
                  const SizedBox(width: 4),
                  Text(
                    task.duration,
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                  const Spacer(),
                  const Icon(Icons.repeat_rounded, size: 16, color: AppColors.textLight),
                  const SizedBox(width: 4),
                  Text(
                    task.frequency,
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            
            // Thin divider beneath headers
            Container(height: 1, color: Colors.grey.shade100),
            
            // Sub-container displaying task body animation or checklist
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: _buildTaskInteractiveWidget(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskInteractiveWidget(BuildContext context) {
    final bool alreadyCompleted = task.status == 'completed' || task.currentStatus == 'completed';

    if (alreadyCompleted) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 80,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Task Completed!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'You have already finished this task today. Keep up the excellent work!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 40),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text('Back to Tasks'),
              ),
            ],
          ),
        ),
      );
    }

    // Task Type Specific Animations/Interactions
    switch (task.type.toLowerCase()) {
      case 'meditation':
        return BreathingAnimationWidget(
          onComplete: () => _markTaskCompleted(context),
        );
      case 'journaling':
        return SizedBox(
          height: 500, // Capped height for scroll container
          child: JournalingWidget(
            steps: task.steps,
            onComplete: () => _markTaskCompleted(context),
          ),
        );
      case 'exercise':
        return ExerciseTimerWidget(
          durationText: task.duration,
          onComplete: () => _markTaskCompleted(context),
        );
      default:
        // Fallback step-by-step checklist
        return _buildChecklistFallback(context);
    }
  }

  Widget _buildChecklistFallback(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Instructions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: task.steps.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        task.steps[index],
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textDark,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () => _markTaskCompleted(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonColor,
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(27),
              ),
            ),
            child: const Text(
              'Complete Task',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _markTaskCompleted(BuildContext context) {
    context.read<TaskBloc>().add(CompleteTaskEvent(task.id));
    AppToast.showSuccess(context, 'Successfully completed task: "${task.title}"!');
    Navigator.of(context).pop();
  }

  Widget _getTypeBadge(String type) {
    Color bg = Colors.grey.shade100;
    Color fg = Colors.grey.shade700;
    IconData icon = Icons.task_rounded;

    switch (type.toLowerCase()) {
      case 'meditation':
        bg = const Color(0xFFE3F2FD);
        fg = const Color(0xFF1E88E5);
        icon = Icons.spa_rounded;
        break;
      case 'journaling':
        bg = const Color(0xFFEDE7F6);
        fg = const Color(0xFF5E35B1);
        icon = Icons.menu_book_rounded;
        break;
      case 'exercise':
        bg = const Color(0xFFFFF3E0);
        fg = const Color(0xFFFB8C00);
        icon = Icons.directions_run_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            type.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: fg,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
