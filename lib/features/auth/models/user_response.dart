class UserResponse {
  final String id;
  final String name;
  final String? avatarUrl;

  UserResponse({
    required this.id,
    required this.name,
    this.avatarUrl,
  });

  factory UserResponse.fromJson(Map<String, dynamic> json) {
    return UserResponse(
      id: json['id'] ?? '',
      name: json['name'] ?? json['firstName'] ?? 'Người dùng',
      avatarUrl: json['avatarUrl'],
    );
  }
}
