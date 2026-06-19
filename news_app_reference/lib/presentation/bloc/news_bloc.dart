import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/connectivity_aware.dart';
import '../../domain/entities/article.dart';
import '../../domain/usecases/get_liked_news.dart';
import '../../domain/usecases/get_news.dart';
import '../../domain/usecases/toggle_like_article.dart';
import 'news_event.dart';
import 'news_state.dart';

class NewsBloc extends Bloc<NewsEvent, NewsState> with ConnectivityAware<NewsState> {
  final GetNews getNews;
  final GetLikedNews getLikedNews;
  final ToggleLikeArticle toggleLike;

  Timer? _autoRefreshTimer;

  NewsBloc({
    required this.getNews,
    required this.getLikedNews,
    required this.toggleLike,
  }) : super(const NewsState()) {
    on<NewsRequested>(_onRequested);
    on<NewsRefreshed>(_onRefreshed);
    on<ArticleLikeToggled>(_onLikeToggled);
    on<LikedArticlesRequested>(_onLikedRequested);
    on<ConnectivityChanged>(_onConnectivityChanged);
  }

  Future<void> _onRequested(NewsRequested event, Emitter<NewsState> emit) async {
    emit(state.copyWith(status: NewsStatus.loading, clearFailure: true));
    final result = await getNews(forceRefresh: event.forceRefresh);
    await result.fold(
      (failure) async {
        emit(state.copyWith(
          status: NewsStatus.error,
          failure: failure,
          isShowingCached: state.articles.isNotEmpty,
        ));
        if (state.articles.isEmpty) {
          final likedResult = await getLikedNews();
          likedResult.fold(
            (_) {},
            (liked) => emit(state.copyWith(likedArticles: liked)),
          );
        }
      },
      (articles) async {
        final likedResult = await getLikedNews();
        final liked = likedResult.getOrElse(() => <Article>[]);
        emit(state.copyWith(
          status: NewsStatus.loaded,
          articles: articles,
          likedArticles: liked,
          lastFetchedAt: DateTime.now(),
          isShowingCached: false,
        ));
      },
    );
  }

  Future<void> _onRefreshed(NewsRefreshed event, Emitter<NewsState> emit) async {
    emit(state.copyWith(status: NewsStatus.refreshing, clearFailure: true));
    final result = await getNews(forceRefresh: true);
    result.fold(
      (failure) => emit(state.copyWith(
        status: NewsStatus.error,
        failure: failure,
        isShowingCached: state.articles.isNotEmpty,
      )),
      (articles) {
        final ids = state.likedArticles.map((a) => a.id).toSet();
        emit(state.copyWith(
          status: NewsStatus.loaded,
          articles: articles.map((a) => a.copyWith(isLiked: ids.contains(a.id))).toList(),
          lastFetchedAt: DateTime.now(),
          isShowingCached: false,
        ));
      },
    );
  }

  Future<void> _onLikeToggled(ArticleLikeToggled event, Emitter<NewsState> emit) async {
    final article = state.articles.firstWhere(
      (a) => a.id == event.articleId,
      orElse: () => state.likedArticles.firstWhere(
        (a) => a.id == event.articleId,
        orElse: () => state.articles.first,
      ),
    );
    final updated = article.copyWith(isLiked: !article.isLiked);
    final newArticles = state.articles
        .map((a) => a.id == event.articleId ? updated : a)
        .toList();
    final newLiked = updated.isLiked
        ? (state.likedArticles.where((a) => a.id != updated.id).toList()..insert(0, updated))
        : state.likedArticles.where((a) => a.id != updated.id).toList();
    emit(state.copyWith(articles: newArticles, likedArticles: newLiked));
    await toggleLike(article);
  }

  Future<void> _onLikedRequested(LikedArticlesRequested event, Emitter<NewsState> emit) async {
    final result = await getLikedNews();
    result.fold(
      (_) {},
      (liked) => emit(state.copyWith(likedArticles: liked)),
    );
  }

  Future<void> _onConnectivityChanged(ConnectivityChanged event, Emitter<NewsState> emit) async {
    emit(state.copyWith(isOnline: event.isOnline));
    if (event.isOnline && state.articles.isEmpty) {
      add(const NewsRequested(forceRefresh: true));
    }
  }

  @override
  void onConnectivityChanged(bool isOnline) {
    add(ConnectivityChanged(isOnline));
  }

  void startAutoRefresh({Duration interval = const Duration(minutes: 5)}) {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(interval, (_) {
      if (state.isOnline) {
        add(const NewsRefreshed());
      }
    });
  }

  void stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
  }

  @override
  Future<void> close() async {
    stopAutoRefresh();
    stopWatchingConnectivity();
    return super.close();
  }
}