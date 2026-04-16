import 'package:flutter/material.dart';
import '../../services/news_service.dart';
import '../model/news_model.dart';

class NewsProvider extends ChangeNotifier {
  final NewsService _newsService = NewsService();
  
  List<NewsArticle> _articles = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<NewsArticle> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchNews() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _articles = await _newsService.fetchPolicyNews();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
