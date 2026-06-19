import 'package:dartz/dartz.dart';
import '../entities/article.dart';
import '../failures/failure.dart';

abstract class GetLikedNews {
  Future<Either<Failure, List<Article>>> call();
}