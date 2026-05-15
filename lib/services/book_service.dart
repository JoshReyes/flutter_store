import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/book.dart';

class BookService {
  final Uri _booksUri = Uri.parse('${dotenv.env['backend_url']}/books');

  Future<List<Book>?> getBooks({int offset = 0, int limit = 10, String? title, String? author}) async {
    final queryParams = <String, String>{
      'offset': offset.toString(),
      'limit': limit.toString(),
    };
    if (title != null && title.isNotEmpty) {
      queryParams['title'] = title;
    }
    if (author != null && author.isNotEmpty) {
      queryParams['author'] = author;
    }
    final uri = Uri.parse('${dotenv.env['backend_url']}/books').replace(queryParameters: queryParams);
    final response = await http.get(
      uri,
      headers: {'Content-Type': 'application/json', 'X-API-Key': dotenv.env['X-API-Key'] ?? ''},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final books = data['data'] as List<dynamic>;
      return books.map((book) => Book.fromJson(book as Map<String, dynamic>)).toList();
    }

    return null;
  }

  Future<Book?> getBookById(String bookId) async {
    final uri = Uri.parse('${dotenv.env['backend_url']}/books/$bookId');
    final response = await http.get(
      uri,
      headers: {'Content-Type': 'application/json', 'X-API-Key': dotenv.env['X-API-Key'] ?? ''},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Book.fromJson(data['data'] as Map<String, dynamic>);
    }

    return null;
  }

  Future<bool> createBook(String token, String title, String author) async {
    final response = await http.post(
      _booksUri,
      headers: {
        'Content-Type': 'application/json',
        'X-API-Key': dotenv.env['X-API-Key'] ?? '',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'title': title,
        'author': author,
      }),
    );

    return response.statusCode == 201;
  }
}
