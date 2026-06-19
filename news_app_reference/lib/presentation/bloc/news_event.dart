import 'package:equatable/equatable.dart';

abstract class NewsEvent extends Equatable {
  const NewsEvent();
  @override
  List<Object?> get props => [];
}

class NewsRequested extends NewsEvent {
  final bool forceRefresh;
  const NewsRequested({this.forceRefresh = false});
  @override
  List<Object?> get props => [forceRefresh];
}

class NewsRefreshed extends NewsEvent {
  const NewsRefreshed();
}

class ArticleLikeToggled extends NewsEvent {
  final int articleId;
  const ArticleLikeToggled(this.articleId);
  @override
  List<Object?> get props => [articleId];
}

class LikedArticlesRequested extends NewsEvent {
  const LikedArticlesRequested();
}

class ConnectivityChanged extends NewsEvent {
  final bool isOnline;
  const ConnectivityChanged(this.isOnline);
  @override
  List<Object?> get props => [isOnline];
}