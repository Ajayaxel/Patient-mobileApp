abstract class SessionState {}

class SessionInitialState extends SessionState {}

class SessionLoadingState extends SessionState {}

class SessionSuccessState extends SessionState {
  final SessionModel? session;

  SessionSuccessState(this.session);
}

class SessionFailureState extends SessionState {
  final String error;

  SessionFailureState(this.error);
}

class SessionModel {
  final String id;
  final String bookingDate;
  final String bookingTime;
  final String status;
  final String sessionType;
  final String consultationType;
  final String? meetingLink;
  final String doctorName;
  final String? doctorAvatar;

  SessionModel({
    required this.id,
    required this.bookingDate,
    required this.bookingTime,
    required this.status,
    required this.sessionType,
    required this.consultationType,
    this.meetingLink,
    required this.doctorName,
    this.doctorAvatar,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json['id']?.toString() ?? '',
      bookingDate: json['booking_date']?.toString() ?? '',
      bookingTime: json['booking_time']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      sessionType: json['session_type']?.toString() ?? '',
      consultationType: json['consultation_type']?.toString() ?? '',
      meetingLink: json['meeting_link']?.toString(),
      doctorName: json['doctor_name']?.toString() ?? '',
      doctorAvatar: json['doctor_avatar']?.toString(),
    );
  }
}
