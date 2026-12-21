import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/database/app_database.dart';
import 'core/theme/app_theme.dart';
import 'features/adhan/services/adhan_notification_service.dart';
import 'features/adhkar/screens/adhkar_detail_screen.dart';
import 'features/fajr_friends/screens/fajr_friends_screen.dart';
import 'features/hadith/screens/daily_hadith_screen.dart';
import 'features/prayer_times/services/prayer_calculation_service.dart';
import 'features/ramadan/services/hijri_ramadan_service.dart';
import 'features/sync/services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. تهيئة قاعدة البيانات المحلية (Offline-First)
  await AppDatabase.instance.database;

  // 2. تهيئة المنطقة الزمنية لليمن (Asia/Aden)
  PrayerCalculationService.initTimezone();

  // 3. تهيئة خدمة الأذان والتنبيهات المحلية
  await AdhanNotificationService.instance.initialize();

  // 4. تهيئة Supabase فقط إذا تم تمرير المفاتيح عبر --dart-define
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  const supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');
  if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
    await SyncService.initialize(
      supabaseUrl: supabaseUrl,
      supabaseAnonKey: supabaseAnonKey,
    );
  }

  runApp(const ZadAlMuslimApp());
}

class ZadAlMuslimApp extends StatefulWidget {
  const ZadAlMuslimApp({super.key});

  @override
  State<ZadAlMuslimApp> createState() => _ZadAlMuslimAppState();
}

class _ZadAlMuslimAppState extends State<ZadAlMuslimApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'زاد المسلم',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: HomeScreen(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // الإحداثيات الافتراضية (صنعاء - يمكن تغييرها لاحقاً من شاشة اختيار المدينة)
  final double _latitude = 15.3694;
  final double _longitude = 44.1910;
  final String _cityName = 'صنعاء، اليمن';
  final int _hijriOffset = 0;

  late PrayerCalculationResult _prayerTimes;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _recalculatePrayers();
  }

  void _recalculatePrayers() {
    _prayerTimes = PrayerCalculationService.calculate(
      latitude: _latitude,
      longitude: _longitude,
      date: DateTime.now(),
    );
  }

  String _formatTime(DateTime dt) {
    final hour24 = dt.hour;
    final period = hour24 >= 12 ? 'م' : 'ص';
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  Future<void> _syncNow() async {
    setState(() => _isSyncing = true);
    final result = await SyncService.instance.syncContent();
    if (!mounted) return;
    setState(() => _isSyncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
  }

  Future<void> _requestAndScheduleAdhan() async {
    final perms =
        await AdhanNotificationService.instance.checkAndRequestPermissions();
    if (!mounted) return;

    await AdhanNotificationService.instance.scheduleDailyPrayers(
      times: _prayerTimes,
      configs: const [
        PrayerAlertConfig(id: 1, prayerName: 'الفجر'),
        PrayerAlertConfig(id: 2, prayerName: 'الظهر'),
        PrayerAlertConfig(id: 3, prayerName: 'العصر'),
        PrayerAlertConfig(id: 4, prayerName: 'المغرب'),
        PrayerAlertConfig(id: 5, prayerName: 'العشاء'),
      ],
    );

    if (!mounted) return;
    final exactOk = perms['exact_alarms'] == true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          exactOk
              ? 'تم تفعيل وجدولة تنبيهات الأذان لجميع الصلوات.'
              : 'تمت الجدولة. يُنصح بتفعيل صلاحية التنبيهات الدقيقة من إعدادات الهاتف.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hijri = HijriRamadanService.getAdjustedHijriDate(
      dayOffset: _hijriOffset,
    );
    final isRamadan = HijriRamadanService.isRamadan(dayOffset: _hijriOffset);

    return Scaffold(
      appBar: AppBar(
        title: const Text('زاد المسلم'),
        actions: [
          IconButton(
            tooltip: 'مزامنة المحتوى',
            onPressed: _isSyncing ? null : _syncNow,
            icon: _isSyncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.sync),
          ),
          IconButton(
            tooltip: widget.isDarkMode ? 'الوضع النهاري' : 'الوضع الليلي',
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _syncNow,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            // بطاقة الموقع والتاريخ الهجري
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _cityName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} هـ',
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: _requestAndScheduleAdhan,
                      icon: const Icon(Icons.notifications_active, size: 18),
                      label: const Text('تفعيل الأذان'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // بطاقة مواقيت الصلاة الخمس والشروق
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'مواقيت الصلاة اليوم',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_prayerTimes.methodLabel} (${_prayerTimes.madhabLabel})',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                    const Divider(),
                    _prayerRow('الفجر', _formatTime(_prayerTimes.fajr)),
                    _prayerRow('الشروق', _formatTime(_prayerTimes.sunrise)),
                    _prayerRow('الظهر', _formatTime(_prayerTimes.dhuhr)),
                    _prayerRow('العصر', _formatTime(_prayerTimes.asr)),
                    _prayerRow('المغرب', _formatTime(_prayerTimes.maghrib)),
                    _prayerRow('العشاء', _formatTime(_prayerTimes.isha)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // بطاقة قسم رمضان (تظهر تلقائياً في شهر رمضان فقط)
            if (isRamadan) ...[
              Card(
                color: Theme.of(context).colorScheme.primary,
                child: ListTile(
                  leading: const Icon(Icons.nights_stay, color: Colors.amber),
                  title: Text(
                    'قسم رمضان المبارك — اليوم ${HijriRamadanService.currentRamadanDay(dayOffset: _hijriOffset)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'الإفطار: ${_formatTime(_prayerTimes.maghrib)} | الفجر: ${_formatTime(_prayerTimes.fajr)}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // شبكة التنقل الرئيسية للأقسام
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.3,
              children: [
                _menuTile(
                  context,
                  title: 'أذكار الصباح',
                  icon: Icons.wb_sunny,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdhkarDetailScreen(
                        title: 'أذكار الصباح',
                        categoryKey: 'morning',
                      ),
                    ),
                  ),
                ),
                _menuTile(
                  context,
                  title: 'أذكار المساء',
                  icon: Icons.dark_mode,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdhkarDetailScreen(
                        title: 'أذكار المساء',
                        categoryKey: 'evening',
                      ),
                    ),
                  ),
                ),
                _menuTile(
                  context,
                  title: 'حديث اليوم',
                  icon: Icons.menu_book,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DailyHadithScreen(),
                    ),
                  ),
                ),
                _menuTile(
                  context,
                  title: 'رفقاء الفجر',
                  icon: Icons.phone_in_talk,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FajrFriendsScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _prayerRow(String name, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontSize: 15)),
          Text(
            time,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _menuTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Card(
        margin: EdgeInsets.zero,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
