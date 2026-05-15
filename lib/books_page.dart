import 'package:flutter/material.dart';

import 'models/book.dart';
import 'services/book_service.dart';
import 'services/storage_service.dart';

class BooksPage extends StatefulWidget {
  const BooksPage({super.key});

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  final BookService _bookService = BookService();
  final ScrollController _scrollController = ScrollController();
  final List<Book> _books = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _offset = 0;
  static const int _limit = 10;
  String? _error;
  String _searchTitle = '';
  String _searchAuthor = '';
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBooks();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _titleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  Future<void> _loadBooks() async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      final newBooks = await _bookService.getBooks(
        offset: _offset,
        limit: _limit,
        title: _searchTitle.isNotEmpty ? _searchTitle : null,
        author: _searchAuthor.isNotEmpty ? _searchAuthor : null,
      );
      if (newBooks == null || newBooks.isEmpty) {
        _hasMore = false;
      } else {
        _offset += newBooks.length;
        _books.addAll(newBooks);
        if (newBooks.length < _limit) {
          _hasMore = false;
        }
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _loadBooks();
    }
  }

  void _performSearch(String title, String author) {
    setState(() {
      _searchTitle = title.trim();
      _searchAuthor = author.trim();
      _books.clear();
      _offset = 0;
      _hasMore = true;
      _error = null;
    });
    _loadBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome to the Library'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: _signOut,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Search by title',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (value) => _performSearch(value, _authorController.text),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _authorController,
                    decoration: const InputDecoration(
                      labelText: 'Search by author',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (value) => _performSearch(_titleController.text, value),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _performSearch(_titleController.text, _authorController.text),
                  child: const Text('Search'),
                ),
              ],
            ),
          ),
          Expanded(child: _buildListContent()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddBookDialog,
        label: const Text('Add a book to the library'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildListContent() {
    if (_error != null) {
      return Center(
        child: Text('Error: $_error'),
      );
    }

    if (_books.isEmpty) {
      if (_isLoading) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      return const Center(
        child: Text('No books found. Add one to get started!'),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: _books.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _books.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final book = _books[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(book.title),
            subtitle: Text(book.author),
            trailing: Text(
              book.createdAt.toString().split(' ')[0],
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAddBookDialog() async {
    final titleController = TextEditingController();
    final authorController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add a Book'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: authorController,
                decoration: const InputDecoration(
                  labelText: 'Author',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleController.text.trim();
                final author = authorController.text.trim();

                if (title.isEmpty || author.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please provide both title and author.')),
                  );
                  return;
                }

                Navigator.of(context).pop();
                await _addBook(title, author);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    titleController.dispose();
    authorController.dispose();
  }

  Future<void> _addBook(String title, String author) async {
    final token = await StorageService.get('access_token');
    if (token == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No access token found. Please log in again.')),
      );
      return;
    }

    final success = await _bookService.createBook(token, title, author);

    if (!mounted) return;

    if (success) {
      setState(() {
        _books.clear();
        _offset = 0;
        _hasMore = true;
        _error = null;
      });
      await _loadBooks();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Book added successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to add the book.')),
      );
    }
  }

  Future<void> _signOut() async {
    await StorageService.delete('access_token');
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/login');
  }
}
