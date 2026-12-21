
import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';

class AdhkarDetailScreen extends StatefulWidget {
  final String title;
  final String categoryKey;

  const AdhkarDetailScreen({
    super.key,
    required this.title,
    required this.categoryKey,
  });

  @override
  State<AdhkarDetailScreen> createState() =>
      _AdhkarDetailScreenState();
}

class _AdhkarDetailScreenState
    extends State<AdhkarDetailScreen> {
  late Future<List<Map<String, Object?>>> _adhkarFuture;

  final Map<int, int> _remainingCounts = {};

  @override
  void initState() {
    super.initState();
    _loadAdhkar();
  }

  void _loadAdhkar() {
    _adhkarFuture = _getAdhkar();
  }

  Future<List<Map<String, Object?>>> _getAdhkar() async {
    final database = await AppDatabase.instance.database;

    return database.query(
      'adhkar',
      where: 'category = ?',
      whereArgs: [widget.categoryKey],
      orderBy: 'id ASC',
    );
  }

  void _decreaseCount(int id, int originalCount) {
    setState(() {
      final current = _remainingCounts[id] ?? originalCount;

      if (current > 0) {
        _remainingCounts[id] = current - 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
        ),
        body: FutureBuilder<List<Map<String, Object?>>>(
          future: _adhkarFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text('حدث خطأ أثناء تحميل الأذكار'),
              );
            }

            final adhkar = snapshot.data ?? [];

            if (adhkar.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'لا توجد أذكار مضافة حاليًا.\n'
                    'يمكن إضافة الأذكار لاحقًا إلى قاعدة البيانات.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17),
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: adhkar.length,
              itemBuilder: (context, index) {
                final item = adhkar[index];

                final id = item['id'] as int;
                final content = item['content'] as String;
                final originalCount = item['count'] as int;

                final remaining =
                    _remainingCounts[id] ?? originalCount;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          content,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            height: 1.9,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              remaining == 0
                                  ? 'اكتمل الذكر'
                                  : 'المتبقي: $remaining',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            FilledButton(
                              onPressed: remaining == 0
                                  ? null
                                  : () => _decreaseCount(
                                        id,
                                        originalCount,
                                      ),
                              child: const Text('تسبيح'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
