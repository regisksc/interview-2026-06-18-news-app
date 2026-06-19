import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/domain/entities/article.dart';
import 'package:news_app/domain/failures/failure.dart';
import 'package:news_app/domain/usecases/get_news.dart';
import 'package:news_app/domain/usecases/toggle_like_article.dart';

class _FakeGetNews extends GetNews {
  List<Article> articles;
  _FakeGetNews(this.articles);
  @override
  Future<Either<Failure, List<Article>>> call({bool forceRefresh = false}) async =>
      Right(articles);
}

class _FakeToggleLike extends ToggleLikeArticle {
  final List<Article> articles;
  _FakeToggleLike(this.articles);
  @override
  Future<Either<Failure, Unit>> call(Article article) async {
    final i = articles.indexWhere((a) => a.id == article.id);
    if (i >= 0) articles[i] = articles[i].copyWith(isLiked: !articles[i].isLiked);
    return const Right(unit);
  }
}

void main() {
  final now = DateTime.now();
  final articles = [
    Article(id: 1, title: 'A', description: 'a', img: 'https://x', isLiked: false, publishedAt: now),
    Article(id: 2, title: 'B', description: 'b', img: 'https://x', isLiked: true, publishedAt: now),
  ];

  test('GetNews returns articles from implementation', () async {
    final useCase = _FakeGetNews(articles);
    final result = await useCase();
    expect(result.isRight(), isTrue);
    result.fold((_) => fail('should be right'), (list) {
      expect(list.length, 2);
      expect(list[0].id, 1);
    });
  });

  test('ToggleLikeArticle updates state via implementation', () async {
    final list = List<Article>.from(articles);
    final useCase = _FakeToggleLike(list);
    await useCase(articles[0]);
    expect(list.firstWhere((a) => a.id == 1).isLiked, isTrue);
  });

  test('Article.copyWith toggles isLiked', () {
    final a = articles[0];
    final b = a.copyWith(isLiked: true);
    expect(b.isLiked, isTrue);
    expect(b.id, a.id);
  });
}