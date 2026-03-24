class News {
  final int id;
  final String title;
  final String content;
  final String category;
  final String? imageUrl;
  final DateTime publishedDate;
  final int viewCount;
  final bool isActive;

  News({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    this.imageUrl,
    required this.publishedDate,
    this.viewCount = 0,
    this.isActive = true,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      id: json['newsId'] ?? 0,
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      category: json['category'] ?? 'General',
      imageUrl: json['imageUrl'],
      publishedDate: DateTime.parse(
        json['publishedDate'] ?? DateTime.now().toIso8601String(),
      ),
      viewCount: json['viewCount'] ?? 0,
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'imageUrl': imageUrl,
    };
  }
}
