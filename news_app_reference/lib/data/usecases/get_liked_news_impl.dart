import 'package:dartz/dartz.dart';

import '../../domain/entities/article.dart';
import '../../domain/failures/failure.dart';
import '../../domain/usecases/get_liked_news.dart';
import '../datasources/news_local_datasource.dart';

class GetLikedNewsImpl extends GetLikedNews {
  final NewsLocalDataSource local;

  GetLikedNewsImpl({required this.local});

  @override
  Future<Either<Failure, List<Article>>> call() async {
    try {
      final liked = await local.getLiked();
      return Right(liked.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}