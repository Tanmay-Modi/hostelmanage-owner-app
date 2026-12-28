import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One page as the server sends it, with how many there are in all.
typedef PageOf<T> = ({List<T> items, int total});

/// Reads one page out of an API answer.
PageOf<T> pageOf<T>(Map<String, dynamic> body, T Function(Map<String, dynamic>) fromJson) {
  final data = (body['data'] as List?) ?? const [];
  return (
    items: [for (final e in data) fromJson(e as Map<String, dynamic>)],
    total: ((body['pagination'] as Map?)?['total'] as num?)?.toInt() ?? data.length,
  );
}

/// Every page of a list that is short by nature.
Future<List<T>> allPages<T>(Future<PageOf<T>> Function(int page) load) async {
  final all = <T>[];
  for (var page = 1;; page++) {
    final next = await load(page);
    all.addAll(next.items);
    if (next.items.isEmpty || all.length >= next.total) return all;
  }
}

/// The pages of a list that are loaded so far.
class PagedList<T> extends UnmodifiableListView<T> {
  PagedList(super.source, {required this.total, required this.nextPage});

  /// How many there are on the server, loaded or not.
  final int total;

  /// Null when everything is loaded.
  final int? nextPage;
}

/// A long list, loaded page by page as the owner scrolls. [create] is called
/// on every reload, so it can watch the repository.
class PagedNotifier<T> extends AutoDisposeAsyncNotifier<PagedList<T>> {
  PagedNotifier(this._create, this._idOf);

  final Future<PageOf<T>> Function(int page) Function(Ref ref) _create;
  final String Function(T item) _idOf;
  late Future<PageOf<T>> Function(int page) _load;
  Future<void>? _loading;

  @override
  Future<PagedList<T>> build() async {
    _loading = null;
    _load = _create(ref);
    final first = await _load(1);
    return PagedList(first.items, total: first.total, nextPage: first.items.length < first.total ? 2 : null);
  }

  /// Adds the next page; throws when it can't be loaded.
  Future<void> loadMore() => _loading ??= _more().whenComplete(() => _loading = null);

  Future<void> _more() async {
    final before = state.valueOrNull;
    final page = before?.nextPage;
    if (before == null || page == null) return;
    final next = await _load(page);
    if (!identical(state.valueOrNull, before)) return; // reloaded meanwhile
    // A new record on top moves the last one of a page onto the next page.
    final known = {for (final e in before) _idOf(e)};
    final items = [...before, ...next.items.where((e) => !known.contains(_idOf(e)))];
    state = AsyncData(PagedList(items, total: next.total, nextPage: next.items.isEmpty || items.length >= next.total ? null : page + 1));
  }
}

typedef PagedProvider<T> = AutoDisposeAsyncNotifierProvider<PagedNotifier<T>, PagedList<T>>;

PagedProvider<T> pagedProvider<T>(Future<PageOf<T>> Function(int page) Function(Ref ref) create, String Function(T item) idOf) =>
    AsyncNotifierProvider.autoDispose<PagedNotifier<T>, PagedList<T>>(() => PagedNotifier<T>(create, idOf));
