import 'package:dartz/dartz.dart';
import '../entities/article.dart';
import '../failures/failure.dart';

abstract class ToggleLikeArticle {
  Future<Either<Failure, Unit>> call(Article article);
}