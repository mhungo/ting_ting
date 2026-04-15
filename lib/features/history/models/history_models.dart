import '../../auth/models/user_response.dart';

class CheckinLogResponse {
  final String id;
  final DateTime checkinTime;
  final bool isOnTime;
  final String? locationName;
  final String? note;
  final String date;

  CheckinLogResponse({
    required this.id,
    required this.checkinTime,
    required this.isOnTime,
    this.locationName,
    this.note,
    required this.date,
  });

  factory CheckinLogResponse.fromJson(Map<String, dynamic> json) {
    return CheckinLogResponse(
      id: json['id'] ?? '',
      checkinTime: DateTime.parse(json['checkin_time']),
      isOnTime: json['is_on_time'] ?? true,
      locationName: json['location_name'],
      note: json['note'],
      date: json['date'] ?? '',
    );
  }
}

class CheckinPeriodResponse {
  final String? id;
  final String startDate;
  final String endDate;
  final int totalDays;
  final int streakCount;
  final List<CheckinLogResponse> logs;

  CheckinPeriodResponse({
    this.id,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.streakCount,
    required this.logs,
  });

  factory CheckinPeriodResponse.fromJson(Map<String, dynamic> json) {
    return CheckinPeriodResponse(
      id: json['id'],
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      totalDays: json['total_days'] ?? 0,
      streakCount: json['streak_count'] ?? 0,
      logs: (json['logs'] as List<dynamic>?)
              ?.map((l) => CheckinLogResponse.fromJson(l))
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
      pastPeriods: (json['past_periods'] as List<dynamic>?)
              ?.map((p) => CheckinPeriodResponse.fromJson(p))
              .toList() ??
          [],
    );
  }
}

class GuardianHistoryResponse {
  final UserResponse user;
  final List<CheckinLogResponse> logs;

  GuardianHistoryResponse({
    required this.user,
    required this.logs,
  });

  factory GuardianHistoryResponse.fromJson(Map<String, dynamic> json) {
    return GuardianHistoryResponse(
      user: UserResponse.fromJson(json['user']),
      logs: (json['logs'] as List<dynamic>?)
              ?.map((l) => CheckinLogResponse.fromJson(l))
              .toList() ??
          [],
    );
  }
}
