import 'package:hive/hive.dart';
import '../models/article_model.dart';

class NewsLocalDataSource {
  static const String boxName = 'liked_articles';
  Box<ArticleModel>? _box;

  Future<Box<ArticleModel>> _getBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox<ArticleModel>(boxName);
    return _box!;
  }

  Future<List<ArticleModel>> getLiked() async {
    final box = await _getBox();
    return box.values.toList();
  }

  Future<bool> isLiked(int id) async {
    final box = await _getBox();
    return box.containsKey(id);
  }

  Future<void> like(ArticleModel article) async {
    final box = await _getBox();
    await box.put(article.id, article.copyWithLike(true));
  }

  Future<void> unlike(int id) async {
    final box = await _getBox();
    await box.delete(id);
  }

  Future<void> clear() async {
    final box = await _getBox();
    await box.clear();
  }

  Future<void> close() async {
    await _box?.close();
  }
}

extension on ArticleModel {
  ArticleModel copyWithLike(bool v) => ArticleModel(
        id: id,
        title: title,
        description: description,
        img: img,
        isLiked: v,
        publishedAt: publishedAt,
      );
}