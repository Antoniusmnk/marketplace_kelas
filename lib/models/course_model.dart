class CourseReview {
  final String userName;
  final double rating;
  final String comment;

  const CourseReview({
    required this.userName,
    required this.rating,
    required this.comment,
  });
}

class CourseModel {
  final String id;
  final int? backendId;
  final int? instructorId;
  final String title;
  final String? headerTitle;
  final String category;
  final String tagline;
  final String instructor;
  final int price;
  final double rating;
  final String thumbnailAsset;
  final String? thumbnailUrl;
  final String? materialUrl;
  final List<String> whatYouWillLearn;
  final List<String> includes;
  final String description;
  final List<CourseReview> reviews;

  const CourseModel({
    required this.id,
    this.backendId,
    this.instructorId,
    required this.title,
    this.headerTitle,
    required this.category,
    this.tagline = '',
    required this.instructor,
    required this.price,
    required this.rating,
    required this.thumbnailAsset,
    this.thumbnailUrl,
    this.materialUrl,
    this.whatYouWillLearn = const [],
    this.includes = const [
      'Video Pendukung',
      'File Materi',
      'Akses Seumur Hidup',
      'Sertifikat Penyelesaian',
    ],
    this.description = '',
    this.reviews = const [],
  });

  String get displayHeaderTitle => headerTitle ?? title;

  // Format harga ke Rupiah: e.g. 30000 -> "Rp. 30.000"
  String get formattedPrice {
    final str = price.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return 'Rp. ${buffer.toString()}';
  }
}
