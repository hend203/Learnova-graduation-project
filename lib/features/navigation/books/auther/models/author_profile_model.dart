// lib/features/navigation/author/models/author_profile_model.dart

class AuthorReleaseItem {
  final int id;
  final String title;
  final String coverImage;
  final String categoryName;
  final String authorName;
  final double averageRating;
  final String? duration;
  final String? pdf;

  AuthorReleaseItem({
    required this.id,
    required this.title,
    required this.coverImage,
    required this.categoryName,
    required this.authorName,
    required this.averageRating,
    this.duration,
    this.pdf,
  });

  factory AuthorReleaseItem.fromJson(Map<String, dynamic> json) {
    return AuthorReleaseItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      coverImage: json['cover_image'] ?? '',
      categoryName: json['category_name'] ?? '',
      authorName: json['author_name'] ?? '',
      averageRating: (json['average_rating'] ?? 0).toDouble(),
      duration: json['duration'],
      pdf: json['pdf'],
    );
  }
}

class SimilarAuthorItem {
  final int id;
  final String name;
  final String image;
  final String role; // "Narator" أو "Penulis"

  SimilarAuthorItem({
    required this.id,
    required this.name,
    required this.image,
    required this.role,
  });

  factory SimilarAuthorItem.fromJson(Map<String, dynamic> json) {
    return SimilarAuthorItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      role: json['role'] ?? '',
    );
  }
}

class AuthorProfileModel {
  final int id;
  final String name;
  final String image;
  final String monthlyListeners; // 👈 جايه كـ String جاهزة (number_format)
  final int followersCount;
  final bool isFollowed;
  final List<AuthorReleaseItem> popularReleases;
  final List<AuthorReleaseItem> latestReleases;
  final List<SimilarAuthorItem> similarArtists;

  AuthorProfileModel({
    required this.id,
    required this.name,
    required this.image,
    required this.monthlyListeners,
    required this.followersCount,
    required this.isFollowed,
    required this.popularReleases,
    required this.latestReleases,
    required this.similarArtists,
  });

  factory AuthorProfileModel.fromJson(Map<String, dynamic> json) {
    final authorJson = json['author'] as Map<String, dynamic>? ?? {};

    return AuthorProfileModel(
      id: authorJson['id'] ?? 0,
      name: authorJson['name'] ?? '',
      image: authorJson['image'] ?? '',
      monthlyListeners: authorJson['monthly_listeners']?.toString() ?? '0',
      followersCount: authorJson['followers_count'] ?? 0,
      isFollowed: authorJson['is_followed'] ?? false,
      popularReleases: (json['popular_releases'] as List? ?? [])
          .map((e) => AuthorReleaseItem.fromJson(e))
          .toList(),
      latestReleases: (json['latest_releases'] as List? ?? [])
          .map((e) => AuthorReleaseItem.fromJson(e))
          .toList(),
      similarArtists: (json['similar_artists'] as List? ?? [])
          .map((e) => SimilarAuthorItem.fromJson(e))
          .toList(),
    );
  }

  AuthorProfileModel copyWith({bool? isFollowed, int? followersCount}) {
    return AuthorProfileModel(
      id: id,
      name: name,
      image: image,
      monthlyListeners: monthlyListeners,
      followersCount: followersCount ?? this.followersCount,
      isFollowed: isFollowed ?? this.isFollowed,
      popularReleases: popularReleases,
      latestReleases: latestReleases,
      similarArtists: similarArtists,
    );
  }
}
