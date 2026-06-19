import 'package:equatable/equatable.dart';

class Article extends Equatable {
  final int id;
  final String title;
  final String description;
  final String img;
  final bool isLiked;
  final DateTime publishedAt;

  const Article({
    required this.id,
    required this.title,
    required this.description,
    required this.img,
    required this.isLiked,
    required this.publishedAt,
  });

  Article copyWith({bool? isLiked}) => Article(
        id: id,
        title: title,
        description: description,
        img: img,
        isLiked: isLiked ?? this.isLiked,
        publishedAt: publishedAt,
      );

  @override
  List<Object?> get props => [id, title, description, img, isLiked, publishedAt];
}