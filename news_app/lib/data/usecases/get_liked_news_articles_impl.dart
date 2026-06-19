import 'package:news_app/data/models/news_article_model.dart';
import 'package:news_app/data/models/news_article_response_model.dart';
import 'package:news_app/domain/entities/news_article.dart';
import 'package:news_app/domain/usecases/get_liked_news_articles.dart';
import 'package:news_app/helpers/network_helper.dart';

class GetLikedNewsArticlesFromStorage extends GetLikedNewsArticles {
  NetworkHelper http;
  GetLikedNewsArticlesFromStorage(this.http);

  @override
  Future<List<NewsArticle>> call() async {
    try {
      final response = await http.get() as dynamic;
      final models = response.map((e) => NewsResponseModel.fromJson(e as Map<String, dynamic>));
      return models.map((m) => (m as NewsArticleModel).toEntity());
    } on Exception {
      rethrow;
    }
  }
}
