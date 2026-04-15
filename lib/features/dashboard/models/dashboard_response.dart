class DashboardUser {
  final String id;
  final String firstName;
  final String avatarUrl;

  DashboardUser({
    required this.id,
    required this.firstName,
    required this.avatarUrl,
  });

  factory DashboardUser.fromJson(Map<String, dynamic> json) {
    return DashboardUser(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      avatarUrl: json['avatarUrl'] ?? '',
    );
  }
}

class DashboardStatus {
  final bool isSafe;
  final bool isCheckedInToday;
  final DateTime? lastCheckinAt;
  final DateTime? nextCheckinDeadline;
  final int streakDays;

  DashboardStatus({
    required this.isSafe,
    required this.isCheckedInToday,
    this.lastCheckinAt,
    this.nextCheckinDeadline,
    required this.streakDays,
  });

  factory DashboardStatus.fromJson(Map<String, dynamic> json) {
    return DashboardStatus(
      isSafe: json['isSafe'] ?? false,
      isCheckedInToday: json['isCheckedInToday'] ?? false,
      lastCheckinAt: json['lastCheckinAt'] != null
          ? DateTime.parse(json['lastCheckinAt'])
          : null,
      nextCheckinDeadline: json['nextCheckinDeadline'] != null
          ? DateTime.parse(json['nextCheckinDeadline'])
          : null,
      streakDays: json['streakDays'] ?? 0,
    );
  }
}

class DashboardNetwork {
  final int activeFollowersCount;

  DashboardNetwork({required this.activeFollowersCount});

  factory DashboardNetwork.fromJson(Map<String, dynamic> json) {
    return DashboardNetwork(
      activeFollowersCount: json['activeFollowersCount'] ?? 0,
    );
  }
}

class DashboardNotifications {
  final bool hasUnread;

  DashboardNotifications({required this.hasUnread});

  factory DashboardNotifications.fromJson(Map<String, dynamic> json) {
    return DashboardNotifications(
      hasUnread: json['hasUnread'] ?? false,
    );
  }
}

class DashboardResponse {
  final DashboardUser user;
  final DashboardStatus status;
  final DashboardNetwork network;
  final DashboardNotifications notifications;

  DashboardResponse({
    required this.user,
    required this.status,
    required this.network,
    required this.notifications,
  });

  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    return DashboardResponse(
      user: DashboardUser.fromJson(json['user'] ?? {}),
      status: DashboardStatus.fromJson(json['status'] ?? {}),
      network: DashboardNetwork.fromJson(json['network'] ?? {}),
      notifications: DashboardNotifications.fromJson(json['notifications'] ?? {}),
    );
  }
}
