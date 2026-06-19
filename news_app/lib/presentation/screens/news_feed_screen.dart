import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app/presentation/bloc/news_feed_bloc.dart' show NewsFeedBloc;

import '../bloc/news_feed_states.dart';

class NewsFeedScreen extends StatefulWidget {
  const NewsFeedScreen({super.key});

  @override
  State<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends State<NewsFeedScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NewsFeedBloc, NewsFeedState>(
      builder: (context, state) {
        if (state is ArticlesLoaded) {
          return ListView.builder(
            itemCount: state.articles.length,
            itemBuilder: (context, index) {
              return ListTile(title: Text(state.articles[index].title));
            },
          );
        }
        if (state is LoadingArticles) {
          return const CircularProgressIndicator.adaptive();
        }
        if (state is FailedLoadingArticles) {
          return const Center(child: Text("Couldn't fetch articles"));
        }
        return const SizedBox(); // page blank
      },
    );
  }
}
