import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';

import '../../../core/db/app_database.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/permissions.dart';
import '../../../core/utils/unfocus.dart';
import '../../../core/services/s3_localstack_service.dart';
import '../../../core/config/env.dart';
import '../../auth/bloc/auth_cubit.dart';
import '../../auth/bloc/auth_state.dart';
import '../data/items_repository.dart';
import '../data/item_model.dart';

class ItemFormScreen extends StatefulWidget {
  final Map<String, dynamic>? args;
  const ItemFormScreen({super.key, this.args});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String? _category;
  String _desc = '';
  String _value = '';
  DateTime _date = DateTime.now();
  String? _imageUrl;

  late final S3LocalstackService _s3;

  @override
  void initState() {
    super.initState();
    _s3 = S3LocalstackService(
      endpointBase:
          Env.endpointBase(), // real device: Env.endpointBase(overrideIp: 'YOUR_PC_IP')
      bucket: Env.bucket,
    );
  }

  Future<String?> _uploadToS3(XFile? picked) async {
    if (picked == null) return null;
    final file = File(picked.path);
    return _s3.uploadFile(file, keyPrefix: 'items');
  }

  @override
  Widget build(BuildContext context) {
    final db = context.read<AppDatabase>();
    final auth = context.read<AuthCubit>().state;
    final userId = auth is AuthSuccess ? auth.userId : 1;
    final editing = widget.args?['item'] as ItemModel?;
    final initialCategory = widget.args?['category'] as String?;

    if (editing != null) {
      _name = _name.isEmpty ? editing.name : _name;
      _category = _category ?? editing.category;
      _desc = _desc.isEmpty ? (editing.description ?? '') : _desc;
      _value = _value.isEmpty ? (editing.value?.toString() ?? '') : _value;
      _date = editing.purchaseDate ?? _date;
      _imageUrl = _imageUrl ?? editing.imagePath;
    } else {
      _category ??= initialCategory;
    }

    return UnfocusOnTap(
      child: Scaffold(
        appBar: AppBar(
          title: Text(editing == null ? 'Add Item' : 'Edit Item'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              children: [
                TextFormField(
                  initialValue: _name,
                  decoration: const InputDecoration(labelText: 'Item Name *'),
                  onChanged: (v) => _name = v,
                  validator: Validators.itemName,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  items: const ['Books', 'Gadgets', 'Art', 'Tech']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => _category = v,
                  decoration: const InputDecoration(labelText: 'Category *'),
                  validator: (v) => v == null ? 'Select a category' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _desc,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                  onChanged: (v) => _desc = v,
                  validator: Validators.description,
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Purchase Date: ${_date.toLocal().toIso8601String().split('T').first}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) setState(() => _date = d);
                  },
                ),
                TextFormField(
                  initialValue: _value,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Value (₹)'),
                  onChanged: (v) => _value = v,
                  validator: Validators.value,
                ),
                const SizedBox(height: 12),
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: _imageUrl == null
                      ? const Icon(Icons.image, size: 64, color: Colors.grey)
                      : Image.network(_imageUrl!, fit: BoxFit.cover),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        if (!await PermissionHelper.camera(context)) return;
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.camera,
                          imageQuality: 85,
                          maxWidth: 900,
                          maxHeight: 900,
                        );
                        final url = await _uploadToS3(picked);
                        setState(() => _imageUrl = url);
                      },
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Camera'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        if (!await PermissionHelper.photos(context)) return;
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 85,
                          maxWidth: 900,
                          maxHeight: 900,
                        );
                        final url = await _uploadToS3(picked);
                        setState(() => _imageUrl = url);
                      },
                      icon: const Icon(Icons.photo),
                      label: const Text('Gallery'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;
                          final repo = ItemsRepository(db);
                          final model = ItemModel(
                            id: editing?.id ?? 0,
                            userId: userId,
                            name: _name.trim(),
                            category: _category!,
                            description: _desc.trim().isEmpty
                                ? null
                                : _desc.trim(),
                            purchaseDate: _date,
                            value: _value.isEmpty
                                ? null
                                : double.tryParse(_value),
                            imagePath: _imageUrl,
                          );
                          if (editing == null) {
                            await repo.add(model);
                          } else {
                            await repo.update(model);
                          }
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                editing == null ? 'Item added' : 'Item updated',
                              ),
                            ),
                          );
                          context.pop(true);
                        },
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
