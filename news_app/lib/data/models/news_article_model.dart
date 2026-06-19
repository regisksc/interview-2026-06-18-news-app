import 'package:equatable/equatable.dart';
import 'package:news_app/domain/entities/news_article.dart';

class NewsArticleModel extends Equatable {
  final String id;
  final String title;
  final String body;
  final String imgUrl;

  const NewsArticleModel({
    required this.id,
    required this.title,
    required this.body,
    required this.imgUrl,
  });

  factory NewsArticleModel.fromJson(Map<String, dynamic> json) {
    return NewsArticleModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      imgUrl: json['imgUrl'] as String? ?? '',
    );
  }

  factory NewsArticleModel.fromEntity(NewsArticle entity) {
    return NewsArticleModel(
      id: entity.id,
      title: entity.title,
      body: entity.body,
      imgUrl: entity.imgUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'imgUrl': imgUrl,
    };
  }

  NewsArticleModel copyWith({
    String? id,
    String? title,
    String? body,
    String? imgUrl,
  }) {
    return NewsArticleModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      imgUrl: imgUrl ?? this.imgUrl,
    );
  }


  @override
  List<Object?> get props => [id];
}

extension NewsArticleModelConverter on NewsArticleModel {
  NewsArticle toEntity() => NewsArticle(
        id: id,
        title: title,
        body: body,
        imgUrl: imgUrl,
      );
}
