abstract class HistoryEvent {}

class FetchHistoryEvent extends HistoryEvent {
  final String range;
  final String? tag;

  FetchHistoryEvent({
    required this.range,
    this.tag,
  });
}
