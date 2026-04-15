class UserProfileModel {
  final String id;
  final String username;
  final String email;
  final String name;
  final String avatarUrl;
  final String timezone;
  final DateTime? birthday;
  final String gender;
  final String description;

  UserProfileModel({
    required this.id,
    required this.username,
    required this.email,
    required this.name,
    required this.avatarUrl,
    required this.timezone,
    this.birthday,
    required this.gender,
    required this.description,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
      timezone: json['timezone'] ?? '',
      birthday: json['birthday'] != null ? DateTime.parse(json['birthday']) : null,
      gender: json['gender'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'name': name,
      'avatar_url': avatarUrl,
      'timezone': timezone,
      'birthday': birthday?.toIso8601String(),
      'gender': gender,
      'description': description,
    };
  }
}

class UserUpdateRequest {
  final String name;
  final String avatarUrl;
  final String timezone;
  final DateTime? birthday;
  final String gender;
  final String description;

  UserUpdateRequest({
    required this.name,
    required this.avatarUrl,
    required this.timezone,
    this.birthday,
    required this.gender,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name,
      'avatar_url': avatarUrl,
      'timezone': timezone,
      'gender': gender,
      'description': description,
    };
    if (birthday != null) {
      data['birthday'] = birthday!.toIso8601String();
    }
    return data;
  }
}
