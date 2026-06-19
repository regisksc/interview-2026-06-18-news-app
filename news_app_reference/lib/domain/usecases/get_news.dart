import 'package:dartz/dartz.dart';
import '../entities/article.dart';
import '../failures/failure.dart';

abstract class GetNews {
  Future<Either<Failure, List<Article>>> call({bool forceRefresh = false});
}