import 'package:drift/drift.dart';
import '../../../core/db/app_database.dart';
import 'item_model.dart';

class ItemsRepository {
  final AppDatabase db;
  ItemsRepository(this.db);

  Future<List<ItemModel>> list({
    required int userId,
    String? category,
    int limit = 10,
    int offset = 0,
    String? search,
    String sort = 'date',
    bool desc = true,
  }) async {
    final rows = await db.getItems(
      userId: userId,
      category: category,
      limit: limit,
      offset: offset,
      search: search,
      sort: sort,
      desc: desc,
    );
    return rows
        .map(
          (r) => ItemModel(
            id: r.id,
            userId: r.userId,
            name: r.name,
            category: r.category,
            description: r.description,
            purchaseDate: r.purchaseDate,
            value: r.value,
            imagePath: r.imagePath,
          ),
        )
        .toList();
  }

  Future<int> add(ItemModel m) {
    return db.insertItem(
      ItemsCompanion.insert(
        userId: m.userId,
        name: m.name,
        category: m.category,
        description: Value(m.description),
        purchaseDate: Value(m.purchaseDate),
        value: Value(m.value),
        imagePath: Value(m.imagePath),
      ),
    );
  }

  Future<bool> update(ItemModel m) {
    return db.updateItem(
      Item(
        id: m.id,
        userId: m.userId,
        name: m.name,
        category: m.category,
        description: m.description,
        purchaseDate: m.purchaseDate,
        value: m.value,
        imagePath: m.imagePath,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<int> delete(int id) => db.deleteItem(id);
}
