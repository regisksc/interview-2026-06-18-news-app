import '../../domain/entities/article.dart';

class ArticleModel {
  final int id;
  final String title;
  final String description;
  final String img;
  final bool isLiked;
  final DateTime publishedAt;

  const ArticleModel({
    required this.id,
    required this.title,
    required this.description,
    required this.img,
    required this.isLiked,
    required this.publishedAt,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String? ?? '').trim(),
      description: (json['body'] as String? ?? '').trim(),
      img: 'https://picsum.photos/seed/${json['id']}/600/300',
      isLiked: false,
      publishedAt: DateTime.now().subtract(Duration(hours: (json['id'] as num).toInt())),
    );
  }

  Article toEntity() => Article(
        id: id,
        title: title,
        description: description,
        img: img,
        isLiked: isLiked,
        publishedAt: publishedAt,
      );

  factory ArticleModel.fromEntity(Article article) => ArticleModel(
        id: article.id,
        title: article.title,
        description: article.description,
        img: article.img,
        isLiked: article.isLiked,
        publishedAt: article.publishedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': description,
        'img': img,
        'isLiked': isLiked,
        'publishedAt': publishedAt.toIso8601String(),
      };
}