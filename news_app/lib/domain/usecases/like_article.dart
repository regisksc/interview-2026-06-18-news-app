import 'package:news_app/domain/entities/news_article.dart';

abstract class LikeArticle {
  Future call(NewsArticle article);
}
