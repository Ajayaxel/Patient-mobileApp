abstract class CheckInEvent {}

class SubmitCheckInEvent extends CheckInEvent {
  final String feeling;
  final String note;
  final List<String> tags;
  final bool shared;

  SubmitCheckInEvent({
    required this.feeling,
    required this.note,
    required this.tags,
    required this.shared,
  });
}
