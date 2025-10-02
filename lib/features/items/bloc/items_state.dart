import 'package:equatable/equatable.dart';
import '../data/item_model.dart';

abstract class ItemsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ItemsLoading extends ItemsState {}

class ItemsLoaded extends ItemsState {
  final List<ItemModel> items;
  final bool hasMore;
  final String? q;
  ItemsLoaded(this.items, this.hasMore, {this.q});
  @override
  List<Object?> get props => [items, hasMore, q];
}

class ItemsError extends ItemsState {
  final String message;
  ItemsError(this.message);
  @override
  List<Object?> get props => [message];
}
