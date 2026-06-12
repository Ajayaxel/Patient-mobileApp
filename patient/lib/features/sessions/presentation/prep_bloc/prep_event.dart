abstract class PrepEvent {}

class FetchPrepQuestionsEvent extends PrepEvent {}

class SubmitPrepAnswersEvent extends PrepEvent {
  final String bookingId;
  final String moodValue;
  final String mindText;
  final List<String> topicsToDiscuss;
  final bool sharedWithDoctor;

  SubmitPrepAnswersEvent({
    required this.bookingId,
    required this.moodValue,
    required this.mindText,
    required this.topicsToDiscuss,
    required this.sharedWithDoctor,
  });
}
