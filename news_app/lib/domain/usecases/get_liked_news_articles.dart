import 'package:news_app/domain/entities/news_article.dart';

abstract class GetLikedNewsArticles {
  Future<List<NewsArticle>> call();
}