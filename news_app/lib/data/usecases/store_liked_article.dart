import 'dart:convert';

import 'package:news_app/domain/entities/news_article.dart';
import 'package:news_app/domain/usecases/like_article.dart';
import 'package:news_app/helpers/storage_helper.dart';

import '../models/news_article_model.dart';

class StoreLikedArticle extends LikeArticle {
  late StorageHelper storage;
  StoreLikedArticle(this.storage);

  @override
  Future<dynamic> call(NewsArticle article) async {
    // return storage.getAll(key: StorageHelper.knownKey);
    storage.save(const JsonEncoder().convert(NewsArticleModel.fromEntity(article).toJson()));
  }
}
