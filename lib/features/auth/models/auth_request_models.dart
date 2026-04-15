class EmailLoginRequest {
  final String email;
  final String password;

  EmailLoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

class EmailRegisterRequest {
  final String email;
  final String password;
  final String username;
  final String name;

  EmailRegisterRequest({
    required this.email,
    required this.password,
    required this.username,
    required this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'username': username,
      'name': name,
    };
  }
}

class SocialLoginRequest {
  final String provider;
  final String accessToken;
  final String? username; // Only needed for registration

  SocialLoginRequest({
    required this.provider,
    required this.accessToken,
    this.username,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'provider': provider,
      'access_token': accessToken,
    };
    if (username != null) {
      data['username'] = username;
    }
    return data;
  }
}

class RefreshTokenRequest {
  final String refreshToken;

  RefreshTokenRequest({required this.refreshToken});

  Map<String, dynamic> toJson() {
    return {
      'refresh_token': refreshToken,
    };
  }
}

class AuthTokens {
  final String accessToken;
  final String refreshToken;

  AuthTokens({required this.accessToken, required this.refreshToken});

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
    );
  }
}
