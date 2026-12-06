class BookModel {
  final String title;
  final String author;
  final String category;
  final String description;
  final int hadithCount;
  final int chapters;
  final String icon;
  final String? content;
  final int? id;

  const BookModel({
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    this.hadithCount = 0,
    this.chapters = 0,
    this.icon = '📚',
    this.content,
    this.id,
  });

  /// ✅ تحويل Map إلى BookModel
  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      title: json['title']?.toString() ?? '',
      author: json['author']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      hadithCount: (json['hadithCount'] as num?)?.toInt() ?? 0,
      chapters: (json['chapters'] as num?)?.toInt() ?? 0,
      icon: json['icon']?.toString() ?? '📚',
      content: json['content']?.toString(),
      id: (json['id'] as num?)?.toInt(),
    );
  }

  /// ✅ تحويل BookModel إلى Map (للتخزين)
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      'category': category,
      'description': description,
      'hadithCount': hadithCount,
      'chapters': chapters,
      'icon': icon,
      'content': content,
      'id': id,
    };
  }

  /// ✅ نسخة معدلة (للتحكم في البيانات)
  BookModel copyWith({
    String? title,
    String? author,
    String? category,
    String? description,
    int? hadithCount,
    int? chapters,
    String? icon,
    String? content,
    int? id,
  }) {
    return BookModel(
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      description: description ?? this.description,
      hadithCount: hadithCount ?? this.hadithCount,
      chapters: chapters ?? this.chapters,
      icon: icon ?? this.icon,
      content: content ?? this.content,
      id: id ?? this.id,
    );
  }

  @override
  String toString() {
    return 'BookModel(title: $title, author: $author, category: $category)';
  }
}
