import 'dart:convert';

class SessionRecord {
  const SessionRecord({
    required this.lessonTitle,
    required this.completedAtIso,
    required this.firstTryCount,
    required this.totalItems,
  });

  final String lessonTitle;
  final String completedAtIso;
  final int firstTryCount;
  final int totalItems;

  Map<String, dynamic> toJson() => {
        'lessonTitle': lessonTitle,
        'completedAtIso': completedAtIso,
        'firstTryCount': firstTryCount,
        'totalItems': totalItems,
      };

  factory SessionRecord.fromJson(Map<String, dynamic> json) {
    return SessionRecord(
      lessonTitle: (json['lessonTitle'] as String?) ?? '',
      completedAtIso: (json['completedAtIso'] as String?) ?? '',
      firstTryCount: (json['firstTryCount'] as num?)?.toInt() ?? 0,
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
    );
  }
}

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.ageBand,
    required this.badgeInitial,
    required this.completedLessonIds,
    required this.reviewItemIds,
    required this.masteredStreaks,
    required this.recentSessions,
  });

  final String id;
  final String name;
  final String ageBand;
  final String badgeInitial;
  final List<String> completedLessonIds;
  final List<String> reviewItemIds;
  final Map<String, int> masteredStreaks;
  final List<SessionRecord> recentSessions;

  ChildProfile copyWith({
    String? name,
    String? ageBand,
    String? badgeInitial,
    List<String>? completedLessonIds,
    List<String>? reviewItemIds,
    Map<String, int>? masteredStreaks,
    List<SessionRecord>? recentSessions,
  }) {
    return ChildProfile(
      id: id,
      name: name ?? this.name,
      ageBand: ageBand ?? this.ageBand,
      badgeInitial: badgeInitial ?? this.badgeInitial,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      reviewItemIds: reviewItemIds ?? this.reviewItemIds,
      masteredStreaks: masteredStreaks ?? this.masteredStreaks,
      recentSessions: recentSessions ?? this.recentSessions,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'ageBand': ageBand,
        'badgeInitial': badgeInitial,
        'completedLessonIds': completedLessonIds,
        'reviewItemIds': reviewItemIds,
        'masteredStreaks': masteredStreaks,
        'recentSessions': recentSessions.map((s) => s.toJson()).toList(),
      };

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    final rawStreaks = (json['masteredStreaks'] as Map<String, dynamic>?) ?? {};
    final rawSessions = (json['recentSessions'] as List<dynamic>?) ?? const [];
    return ChildProfile(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      ageBand: (json['ageBand'] as String?) ?? '4-5 tahun',
      badgeInitial: (json['badgeInitial'] as String?) ?? 'A',
      completedLessonIds: List<String>.from(
        (json['completedLessonIds'] as List<dynamic>?) ?? const [],
      ),
      reviewItemIds: List<String>.from(
        (json['reviewItemIds'] as List<dynamic>?) ?? const [],
      ),
      masteredStreaks: rawStreaks.map(
        (key, value) => MapEntry(key, (value as num?)?.toInt() ?? 0),
      ),
      recentSessions: rawSessions
          .whereType<Map<String, dynamic>>()
          .map(SessionRecord.fromJson)
          .toList(),
    );
  }

  static String encodeList(List<ChildProfile> profiles) {
    return jsonEncode(profiles.map((p) => p.toJson()).toList());
  }

  static List<ChildProfile> decodeList(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! List) {
      throw const FormatException('Format daftar profil tidak sesuai.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(ChildProfile.fromJson)
        .where((p) => p.id.isNotEmpty && p.name.isNotEmpty)
        .toList();
  }
}
