import 'package:news_app/domain/entities/news_article.dart';

abstract class NewsFeedState {
  const NewsFeedState();
}

class NewsFeedIdle extends NewsFeedState {
  const NewsFeedIdle();
}

class LoadingArticles extends NewsFeedState {
  const LoadingArticles();
}

class ArticlesLoaded extends NewsFeedState {
  List<NewsArticle> articles;
  ArticlesLoaded(this.articles);
}

class FailedLoadingArticles extends NewsFeedState {
  const FailedLoadingArticles();
}
