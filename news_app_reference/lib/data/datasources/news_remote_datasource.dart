import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class NewsRemoteDataSource {
  final http.Client client;
  final String baseUrl;

  NewsRemoteDataSource({http.Client? client, this.baseUrl = 'https://jsonplaceholder.typicode.com'})
      : client = client ?? http.Client();

  Future<List<ArticleModel>> fetchNews() async {
    final res = await client.get(Uri.parse('$baseUrl/posts'));
    if (res.statusCode != 200) {
      throw Exception('Server returned ${res.statusCode}');
    }
    final list = jsonDecode(res.body) as List;
    return list
        .map((e) => ArticleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  void dispose() => client.close();
}