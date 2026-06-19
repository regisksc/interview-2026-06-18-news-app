import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../data/models/news_article_model.dart';

void main() {
  const String boxName = 'news_articles_box';
  Hive.openBox<NewsArticleModel>(boxName);
  runApp(const NewsApp());
}

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'News App',
      theme: ThemeData(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News App'),
      ),
    );
  }
}
