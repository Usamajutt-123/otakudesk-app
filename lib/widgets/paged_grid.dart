import 'package:flutter/material.dart';

/// A responsive poster grid with pull-to-refresh and infinite scroll.
class PagedGrid<T> extends StatefulWidget {
  const PagedGrid({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.hasMore = false,
    this.loading = false,
    this.loadingMore = false,
    this.error,
    this.onRefresh,
    this.onLoadMore,
    this.emptyMessage = 'Nothing here yet.',
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final bool hasMore;
  final bool loading;
  final bool loadingMore;
  final String? error;
  final Future<void> Function()? onRefresh;
  final Future<void> Function()? onLoadMore;
  final String emptyMessage;

  @override
  State<PagedGrid<T>> createState() => _PagedGridState<T>();
}

class _PagedGridState<T> extends State<PagedGrid<T>> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) {
        widget.onLoadMore?.call();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loading && widget.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (widget.error != null && widget.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: widget.onRefresh ?? () async {},
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 100),
            Center(child: Text(widget.error!, textAlign: TextAlign.center)),
          ],
        ),
      );
    }
    if (widget.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: widget.onRefresh ?? () async {},
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 120),
            Center(child: Text(widget.emptyMessage, style: TextStyle(color: Colors.grey.shade500))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.onRefresh ?? () async {},
      child: GridView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 150,
          mainAxisSpacing: 16,
          crossAxisSpacing: 12,
          childAspectRatio: 0.5,
        ),
        itemCount: widget.items.length + (widget.loadingMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i >= widget.items.length) {
            return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
          }
          return widget.itemBuilder(context, widget.items[i], i);
        },
      ),
    );
  }
}
