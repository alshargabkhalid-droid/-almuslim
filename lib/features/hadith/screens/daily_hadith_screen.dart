
import 'package:flutter/material.dart';

class DailyHadithScreen extends StatelessWidget {
  const DailyHadithScreen({super.key});

  static const List<Map<String, String>> _hadiths = [
    {
      'text': 'إنما الأعمال بالنيات، وإنما لكل امرئ ما نوى.',
      'source': 'صحيح البخاري وصحيح مسلم',
      'explanation':
          'الأعمال تُقبل وتُقيّم بحسب النية التي يقصدها الإنسان.',
      'benefit':
          'احرص على إخلاص النية لله في أعمالك اليومية.',
    },
    {
      'text': 'من كان يؤمن بالله واليوم الآخر فليقل خيرًا أو ليصمت.',
      'source': 'صحيح البخاري وصحيح مسلم',
      'explanation':
          'يدعو الحديث إلى حفظ اللسان وعدم قول ما لا فائدة فيه.',
      'benefit':
          'فكر قبل أن تتكلم، واجعل كلامك نافعًا.',
    },
    {
      'text': 'لا يؤمن أحدكم حتى يحب لأخيه ما يحب لنفسه.',
      'source': 'صحيح البخاري وصحيح مسلم',
      'explanation':
          'من كمال الإيمان أن تحب الخير للآخرين كما تحبه لنفسك.',
      'benefit':
          'عامل الناس بالخير الذي تحب أن يعاملوك به.',
    },
    {
      'text': 'الكلمة الطيبة صدقة.',
      'source': 'صحيح البخاري وصحيح مسلم',
      'explanation':
          'الكلام الحسن الذي يدخل السرور على الناس له أجر الصدقة.',
      'benefit':
          'احرص على طيب الكلام ولين المعاملة.',
    },
    {
      'text': 'يسروا ولا تعسروا، وبشروا ولا تنفروا.',
      'source': 'صحيح البخاري وصحيح مسلم',
      'explanation':
          'يدعو النبي صلى الله عليه وسلم إلى التيسير في التعامل والدعوة.',
      'benefit':
          'كن سببًا في تيسير الأمور على الآخرين.',
    },
  ];

  Map<String, String> get _todayHadith {
    final day = DateTime.now().difference(
      DateTime(DateTime.now().year, 1, 1),
    ).inDays;

    return _hadiths[day % _hadiths.length];
  }

  @override
  Widget build(BuildContext context) {
    final hadith = _todayHadith;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('حديث اليوم'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const SizedBox(height: 12),
            const Icon(
              Icons.menu_book_rounded,
              size: 58,
              color: Color(0xFF176B50),
            ),
            const SizedBox(height: 16),
            const Text(
              'من هدي النبي صلى الله عليه وسلم',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'نص الحديث',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF176B50),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      hadith['text']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 23,
                        height: 2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'المصدر: ${hadith['source']}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'الشرح المبسط',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF176B50),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      hadith['explanation']!,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'فائدة اليوم',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF176B50),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      hadith['benefit']!,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
