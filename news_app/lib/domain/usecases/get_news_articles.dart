import 'package:news_app/domain/entities/news_article.dart';

abstract class GetNewsArticles {
  Future<List<NewsArticle>> call();
}
