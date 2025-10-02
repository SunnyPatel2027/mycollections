import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/items_repository.dart';
import '../data/item_model.dart';
import 'items_state.dart';

class ItemsCubit extends Cubit<ItemsState> {
  final ItemsRepository repo;
  final int userId;
  final String category;
  static const page = 10;
  int _offset = 0;
  bool _hasMore = true;
  String? _search;
  String _sort = 'date';
  bool _desc = true;

  ItemsCubit({required this.repo, required this.userId, required this.category})
    : super(ItemsLoading());

  Future<void> load() async {
    emit(ItemsLoading());
    _offset = 0;
    _hasMore = true;
    final list = await repo.list(
      userId: userId,
      category: category,
      limit: page,
      offset: _offset,
      search: _search,
      sort: _sort,
      desc: _desc,
    );
    _offset += list.length;
    _hasMore = list.length == page;
    emit(ItemsLoaded(list, _hasMore, q: _search));
  }

  Future<void> more() async {
    final curr = state is ItemsLoaded
        ? (state as ItemsLoaded).items
        : <ItemModel>[];
    if (!_hasMore) return;
    final list = await repo.list(
      userId: userId,
      category: category,
      limit: page,
      offset: _offset,
      search: _search,
      sort: _sort,
      desc: _desc,
    );
    _offset += list.length;
    _hasMore = list.length == page;
    emit(ItemsLoaded([...curr, ...list], _hasMore, q: _search));
  }

  Future<void> search(String s) async {
    _search = s;
    await load();
  }

  Future<void> clearSearch() async {
    _search = null;
    await load();
  }

  Future<void> sort(String s, bool desc) async {
    _sort = s;
    _desc = desc;
    await load();
  }

  Future<void> remove(int id) async {
    await repo.delete(id);
    await load();
  }
}
