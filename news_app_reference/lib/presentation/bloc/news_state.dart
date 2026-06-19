import 'package:equatable/equatable.dart';
import '../../domain/entities/article.dart';
import '../../domain/failures/failure.dart';

enum NewsStatus { initial, loading, loaded, error, refreshing }

class NewsState extends Equatable {
  final NewsStatus status;
  final List<Article> articles;
  final List<Article> likedArticles;
  final Failure? failure;
  final bool isOnline;
  final DateTime? lastFetchedAt;
  final bool isShowingCached;

  const NewsState({
    this.status = NewsStatus.initial,
    this.articles = const [],
    this.likedArticles = const [],
    this.failure,
    this.isOnline = true,
    this.lastFetchedAt,
    this.isShowingCached = false,
  });

  NewsState copyWith({
    NewsStatus? status,
    List<Article>? articles,
    List<Article>? likedArticles,
    Failure? failure,
    bool? isOnline,
    DateTime? lastFetchedAt,
    bool? isShowingCached,
    bool clearFailure = false,
  }) {
    return NewsState(
      status: status ?? this.status,
      articles: articles ?? this.articles,
      likedArticles: likedArticles ?? this.likedArticles,
      failure: clearFailure ? null : (failure ?? this.failure),
      isOnline: isOnline ?? this.isOnline,
      lastFetchedAt: lastFetchedAt ?? this.lastFetchedAt,
      isShowingCached: isShowingCached ?? this.isShowingCached,
    );
  }

  @override
  List<Object?> get props =>
      [status, articles, likedArticles, failure, isOnline, lastFetchedAt, isShowingCached];
}