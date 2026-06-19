import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/datasources/news_local_datasource.dart';
import 'data/datasources/news_remote_datasource.dart';
import 'data/models/article_model_adapter.dart';
import 'data/usecases/get_liked_news_impl.dart';
import 'data/usecases/get_news_impl.dart';
import 'data/usecases/toggle_like_article_impl.dart';
import 'presentation/bloc/news_bloc.dart';
import 'presentation/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(ArticleModelAdapter());
  runApp(const NewsApp());
}

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final remote = NewsRemoteDataSource();
    final local = NewsLocalDataSource();

    return BlocProvider<NewsBloc>(
      create: (_) => NewsBloc(
        getNews: GetNewsImpl(remote: remote, local: local),
        getLikedNews: GetLikedNewsImpl(local: local),
        toggleLike: ToggleLikeArticleImpl(local: local),
      ),
      child: MaterialApp(
        title: 'News',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
          brightness: Brightness.light,
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
          brightness: Brightness.dark,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}