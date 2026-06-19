import 'package:dartz/dartz.dart';

import '../../domain/entities/article.dart';
import '../../domain/failures/failure.dart';
import '../../domain/usecases/get_news.dart';
import '../datasources/news_local_datasource.dart';
import '../datasources/news_remote_datasource.dart';

class GetNewsImpl extends GetNews {
  final NewsRemoteDataSource remote;
  final NewsLocalDataSource local;

  List<Article>? _cachedArticles;

  GetNewsImpl({required this.remote, required this.local});

  @override
  Future<Either<Failure, List<Article>>> call({bool forceRefresh = false}) async {
    try {
      final remoteArticles = await remote.fetchNews();
      final likedIds = <int>{};
      for (final liked in await local.getLiked()) {
        likedIds.add(liked.id);
      }
      final articles = remoteArticles
          .map((m) => m.toEntity().copyWith(isLiked: likedIds.contains(m.id)))
          .toList();
      _cachedArticles = articles;
      return Right(articles);
    } catch (e) {
      if (_cachedArticles != null) return Right(_cachedArticles!);
      final liked = await _safeGetLiked();
      if (liked.isNotEmpty) return Right(liked);
      return Left(_mapError(e));
    }
  }

  Future<List<Article>> _safeGetLiked() async {
    try {
      final liked = await local.getLiked();
      return liked.map((m) => m.toEntity()).toList();
    } catch (_) {
      return const [];
    }
  }

  Failure _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Failed host lookup')) {
      return const NetworkFailure();
    }
    if (msg.contains('Server returned')) {
      return ServerFailure(msg);
    }
    return UnknownFailure(msg);
  }
}