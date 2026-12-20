import 'dart:convert';

import 'package:http/http.dart' as http;

class StudyResourcesService {
  static const List<String> fallbackBooks = [
    'Introduction to Computer Science',
    'Programming Fundamentals',
    'Software Engineering Basics',
  ];

  static Future<List<String>> getStudyBooks() async {
    try {
      final uri = Uri.https(
        'openlibrary.org',
        '/search.json',
        {
          'q': 'computer science',
          'limit': '3',
        },
      );

      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        return fallbackBooks;
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        return fallbackBooks;
      }

      final documents = data['docs'];

      if (documents is! List) {
        return fallbackBooks;
      }

      final books = documents
          .whereType<Map<String, dynamic>>()
          .map((book) => book['title'])
          .whereType<String>()
          .where((title) => title.trim().isNotEmpty)
          .toList();

      if (books.isEmpty) {
        return fallbackBooks;
      }

      return books;
    } catch (_) {
      return fallbackBooks;
    }
  }
}
