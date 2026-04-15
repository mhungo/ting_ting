import '../../settings/models/user_profile_model.dart';

class FriendResponse {
  final String id;
  final UserProfileModel user;
  final String status;
  final bool checkedInToday;
  final DateTime createdAt;

  FriendResponse({
    required this.id,
    required this.user,
    required this.status,
    required this.checkedInToday,
    required this.createdAt,
  });

  factory FriendResponse.fromJson(Map<String, dynamic> json) {
    return FriendResponse(
      id: json['id'] ?? '',
      user: UserProfileModel.fromJson(json['user'] ?? {}),
      status: json['status'] ?? 'unknown',
      checkedInToday: json['checked_in_today'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class PendingInviteResponse {
  final String id;
  final UserProfileModel from;
  final DateTime createdAt;

  PendingInviteResponse({
    required this.id,
    required this.from,
    required this.createdAt,
  });

  factory PendingInviteResponse.fromJson(Map<String, dynamic> json) {
    return PendingInviteResponse(
      id: json['id'] ?? '',
      from: UserProfileModel.fromJson(json['from'] ?? {}),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class SentInviteResponse {
  final String id;
  final UserProfileModel to;
  final DateTime createdAt;

  SentInviteResponse({
    required this.id,
    required this.to,
    required this.createdAt,
  });

  factory SentInviteResponse.fromJson(Map<String, dynamic> json) {
    return SentInviteResponse(
      id: json['id'] ?? '',
      to: UserProfileModel.fromJson(json['to'] ?? {}),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class FriendsListResponse {
  final List<FriendResponse> friends;
  final List<PendingInviteResponse> pendingInvites;
  final List<SentInviteResponse> sentInvites;

  FriendsListResponse({
    required this.friends,
    required this.pendingInvites,
    required this.sentInvites,
  });

  factory FriendsListResponse.fromJson(Map<String, dynamic> json) {
    return FriendsListResponse(
      friends: (json['friends'] as List?)
              ?.map((e) => FriendResponse.fromJson(e))
              .toList() ??
          [],
      pendingInvites: (json['pending_invites'] as List?)
              ?.map((e) => PendingInviteResponse.fromJson(e))
              .toList() ??
          [],
      sentInvites: (json['sent_invites'] as List?)
              ?.map((e) => SentInviteResponse.fromJson(e))
              .toList() ??
          [],
    );
  }
}
