import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/news_bloc.dart';
import '../bloc/news_event.dart';
import '../bloc/news_state.dart';

class LikedArticlesScreen extends StatelessWidget {
  const LikedArticlesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Liked Articles')),
      body: BlocBuilder<NewsBloc, NewsState>(
        builder: (context, state) {
          if (state.likedArticles.isEmpty) {
            return const Center(child: Text('No liked articles yet'));
          }
          return ListView.builder(
            itemCount: state.likedArticles.length,
            itemBuilder: (context, index) {
              final article = state.likedArticles[index];
              return ListTile(
                leading: SizedBox(
                  width: 56,
                  height: 56,
                  child: Image.network(
                    article.img,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                  ),
                ),
                title: Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  article.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () =>
                      context.read<NewsBloc>().add(ArticleLikeToggled(article.id)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}