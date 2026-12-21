
import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';

class FajrFriendsScreen extends StatefulWidget {
  const FajrFriendsScreen({super.key});

  @override
  State<FajrFriendsScreen> createState() =>
      _FajrFriendsScreenState();
}

class _FajrFriendsScreenState extends State<FajrFriendsScreen> {
  List<Map<String, Object?>> _friends = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  Future<void> _loadFriends() async {
    final db = await AppDatabase.instance.database;

    final result = await db.query(
      'friends',
      orderBy: 'id DESC',
    );

    if (!mounted) return;

    setState(() {
      _friends = result;
      _loading = false;
    });
  }

  Future<void> _showFriendDialog({
    Map<String, Object?>? friend,
  }) async {
    final nameController = TextEditingController(
      text: friend?['name'] as String? ?? '',
    );

    final phoneController = TextEditingController(
      text: friend?['phone'] as String? ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              friend == null ? 'إضافة صديق' : 'تعديل بيانات الصديق',
            ),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم الصديق',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'أدخل اسم الصديق';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم الهاتف',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'أدخل رقم الهاتف';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        );
      },
    );

    if (result == true) {
      final db = await AppDatabase.instance.database;

      if (friend == null) {
        await db.insert('friends', {
          'name': nameController.text.trim(),
          'phone': phoneController.text.trim(),
          'enabled': 1,
        });
      } else {
        await db.update(
          'friends',
          {
            'name': nameController.text.trim(),
            'phone': phoneController.text.trim(),
          },
          where: 'id = ?',
          whereArgs: [friend['id']],
        );
      }

      await _loadFriends();
    }

    nameController.dispose();
    phoneController.dispose();
  }

  Future<void> _toggleFriend(
    Map<String, Object?> friend,
    bool enabled,
  ) async {
    final db = await AppDatabase.instance.database;

    await db.update(
      'friends',
      {'enabled': enabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [friend['id']],
    );

    await _loadFriends();
  }

  Future<void> _deleteFriend(
    Map<String, Object?> friend,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف الصديق'),
          content: Text(
            'هل تريد حذف ${friend['name']} من القائمة؟',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final db = await AppDatabase.instance.database;

      await db.delete(
        'friends',
        where: 'id = ?',
        whereArgs: [friend['id']],
      );

      await _loadFriends();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('أصدقاء الفجر'),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showFriendDialog(),
          icon: const Icon(Icons.person_add),
          label: const Text('إضافة صديق'),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _friends.isEmpty
                ? const Center(
                    child: Text(
                      'لم تضف أي صديق حتى الآن',
                      style: TextStyle(fontSize: 17),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _friends.length,
                    itemBuilder: (context, index) {
                      final friend = _friends[index];

                      final enabled =
                          (friend['enabled'] as int) == 1;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text(
                            friend['name'] as String,
                          ),
                          subtitle: Text(
                            friend['phone'] as String,
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                _showFriendDialog(
                                  friend: friend,
                                );
                              } else if (value == 'delete') {
                                _deleteFriend(friend);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('تعديل'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('حذف'),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          onTap: () => _toggleFriend(
                            friend,
                            !enabled,
                          ),
                          dense: false,
                          subtitleTextStyle: const TextStyle(
                            fontSize: 13,
                          ),
                          titleAlignment:
                              ListTileTitleAlignment.center,
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
