abstract class ProfileState {}

class ProfileInitialState extends ProfileState {}

class ProfileLoadingState extends ProfileState {}

class ProfileSuccessState extends ProfileState {
  final ProfileModel profile;

  ProfileSuccessState(this.profile);
}

class ProfileFailureState extends ProfileState {
  final String error;

  ProfileFailureState(this.error);
}

class ProfileModel {
  final String id;
  final String name;
  final String firstName;
  final String lastName;
  final String mobile;
  final String email;
  final String gender;
  final bool sosEnabled;
  final String organizationName;

  ProfileModel({
    required this.id,
    required this.name,
    required this.firstName,
    required this.lastName,
    required this.mobile,
    required this.email,
    required this.gender,
    required this.sosEnabled,
    required this.organizationName,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      sosEnabled: json['sos_enabled'] as bool? ?? false,
      organizationName: json['organization_name']?.toString() ?? '',
    );
  }
}
