import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/news_bloc.dart';
import '../bloc/news_event.dart';
import '../bloc/news_state.dart';
import '../widgets/article_card.dart';
import '../widgets/connectivity_banner.dart';
import 'liked_articles_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = context.read<NewsBloc>();
      bloc.add(const NewsRequested());
      bloc.watchConnectivity();
      bloc.startAutoRefresh();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final bloc = context.read<NewsBloc>();
      bloc.add(const NewsRefreshed());
      bloc.watchConnectivity();
    } else if (state == AppLifecycleState.paused) {
      context.read<NewsBloc>().stopAutoRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              context.read<NewsBloc>().add(const LikedArticlesRequested());
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LikedArticlesScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          BlocBuilder<NewsBloc, NewsState>(
            buildWhen: (a, b) => a.isOnline != b.isOnline,
            builder: (context, state) => ConnectivityBanner(isOnline: state.isOnline),
          ),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return BlocBuilder<NewsBloc, NewsState>(
      builder: (context, state) {
        if (state.status == NewsStatus.loading && state.articles.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == NewsStatus.error && state.articles.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    state.failure?.message ?? 'Something went wrong',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (state.likedArticles.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'You have ${state.likedArticles.length} liked article(s) saved locally.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => context.read<NewsBloc>().add(const NewsRequested(forceRefresh: true)),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            context.read<NewsBloc>().add(const NewsRefreshed());
            await Future.delayed(const Duration(milliseconds: 600));
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.articles.length + (state.isShowingCached ? 1 : 0),
            itemBuilder: (context, index) {
              if (state.isShowingCached && index == 0) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text('Showing cached articles')),
                      ],
                    ),
                  ),
                );
              }
              final articleIndex = state.isShowingCached ? index - 1 : index;
              if (articleIndex >= state.articles.length) {
                return const SizedBox.shrink();
              }
              final article = state.articles[articleIndex];
              return ArticleCard(
                article: article,
                onLikeToggled: () =>
                    context.read<NewsBloc>().add(ArticleLikeToggled(article.id)),
                onTap: () {},
              );
            },
          ),
        );
      },
    );
  }
}