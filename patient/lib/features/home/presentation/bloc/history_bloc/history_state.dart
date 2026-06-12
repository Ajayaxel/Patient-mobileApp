class HistoryEntry {
  final String id;
  final String feeling;
  final String note;
  final List<String> tags;
  final bool shared;
  final String date;
  final String timestamp;
  final String formattedDay;
  final String formattedTime;

  HistoryEntry({
    required this.id,
    required this.feeling,
    required this.note,
    required this.tags,
    required this.shared,
    required this.date,
    required this.timestamp,
    required this.formattedDay,
    required this.formattedTime,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    final tagsList = json['tags'] as List? ?? [];
    return HistoryEntry(
      id: json['id']?.toString() ?? '',
      feeling: json['feeling']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
      tags: tagsList.map((t) => t.toString()).toList(),
      shared: json['shared'] as bool? ?? false,
      date: json['date']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
      formattedDay: json['formatted_day']?.toString() ?? '',
      formattedTime: json['formatted_time']?.toString() ?? '',
    );
  }
}

class HistoryModel {
  final String range;
  final int totalEntries;
  final List<String> availableTags;
  final List<HistoryEntry> entries;

  HistoryModel({
    required this.range,
    required this.totalEntries,
    required this.availableTags,
    required this.entries,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    final availableTagsList = json['available_tags'] as List? ?? [];
    final entriesList = json['entries'] as List? ?? [];

    return HistoryModel(
      range: json['range']?.toString() ?? '',
      totalEntries: json['total_entries'] as int? ?? 0,
      availableTags: availableTagsList.map((t) => t.toString()).toList(),
      entries: entriesList
          .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

abstract class HistoryState {}

class HistoryInitialState extends HistoryState {}

class HistoryLoadingState extends HistoryState {}

class HistorySuccessState extends HistoryState {
  final HistoryModel history;

  HistorySuccessState(this.history);
}

class HistoryFailureState extends HistoryState {
  final String error;

  HistoryFailureState(this.error);
}
