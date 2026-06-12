import 'package:flutter_test/flutter_test.dart';
import 'package:patient/features/task/data/models/task_model.dart';

void main() {
  group('Task and Therapy Plan Model Tests', () {
    test('JSON parsing matches model structure correctly', () {
      final json = {
        "id": "c7214aa2-1791-4a3e-ae65-63e19229edf3",
        "name": "Anxiety Recovery – Level 1Test",
        "duration_days": 14,
        "goals": [
          "Reduce anxiety",
          "Improve sleep"
        ],
        "priority": "High",
        "status": "active",
        "started_at": "2026-06-06T15:37:51.083Z",
        "doctor_notes": "Take it slow",
        "therapy_detail_id": "a15973b8-ba8e-4af0-a02a-cdb03623f070",
        "tasks": [
          {
            "id": "99552e16-a937-499f-acde-d50eac5e6fdc",
            "title": "Box Breathing",
            "type": "meditation",
            "duration": "5 min",
            "frequency": "Morning",
            "steps": ["Inhale 4s", "Hold 4s"],
            "options": {},
            "plan_id": "c7214aa2-1791-4a3e-ae65-63e19229edf3",
            "therapy_detail_id": "a15973b8-ba8e-4af0-a02a-cdb03623f070",
            "completed_at": null,
            "status": "pending",
            "current_status": "pending"
          }
        ]
      };

      final plan = TherapyPlanModel.fromJson(json);

      expect(plan.id, "c7214aa2-1791-4a3e-ae65-63e19229edf3");
      expect(plan.name, "Anxiety Recovery – Level 1Test");
      expect(plan.durationDays, 14);
      expect(plan.goals, containsAll(["Reduce anxiety", "Improve sleep"]));
      expect(plan.priority, "High");
      expect(plan.status, "active");
      expect(plan.doctorNotes, "Take it slow");
      expect(plan.tasks.length, 1);

      final task = plan.tasks.first;
      expect(task.id, "99552e16-a937-499f-acde-d50eac5e6fdc");
      expect(task.title, "Box Breathing");
      expect(task.type, "meditation");
      expect(task.duration, "5 min");
      expect(task.steps.length, 2);
      expect(task.status, "pending");
    });

    test('copyWith updates task status successfully', () {
      final task = TaskModel(
        id: "1",
        title: "Test Task",
        type: "meditation",
        duration: "5m",
        frequency: "Daily",
        steps: ["Step 1"],
        options: {},
        planId: "p1",
        therapyDetailId: "t1",
        status: "pending",
        currentStatus: "pending",
      );

      final completedTask = task.copyWith(
        status: "completed",
        currentStatus: "completed",
        completedAt: DateTime(2026, 6, 11),
      );

      expect(completedTask.status, "completed");
      expect(completedTask.currentStatus, "completed");
      expect(completedTask.completedAt, DateTime(2026, 6, 11));
      expect(completedTask.title, "Test Task"); // unchanged field
    });
  });
}
