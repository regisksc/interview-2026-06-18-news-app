import 'package:equatable/equatable.dart';

class NewsArticle extends Equatable {
  final String id;
  final String title;
  final String body;
  final String imgUrl;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.body,
    required this.imgUrl,
  });

  @override
  List<Object?> get props => [id, title];
}
