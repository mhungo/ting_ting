import '../../settings/models/user_profile_model.dart';

class CheckinConfigResponse {
  final String id;
  final List<UserProfileModel> guardians;
  final Map<String, dynamic> schedule;
  final int alertFrequencyMins;
  final int graceMinutes;
  final String alertMessage;
  final bool isActive;
  final int currentStreak;
  final int longestStreak;

  CheckinConfigResponse({
    required this.id,
    required this.guardians,
    required this.schedule,
    required this.alertFrequencyMins,
    required this.graceMinutes,
    required this.alertMessage,
    required this.isActive,
    required this.currentStreak,
    required this.longestStreak,
  });

  factory CheckinConfigResponse.fromJson(Map<String, dynamic> json) {
    return CheckinConfigResponse(
      id: json['id'] ?? '',
      guardians: (json['guardians'] as List?)
              ?.map((e) => UserProfileModel.fromJson(e))
              .toList() ??
          [],
      schedule: json['schedule'] ?? {},
      alertFrequencyMins: json['alert_frequency_mins'] ?? 30,
      graceMinutes: json['grace_minutes'] ?? 30,
      alertMessage: json['alert_message'] ?? '',
      isActive: json['is_active'] ?? false,
      currentStreak: json['current_streak'] ?? 0,
      longestStreak: json['longest_streak'] ?? 0,
    );
  }
}

class CheckinConfigRequest {
  final List<String> guardianIds;
  final Map<String, String> schedule;
  final int alertFrequencyMins;
  final int graceMinutes;
  final String alertMessage;
  final bool isActive;

  CheckinConfigRequest({
    required this.guardianIds,
    required this.schedule,
    required this.alertFrequencyMins,
    required this.graceMinutes,
    required this.alertMessage,
    required this.isActive,
  });

  Map<String, dynamic> toJson() {
    return {
      'guardian_ids': guardianIds,
      'schedule': schedule,
      'alert_frequency_mins': alertFrequencyMins,
      'grace_minutes': graceMinutes,
      'alert_message': alertMessage,
      'is_active': isActive,
    };
  }
}

class CheckinLogResponse {
  final String id;
  final DateTime checkinTime;
  final bool isOnTime;
  final String date;

  CheckinLogResponse({
    required this.id,
    required this.checkinTime,
    required this.isOnTime,
    required this.date,
  });

  factory CheckinLogResponse.fromJson(Map<String, dynamic> json) {
    return CheckinLogResponse(
      id: json['id'] ?? '',
      checkinTime: DateTime.parse(json['checkin_time']),
      isOnTime: json['is_on_time'] ?? true,
      date: json['date'] ?? '',
    );
  }
}

class CheckinHistoryResponse {
  final List<CheckinLogResponse> logs;
  final int totalCount;
  final int page;
  final int pageSize;

  CheckinHistoryResponse({
    required this.logs,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  factory CheckinHistoryResponse.fromJson(Map<String, dynamic> json) {
    return CheckinHistoryResponse(
      logs: (json['logs'] as List?)
              ?.map((e) => CheckinLogResponse.fromJson(e))
              .toList() ??
          [],
      totalCount: json['total_count'] ?? 0,
      page: json['page'] ?? 1,
      pageSize: json['page_size'] ?? 20,
    );
  }
}

class StreakResponse {
  final int currentStreak;
  final int longestStreak;
  final String lastCheckinDate;
  final int totalCheckins;

  StreakResponse({
    required this.currentStreak,
    required this.longestStreak,
    required this.lastCheckinDate,
    required this.totalCheckins,
  });

  factory StreakResponse.fromJson(Map<String, dynamic> json) {
    return StreakResponse(
      currentStreak: json['current_streak'] ?? 0,
      longestStreak: json['longest_streak'] ?? 0,
      lastCheckinDate: json['last_checkin_date'] ?? '',
      totalCheckins: json['total_checkins'] ?? 0,
    );
  }
}

class GuardianHistoryResponse {
  final UserProfileModel user;
  final List<CheckinLogResponse> logs;

  GuardianHistoryResponse({
    required this.user,
    required this.logs,
  });

  factory GuardianHistoryResponse.fromJson(Map<String, dynamic> json) {
    return GuardianHistoryResponse(
      user: UserProfileModel.fromJson(json['user'] ?? {}),
      logs: (json['logs'] as List?)
              ?.map((e) => CheckinLogResponse.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class CheckinPeriodResponse {
  final String id;
  final String startDate;
  final String endDate;
  final int totalDays;
  final int streakCount;
  final List<CheckinLogResponse> logs;

  CheckinPeriodResponse({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.streakCount,
    required this.logs,
  });

  factory CheckinPeriodResponse.fromJson(Map<String, dynamic> json) {
    return CheckinPeriodResponse(
      id: json['id'] ?? '',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      totalDays: json['total_days'] ?? 0,
      streakCount: json['streak_count'] ?? 0,
      logs: (json['logs'] as List?)
              ?.map((e) => CheckinLogResponse.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class GroupedHistoryResponse {
  final CheckinPeriodResponse? currentPeriod;
  final List<CheckinPeriodResponse> pastPeriods;

  GroupedHistoryResponse({
    this.currentPeriod,
    required this.pastPeriods,
  });

  factory GroupedHistoryResponse.fromJson(Map<String, dynamic> json) {
    return GroupedHistoryResponse(
      currentPeriod: json['current_period'] != null
          ? CheckinPeriodResponse.fromJson(json['current_period'])
          : null,
      pastPeriods: (json['past_periods'] as List?)
              ?.map((e) => CheckinPeriodResponse.fromJson(e))
              .toList() ??
          [],
    );
  }
}
