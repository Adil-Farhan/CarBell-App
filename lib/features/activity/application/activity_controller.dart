import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/activity_item.dart';
import '../data/activity_repository.dart';

enum ActivityStatus { loading, ready, error }

class ActivityController extends ChangeNotifier {
  ActivityController(this._repository);

  final ActivityRepository _repository;

  ActivityStatus _status = ActivityStatus.loading;
  ActivityStatus get status => _status;

  List<ActivityItem> _items = const [];
  List<ActivityItem> get items => _items;

  String? _nextCursor;
  bool get hasMore => _nextCursor != null;

  String? _message;
  String? get message => _message;

  String? _paginationMessage;
  String? get paginationMessage => _paginationMessage;

  bool _loadingMore = false;
  bool get loadingMore => _loadingMore;

  Future<void> load() async {
    _status = ActivityStatus.loading;
    _message = null;
    _paginationMessage = null;
    notifyListeners();
    try {
      final page = await _repository.list();
      _items = page.items;
      _nextCursor = page.nextCursor;
      _status = ActivityStatus.ready;
    } on ApiException catch (error) {
      _message = error.message;
      _status = ActivityStatus.error;
    } catch (_) {
      _message = 'Activity could not be loaded. Please try again.';
      _status = ActivityStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    final cursor = _nextCursor;
    if (cursor == null || _loadingMore) return;
    _loadingMore = true;
    _paginationMessage = null;
    notifyListeners();
    try {
      final page = await _repository.list(cursor: cursor);
      final existingIds = _items.map((item) => item.id).toSet();
      _items = [
        ..._items,
        ...page.items.where((item) => !existingIds.contains(item.id)),
      ];
      _nextCursor = page.nextCursor;
    } on ApiException catch (error) {
      _paginationMessage = error.message;
    } catch (_) {
      _paginationMessage =
          'More activity could not be loaded. Please try again.';
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }
}
