import 'package:dartz/dartz.dart';

import '../../domain/entities/article.dart';
import '../../domain/failures/failure.dart';
import '../../domain/usecases/toggle_like_article.dart';
import '../datasources/news_local_datasource.dart';
import '../models/article_model.dart';

class ToggleLikeArticleImpl extends ToggleLikeArticle {
  final NewsLocalDataSource local;

  ToggleLikeArticleImpl({required this.local});

  @override
  Future<Either<Failure, Unit>> call(Article article) async {
    try {
      final model = ArticleModel.fromEntity(article);
      final isLiked = await local.isLiked(article.id);
      if (isLiked) {
        await local.unlike(article.id);
      } else {
        await local.like(model);
      }
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}