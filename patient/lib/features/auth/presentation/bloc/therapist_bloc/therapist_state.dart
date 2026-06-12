class DoctorModel {
  final String firstName;
  final String lastName;
  final String name;
  final String speciality;
  final String department;
  final String consultingDays;
  final String qualifications;
  final String? profilePhotoUrl;
  final String? bio;

  DoctorModel({
    required this.firstName,
    required this.lastName,
    required this.name,
    required this.speciality,
    required this.department,
    required this.consultingDays,
    required this.qualifications,
    this.profilePhotoUrl,
    this.bio,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      name: json['name'] as String? ?? '',
      speciality: json['speciality'] as String? ?? 'Specialist',
      department: json['department'] as String? ?? '',
      consultingDays: json['consulting_days'] as String? ?? '',
      qualifications: json['qualifications'] as String? ?? '',
      profilePhotoUrl: json['profile_photo_url'] as String?,
      bio: json['bio'] as String?,
    );
  }
}

abstract class TherapistState {}

class TherapistInitialState extends TherapistState {}

class TherapistLoadingState extends TherapistState {}

class TherapistSuccessState extends TherapistState {
  final DoctorModel doctor;

  TherapistSuccessState({required this.doctor});
}

class TherapistFailureState extends TherapistState {
  final String error;

  TherapistFailureState({required this.error});
}
