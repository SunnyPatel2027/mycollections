import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/format.dart';
import '../data/items_repository.dart';
import '../bloc/items_cubit.dart';
import '../bloc/items_state.dart';
import '../../../core/router/routes.dart';
import 'package:go_router/go_router.dart';
import '../../auth/bloc/auth_cubit.dart';
import '../../auth/bloc/auth_state.dart';
import '../../../core/utils/unfocus.dart';

class ItemsListScreen extends StatefulWidget {
  final String category;
  const ItemsListScreen({super.key, required this.category});

  @override
  State<ItemsListScreen> createState() => _ItemsListScreenState();
}

class _ItemsListScreenState extends State<ItemsListScreen> {
  late final ScrollController _scroll;
  final _searchCtrl = TextEditingController();
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _scroll = ScrollController();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 150) {
        context.read<ItemsCubit>().more();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  PreferredSizeWidget _buildAppBar(BuildContext pageCtx) {
    return AppBar(
      title: _searching
          ? TextField(
              controller: _searchCtrl,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search ${widget.category}...',
                border: InputBorder.none,
                suffixIcon: _searchCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          pageCtx.read<ItemsCubit>().clearSearch();
                          setState(() {});
                        },
                      ),
              ),
              onChanged: (v) {
                pageCtx.read<ItemsCubit>().search(v.trim());
                setState(() {});
              },
            )
          : Text(widget.category),
      actions: [
        if (!_searching)
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              setState(() => _searching = true);
            },
          )
        else
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              _searchCtrl.clear();
              await pageCtx.read<ItemsCubit>().clearSearch();
              setState(() => _searching = false);
            },
          ),
        PopupMenuButton<String>(
          onSelected: (v) {
            switch (v) {
              case 'date_desc':
                pageCtx.read<ItemsCubit>().sort('date', true);
                break;
              case 'name_asc':
                pageCtx.read<ItemsCubit>().sort('name', false);
                break;
              case 'value_desc':
                pageCtx.read<ItemsCubit>().sort('value', true);
                break;
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'date_desc',
              child: Text('Sort by Date (newest)'),
            ),
            PopupMenuItem(value: 'name_asc', child: Text('Sort by Name (A-Z)')),
            PopupMenuItem(
              value: 'value_desc',
              child: Text('Sort by Value (High-Low)'),
            ),
          ],
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(24),
        child: BlocBuilder<ItemsCubit, ItemsState>(
          builder: (c, s) {
            final count = s is ItemsLoaded ? s.items.length : 0;
            final q = s is ItemsLoaded ? (s.q ?? '') : '';
            return Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.inventory_2, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Items: $count',
                    style: const TextStyle(color: Colors.white),
                  ),
                  if (q.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      '• "$q"',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();
    final repo = ItemsRepository(db);
    final auth = context.read<AuthCubit>().state;
    final userStateId = auth is AuthSuccess ? auth.userId : 1;

    return BlocProvider(
      create: (_) =>
          ItemsCubit(repo: repo, userId: userStateId, category: widget.category)
            ..load(),
      child: Builder(
        builder: (ctx) {
          return UnfocusOnTap(
            child: Scaffold(
              appBar: _buildAppBar(ctx),
              floatingActionButton: FloatingActionButton(
                onPressed: () async {
                  final res = await ctx.push(
                    Routes.itemForm,
                    extra: {'category': widget.category},
                  );
                  if (res == true && ctx.mounted) {
                    ctx.read<ItemsCubit>().load();
                  }
                },
                child: const Icon(Icons.add),
              ),
              body: BlocBuilder<ItemsCubit, ItemsState>(
                builder: (ctx, s) {
                  if (s is ItemsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (s is ItemsError) return Center(child: Text(s.message));
                  if (s is! ItemsLoaded) return const SizedBox();
                  final data = s;
                  final items = data.items;
                  if (items.isEmpty) {
                    return const Center(child: Text('No items'));
                  }
                  return RefreshIndicator(
                    onRefresh: () => ctx.read<ItemsCubit>().load(),
                    child: ListView.builder(
                      controller: _scroll,
                      itemCount: items.length + (data.hasMore ? 1 : 0),
                      itemBuilder: (_, i) {
                        if (i >= items.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final it = items[i];
                        final path = it.imagePath;
                        Widget leading;
                        if (path != null && path.startsWith('http')) {
                          leading = Image.network(
                            path,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          );
                        } else if (path != null && File(path).existsSync()) {
                          leading = Image.file(
                            File(path),
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          );
                        } else {
                          leading = const Icon(Icons.image, color: Colors.red);
                        }
                        return Card(
                          child: ListTile(
                            leading: leading,
                            title: Text(it.name),
                            subtitle: Text(
                              '${Fromator.money(it.value)} • ${Fromator.date(it.purchaseDate)}',
                            ),
                            onTap: () async {
                              final res = await ctx.push(
                                Routes.itemForm,
                                extra: {'category': it.category, 'item': it},
                              );
                              if (res == true && ctx.mounted) {
                                ctx.read<ItemsCubit>().load();
                              }
                            },
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final ok = await showDialog<bool>(
                                  context: ctx,
                                  builder: (_) => AlertDialog(
                                    title: const Text('Delete item?'),
                                    content: Text(
                                      'This will remove "${it.name}".',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                                if (ok == true) {
                                  await ctx.read<ItemsCubit>().remove(it.id);
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
