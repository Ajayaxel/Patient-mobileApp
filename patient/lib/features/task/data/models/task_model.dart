class TherapyPlanModel {
  final String id;
  final String name;
  final int durationDays;
  final List<String> goals;
  final String priority;
  final String status;
  final DateTime startedAt;
  final String? doctorNotes;
  final String therapyDetailId;
  final List<TaskModel> tasks;

  TherapyPlanModel({
    required this.id,
    required this.name,
    required this.durationDays,
    required this.goals,
    required this.priority,
    required this.status,
    required this.startedAt,
    this.doctorNotes,
    required this.therapyDetailId,
    required this.tasks,
  });

  factory TherapyPlanModel.fromJson(Map<String, dynamic> json) {
    return TherapyPlanModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      durationDays: json['duration_days'] as int? ?? 0,
      goals: (json['goals'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      priority: json['priority'] as String? ?? '',
      status: json['status'] as String? ?? '',
      startedAt: json['started_at'] != null ? DateTime.parse(json['started_at'] as String) : DateTime.now(),
      doctorNotes: json['doctor_notes'] as String?,
      therapyDetailId: json['therapy_detail_id'] as String? ?? '',
      tasks: (json['tasks'] as List<dynamic>?)
              ?.map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'duration_days': durationDays,
      'goals': goals,
      'priority': priority,
      'status': status,
      'started_at': startedAt.toIso8601String(),
      'doctor_notes': doctorNotes,
      'therapy_detail_id': therapyDetailId,
      'tasks': tasks.map((e) => e.toJson()).toList(),
    };
  }

  TherapyPlanModel copyWith({
    String? id,
    String? name,
    int? durationDays,
    List<String>? goals,
    String? priority,
    String? status,
    DateTime? startedAt,
    String? doctorNotes,
    String? therapyDetailId,
    List<TaskModel>? tasks,
  }) {
    return TherapyPlanModel(
      id: id ?? this.id,
      name: name ?? this.name,
      durationDays: durationDays ?? this.durationDays,
      goals: goals ?? this.goals,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      doctorNotes: doctorNotes ?? this.doctorNotes,
      therapyDetailId: therapyDetailId ?? this.therapyDetailId,
      tasks: tasks ?? this.tasks,
    );
  }
}

class TaskModel {
  final String id;
  final String title;
  final String type;
  final String duration;
  final String frequency;
  final List<String> steps;
  final Map<String, dynamic> options;
  final String planId;
  final String therapyDetailId;
  final DateTime? completedAt;
  final String status;
  final String currentStatus;

  TaskModel({
    required this.id,
    required this.title,
    required this.type,
    required this.duration,
    required this.frequency,
    required this.steps,
    required this.options,
    required this.planId,
    required this.therapyDetailId,
    this.completedAt,
    required this.status,
    required this.currentStatus,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? '',
      duration: json['duration'] as String? ?? '',
      frequency: json['frequency'] as String? ?? '',
      steps: (json['steps'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      options: json['options'] is Map ? (json['options'] as Map).cast<String, dynamic>() : {},
      planId: json['plan_id'] as String? ?? '',
      therapyDetailId: json['therapy_detail_id'] as String? ?? '',
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at'] as String) : null,
      status: json['status'] as String? ?? 'pending',
      currentStatus: json['current_status'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'duration': duration,
      'frequency': frequency,
      'steps': steps,
      'options': options,
      'plan_id': planId,
      'therapy_detail_id': therapyDetailId,
      'completed_at': completedAt?.toIso8601String(),
      'status': status,
      'current_status': currentStatus,
    };
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? type,
    String? duration,
    String? frequency,
    List<String>? steps,
    Map<String, dynamic>? options,
    String? planId,
    String? therapyDetailId,
    DateTime? completedAt,
    String? status,
    String? currentStatus,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      frequency: frequency ?? this.frequency,
      steps: steps ?? this.steps,
      options: options ?? this.options,
      planId: planId ?? this.planId,
      therapyDetailId: therapyDetailId ?? this.therapyDetailId,
      completedAt: completedAt ?? this.completedAt,
      status: status ?? this.status,
      currentStatus: currentStatus ?? this.currentStatus,
    );
  }
}
