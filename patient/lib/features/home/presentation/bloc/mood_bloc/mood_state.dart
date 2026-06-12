abstract class MoodState {}

class MoodInitialState extends MoodState {}

class MoodLoadingState extends MoodState {}

class MoodSuccessState extends MoodState {
  final MoodOptionsModel options;

  MoodSuccessState(this.options);
}

class MoodFailureState extends MoodState {
  final String error;

  MoodFailureState(this.error);
}

class FeelingModel {
  final String name;
  final int rating;

  FeelingModel({
    required this.name,
    required this.rating,
  });

  factory FeelingModel.fromJson(Map<String, dynamic> json) {
    return FeelingModel(
      name: json['name']?.toString() ?? '',
      rating: json['rating'] as int? ?? 1,
    );
  }
}

class MoodOptionsModel {
  final List<FeelingModel> feelings;
  final List<String> tags;

  MoodOptionsModel({
    required this.feelings,
    required this.tags,
  });

  factory MoodOptionsModel.fromJson(Map<String, dynamic> json) {
    final feelingsList = json['feelings'] as List? ?? [];
    final tagsList = json['tags'] as List? ?? [];

    return MoodOptionsModel(
      feelings: feelingsList
          .map((f) => FeelingModel.fromJson(f as Map<String, dynamic>))
          .toList(),
      tags: tagsList.map((t) => t.toString()).toList(),
    );
  }
}
