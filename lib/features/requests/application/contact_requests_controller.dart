import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/contact_request.dart';
import '../data/contact_requests_repository.dart';

enum ContactRequestsStatus { loading, ready, error }

class ContactRequestsController extends ChangeNotifier {
  ContactRequestsController(this._repository);

  final ContactRequestsRepository _repository;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  ContactRequestsStatus _status = ContactRequestsStatus.loading;
  ContactRequestsStatus get status => _status;

  List<ContactRequest> _items = const [];
  List<ContactRequest> get items => _items;
  List<ContactRequest> get active =>
      _items.where((request) => request.isPending).toList(growable: false);
  List<ContactRequest> get history =>
      _items.where((request) => !request.isPending).toList(growable: false);

  String? _nextCursor;
  bool get hasMore => _nextCursor != null;

  String? _message;
  String? get message => _message;

  String? _paginationMessage;
  String? get paginationMessage => _paginationMessage;

  bool _loadingMore = false;
  bool get loadingMore => _loadingMore;

  Future<void> load() async {
    _status = ContactRequestsStatus.loading;
    _message = null;
    _paginationMessage = null;
    if (!_disposed) notifyListeners();
    try {
      final page = await _repository.list();
      _items = page.items;
      _nextCursor = page.nextCursor;
      _status = ContactRequestsStatus.ready;
    } on ApiException catch (error) {
      _message = error.message;
      _status = ContactRequestsStatus.error;
    } catch (_) {
      _message = 'Requests could not be loaded. Please try again.';
      _status = ContactRequestsStatus.error;
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> loadMore() async {
    final cursor = _nextCursor;
    if (cursor == null || _loadingMore) return;
    _loadingMore = true;
    _paginationMessage = null;
    if (!_disposed) notifyListeners();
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
          'More requests could not be loaded. Please try again.';
    } finally {
      _loadingMore = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<ContactRequest> respond(String requestId, String responseCode) async {
    final updated = await _repository.respond(requestId, responseCode);
    _items = [
      for (final current in _items)
        if (current.id == updated.id) updated else current,
    ];
    if (!_disposed) notifyListeners();
    return updated;
  }
}
