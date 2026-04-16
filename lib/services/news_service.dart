import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../HOme/model/news_model.dart';

class NewsService {
  static const String _apiKey = '652af5a78b314c03941dec3328f767a9';
  static const String _baseUrl = 'https://newsapi.org/v2';

  Future<List<NewsArticle>> fetchPolicyNews() async {
    debugPrint('📰 [NewsService] Fetching policy-related news...');

    try {
      final query = Uri.encodeComponent(
        'Indian Government Policy OR Budget OR Fiscal Policy India',
      );

      final url = Uri.parse(
        '$_baseUrl/everything?q=$query&sortBy=publishedAt&apiKey=$_apiKey',
      );

      debugPrint('➡️ [NewsService] Request URL: $url');

      final response = await http.get(url);

      debugPrint(
        '⬅️ [NewsService] Response status: ${response.statusCode}',
      );

      if (response.statusCode == 200) {
        debugPrint('✅ [NewsService] News data received successfully');

        final data = json.decode(response.body);

        final List articlesJson = data['articles'] ?? [];

        debugPrint(
          '📦 [NewsService] Articles count: ${articlesJson.length}',
        );

        if (articlesJson.isNotEmpty) {
          debugPrint(
            '📰 [NewsService] First article title: '
                '${articlesJson.first['title']}',
          );
        }

        return articlesJson
            .map((json) => NewsArticle.fromJson(json))
            .toList();
      } else {
        debugPrint(
          '❌ [NewsService] Failed to load news. '
              'Status code: ${response.statusCode}',
        );
        debugPrint('❌ [NewsService] Response body: ${response.body}');

        throw Exception('Failed to load news: ${response.statusCode}');
      }
    } catch (e, stack) {
      debugPrint('🔥 [NewsService] Exception occurred');
      debugPrint(e.toString());
      debugPrint(stack.toString());

      throw Exception('Network error while fetching news: $e');
    }
  }
}