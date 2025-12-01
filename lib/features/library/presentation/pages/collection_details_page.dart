import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/collection.dart';
import '../../data/models/book_model.dart';
import '../providers/collections_provider.dart';
import '../widgets/book_card.dart';

class CollectionDetailsPage extends ConsumerStatefulWidget {
  final String collectionId;
  final Collection? collection;

  const CollectionDetailsPage({
    super.key,
    required this.collectionId,
    this.collection,
  });

  @override
  ConsumerState<CollectionDetailsPage> createState() =>
      _CollectionDetailsPageState();
}

class _CollectionDetailsPageState extends ConsumerState<CollectionDetailsPage> {
  bool _isLoading = true;
  List<Book> _books = [];
  String? _error;
  Collection? _collection;

  @override
  void initState() {
    super.initState();
    _collection = widget.collection;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final notifier = ref.read(collectionsProvider.notifier);

      // If collection is not passed, try to find it in the provider state
      if (_collection == null) {
        final collectionsState = ref.read(collectionsProvider);
        try {
          _collection = collectionsState.collections.firstWhere(
            (c) => c.id == widget.collectionId,
          );
        } catch (_) {
          // If not found in state, we might need to fetch it (if API supports it)
          // For now, we'll assume it should be in the state if we navigated here.
          // If the app was deep-linked, we would need a method to fetch a single collection.
          // Since we don't have getCollection(id) yet, we'll rely on loadCollections if needed.
          if (!collectionsState.isInitialized) {
            await notifier.loadCollections();
            final updatedState = ref.read(collectionsProvider);
            try {
              _collection = updatedState.collections.firstWhere(
                (c) => c.id == widget.collectionId,
              );
            } catch (e) {
              throw Exception('Collection not found');
            }
          } else {
            throw Exception('Collection not found');
          }
        }
      }

      // Load books
      if (_collection != null) {
        final result = await notifier.getCollectionBooks(_collection!.id);

        if (result != null && result.containsKey('books')) {
          final booksData = result['books'] as List;
          if (mounted) {
            setState(() {
              _books = booksData
                  .map(
                    (json) => BookModel.fromJson(json as Map<String, dynamic>),
                  )
                  .toList();
              _isLoading = false;
            });
          }
        } else {
          if (mounted) {
            setState(() {
              _books = [];
              _isLoading = false;
            });
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _removeBook(Book book) async {
    if (_collection == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Remove from Collection',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to remove "${book.title}" from this collection?',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final notifier = ref.read(collectionsProvider.notifier);
      final success = await notifier.removeBooksFromCollection(
        _collection!.id,
        [book.id],
      );

      if (success) {
        setState(() {
          _books.removeWhere((b) => b.id == book.id);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Book removed from collection')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to remove book'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _collection?.name ?? 'Collection Details',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading books',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      color: Colors.red[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _loadData,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            )
          : _books.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.library_books_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No Books in Collection',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Add books from your library to see them here',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => context.go('/library'),
                    icon: const Icon(Icons.add),
                    label: const Text('Go to Library'),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _books.length,
              itemBuilder: (context, index) {
                final book = _books[index];
                return Stack(
                  children: [
                    BookCard(book: book),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () => _removeBook(book),
                          tooltip: 'Remove from collection',
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
