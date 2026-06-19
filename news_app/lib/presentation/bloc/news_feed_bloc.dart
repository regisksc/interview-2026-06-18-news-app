import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app/domain/usecases/get_news_articles.dart';
import 'package:news_app/presentation/bloc/news_feed_events.dart';
import 'package:news_app/presentation/bloc/news_feed_states.dart';

class NewsFeedBloc extends Bloc<NewsFeedEvent, NewsFeedState> {
  final GetNewsArticles getNewsArticles;

  NewsFeedBloc({required this.getNewsArticles}) : super(const NewsFeedIdle());

  Future<void> getArticles() async {
    emit(const LoadingArticles());
    try {
      final articles = await getNewsArticles();
      emit(ArticlesLoaded(articles));
    } on Exception {
      emit(const FailedLoadingArticles());
    }
  }

  // one method for usecase
}
