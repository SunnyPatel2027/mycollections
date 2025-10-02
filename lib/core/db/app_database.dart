import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get username => text().withLength(min:3,max:20).customConstraint('UNIQUE')();
  TextColumn get passwordHash => text()();
}

class Items extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer()();
  TextColumn get name => text().withLength(min:1,max:100)();
  TextColumn get category => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get purchaseDate => dateTime().nullable()();
  RealColumn get value => real().nullable()();
  TextColumn get imagePath => text().nullable()(); // URL from LocalStack
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables:[Users, Items])
class AppDatabase extends _$AppDatabase {
  AppDatabase._(QueryExecutor e): super(e);

  static Future<AppDatabase> create() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path,'mycollections.sqlite'));
    final db = AppDatabase._(NativeDatabase(file));

    // Seed items for categories if empty (userId=1 for demo)
    final any = await db.select(db.items).get();
    if (any.isEmpty){
      final cats = ['Books','Gadgets','Art','Tech'];
      for(final c in cats){
        await db.into(db.items).insert(ItemsCompanion.insert(userId:1,name:'$c Item 1',category:c,value: const Value(100)));
        await db.into(db.items).insert(ItemsCompanion.insert(userId:1,name:'$c Item 2',category:c,value: const Value(200)));
      }
    }
    return db;
  }

  @override int get schemaVersion => 1;

  // Users
  Future<User?> getUserByUsername(String username)=> (select(users)..where((t)=>t.username.equals(username))).getSingleOrNull();
  Future<int> insertUser(UsersCompanion data)=> into(users).insert(data);

  // Counts by category for specific user
  Stream<int> watchCountByCategory(String category, int userId){
    final cnt = items.id.count();
    final q = selectOnly(items)
      ..addColumns([cnt])
      ..where(items.category.equals(category) & items.userId.equals(userId));
    return q.watchSingle().map((r)=> r.read(cnt)??0);
  }

  // List items with pagination / filters
  Future<List<Item>> getItems({
    required int userId,
    String? category,
    int limit=20,
    int offset=0,
    String? search,
    String sort='date',
    bool desc=true
  }){
    final q = select(items)..where((t)=> t.userId.equals(userId));
    if(category!=null){ q.where((t)=> t.category.equals(category)); }
    if(search!=null && search.isNotEmpty){ q.where((t)=> t.name.like('%$search%')); }
    final mode = desc? OrderingMode.desc : OrderingMode.asc;
    if(sort=='name'){ q.orderBy([(t)=> OrderingTerm(expression: t.name, mode: mode)]); }
    else if(sort=='value'){ q.orderBy([(t)=> OrderingTerm(expression: t.value, mode: mode)]); }
    else { q.orderBy([(t)=> OrderingTerm(expression: t.createdAt, mode: mode)]); }
    q.limit(limit, offset: offset);
    return q.get();
  }

  // CRUD
  Future<int> insertItem(ItemsCompanion data)=> into(items).insert(data);
  Future<bool> updateItem(Item item)=> update(items).replace(item);
  Future<int> deleteItem(int id)=> (delete(items)..where((t)=>t.id.equals(id))).go();
}