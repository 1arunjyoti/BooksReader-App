import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/gutenberg_provider.dart';
import '../../data/gutenberg_service.dart';

class GutenbergPage extends ConsumerStatefulWidget {
  const GutenbergPage({super.key});

  @override
  ConsumerState<GutenbergPage> createState() => _GutenbergPageState();
}

class _GutenbergPageState extends ConsumerState<GutenbergPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(gutenbergProvider.notifier).loadPopular();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gutenbergProvider);
    final notifier = ref.read(gutenbergProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Project Gutenberg',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search books...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    notifier.loadPopular();
                  },
                ),
              ),
              onSubmitted: (query) {
                if (query.isNotEmpty) {
                  notifier.search(query);
                }
              },
            ),
          ),
          Expanded(
            child: state.isLoading && state.books.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                ? Center(child: Text('Error: ${state.error}'))
                : NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (!state.isLoading &&
                          scrollInfo.metrics.pixels ==
                              scrollInfo.metrics.maxScrollExtent) {
                        notifier.loadNextPage();
                      }
                      return false;
                    },
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.65,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                      itemCount: state.books.length + (state.isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == state.books.length) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final book = state.books[index];
                        return _GutenbergBookCard(book: book);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _GutenbergBookCard extends ConsumerStatefulWidget {
  final GutenbergBook book;

  const _GutenbergBookCard({required this.book});

  @override
  ConsumerState<_GutenbergBookCard> createState() => _GutenbergBookCardState();
}

class _GutenbergBookCardState extends ConsumerState<_GutenbergBookCard> {
  bool _isImporting = false;
  bool _isImported = false;

  @override
  Widget build(BuildContext context) {
    final coverUrl = widget.book.formats['image/jpeg'];

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (coverUrl != null)
                  CachedNetworkImage(
                    imageUrl: coverUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) =>
                        const Center(child: Icon(Icons.book, size: 40)),
                  )
                else
                  const Center(child: Icon(Icons.book, size: 40)),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.8),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: ElevatedButton(
                      onPressed: _isImporting || _isImported
                          ? null
                          : () async {
                              setState(() => _isImporting = true);
                              try {
                                await ref
                                    .read(gutenbergProvider.notifier)
                                    .importBook(widget.book);
                                if (context.mounted) {
                                  setState(() {
                                    _isImporting = false;
                                    _isImported = true;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Imported "${widget.book.title}"',
                                      ),
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  setState(() => _isImporting = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Import failed: $e'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isImported
                            ? Colors.green
                            : Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 36),
                      ),
                      child: _isImporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_isImported ? 'Added' : 'Import'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.book.authors.map((a) => a.name).join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
