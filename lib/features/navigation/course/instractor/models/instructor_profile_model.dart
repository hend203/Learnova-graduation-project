class InstructorReleaseItem {
  final int id;
  final String title;
  final String thumbnail;
  final String categoryName;
  final double averageRating;
  final String? duration;

  InstructorReleaseItem({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.categoryName,
    required this.averageRating,
    this.duration,
  });

  factory InstructorReleaseItem.fromJson(Map<String, dynamic> json) {
    return InstructorReleaseItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      categoryName: json['category_name'] ?? '',
      averageRating: (json['average_rating'] ?? 0).toDouble(),
      duration: json['duration'],
    );
  }
}

class SimilarInstructorItem {
  final int id;
  final String name;
  final String image;
  final String role;

  SimilarInstructorItem({
    required this.id,
    required this.name,
    required this.image,
    required this.role,
  });

  factory SimilarInstructorItem.fromJson(Map<String, dynamic> json) {
    return SimilarInstructorItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      role: json['role'] ?? 'Instructor',
    );
  }
}

class InstructorProfileModel {
  final int id;
  final String name;
  final String image;
  final String monthlyStudents;
  final int followersCount;
  final bool isFollowed;
  final List<InstructorReleaseItem> popularCourses;
  final List<InstructorReleaseItem> latestCourses;
  final List<SimilarInstructorItem> similarInstructors;

  InstructorProfileModel({
    required this.id,
    required this.name,
    required this.image,
    required this.monthlyStudents,
    required this.followersCount,
    required this.isFollowed,
    required this.popularCourses,
    required this.latestCourses,
    required this.similarInstructors,
  });

  factory InstructorProfileModel.fromJson(Map<String, dynamic> json) {
    final instructorJson = json['instructor'] as Map<String, dynamic>? ?? {};

    return InstructorProfileModel(
      id: instructorJson['id'] ?? 0,
      name: instructorJson['name'] ?? '',
      image: instructorJson['image'] ?? '',
      monthlyStudents: instructorJson['monthly_students']?.toString() ?? '0',
      followersCount: instructorJson['followers_count'] ?? 0,
      isFollowed: instructorJson['is_followed'] ?? false,
      popularCourses: (json['popular_courses'] as List? ?? [])
          .map((e) => InstructorReleaseItem.fromJson(e))
          .toList(),
      latestCourses: (json['latest_courses'] as List? ?? [])
          .map((e) => InstructorReleaseItem.fromJson(e))
          .toList(),
      similarInstructors: (json['similar_instructors'] as List? ?? [])
          .map((e) => SimilarInstructorItem.fromJson(e))
          .toList(),
    );
  }

  InstructorProfileModel copyWith({bool? isFollowed, int? followersCount}) {
    return InstructorProfileModel(
      id: id,
      name: name,
      image: image,
      monthlyStudents: monthlyStudents,
      followersCount: followersCount ?? this.followersCount,
      isFollowed: isFollowed ?? this.isFollowed,
      popularCourses: popularCourses,
      latestCourses: latestCourses,
      similarInstructors: similarInstructors,
    );
  }
}
