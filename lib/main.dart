// PackageYar PRO Flutter application
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'data/packageyar_database.dart';

void main() => runApp(const PackageYarApp());

bool _lightPalette = false;
Color get ink => _lightPalette ? const Color(0xFFF2F5FA) : const Color(0xFF243650);
Color get panel => _lightPalette ? const Color(0xFFFFFFFF) : const Color(0xFF17243A);
Color get panel2 => _lightPalette ? const Color(0xFFF7F9FC) : const Color(0xFF1D2D47);
Color get champagne => _lightPalette ? const Color(0xFF9A6B18) : const Color(0xFFE3C77A);
Color get softText => _lightPalette ? const Color(0xFF647084) : const Color(0xFFAAB5CA);
Color get line => _lightPalette ? const Color(0xFFDCE3ED) : const Color(0xFF344765);
Color get green => _lightPalette ? const Color(0xFF16845D) : const Color(0xFF65C7A2);

class PackageYarApp extends StatefulWidget {
  const PackageYarApp({super.key});
  @override
  State<PackageYarApp> createState() => _PackageYarAppState();
}

class _PackageYarAppState extends State<PackageYarApp> with WidgetsBindingObserver {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('app_theme_mode') ?? 'dark';
    if (!mounted) return;
    setState(() => _themeMode = _modeFromString(saved));
    _syncPalette();
  }

  ThemeMode _modeFromString(String value) {
    switch (value) {
      case 'light': return ThemeMode.light;
      case 'system': return ThemeMode.system;
      default: return ThemeMode.dark;
    }
  }

  String _modeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light: return 'light';
      case ThemeMode.system: return 'system';
      case ThemeMode.dark: return 'dark';
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    _syncPalette();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_theme_mode', _modeToString(mode));
  }

  void _syncPalette() {
    final brightness = _themeMode == ThemeMode.system
        ? WidgetsBinding.instance.platformDispatcher.platformBrightness
        : (_themeMode == ThemeMode.light ? Brightness.light : Brightness.dark);
    _lightPalette = brightness == Brightness.light;
  }

  @override
  void didChangePlatformBrightness() {
    if (_themeMode == ThemeMode.system) {
      setState(_syncPalette);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  ThemeData _buildTheme(Brightness brightness) {
    final light = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: light ? const Color(0xFF9A6B18) : const Color(0xFFE3C77A),
      brightness: brightness,
      surface: light ? const Color(0xFFFFFFFF) : const Color(0xFF0E172B),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: light ? const Color(0xFFF2F5FA) : const Color(0xFF2A3D5C),
      colorScheme: scheme.copyWith(
        primary: light ? const Color(0xFF9A6B18) : const Color(0xFFE3C77A),
        secondary: light ? const Color(0xFF9A6B18) : const Color(0xFFE3C77A),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: light ? const Color(0xFFF2F5FA) : const Color(0xFF2A3D5C),
        foregroundColor: light ? const Color(0xFF17253E) : Colors.white,
        centerTitle: false,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: light ? const Color(0xFFFFFFFF) : const Color(0xFF0E172B),
        indicatorColor: (light ? const Color(0xFF9A6B18) : const Color(0xFFE3C77A)).withValues(alpha: .16),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(
          color: light ? const Color(0xFF334155) : const Color(0xFFAAB5CA),
          fontSize: 11,
        )),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: light ? const Color(0xFFFFFFFF) : const Color(0xFF0E172B),
        hintStyle: TextStyle(color: light ? const Color(0xFF647084) : const Color(0xFFAAB5CA), fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: light ? const Color(0xFFDCE3ED) : const Color(0xFF344765)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: light ? const Color(0xFFDCE3ED) : const Color(0xFF344765)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: light ? const Color(0xFF9A6B18) : const Color(0xFFE3C77A), width: 1.3),
        ),
      ),
      cardColor: light ? const Color(0xFFFFFFFF) : const Color(0xFF0E172B),
      dividerColor: light ? const Color(0xFFDCE3ED) : const Color(0xFF344765),
    );
  }

  @override
  Widget build(BuildContext context) {
    _syncPalette();
    return MaterialApp(
      title: 'پکیج‌یار PRO',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _themeMode,
      home: MainShell(
        themeMode: _themeMode,
        onThemeChanged: _setThemeMode,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  const MainShell({super.key, required this.themeMode, required this.onThemeChanged});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  List<Widget> get pages => [
    HomeScreen(onOpen: openFeature, onSearch: () => setState(() => index = 1)),
    const ErrorSearchScreen(),
    const HistoryScreen(),
    ProfileScreen(themeMode: widget.themeMode, onThemeChanged: widget.onThemeChanged),
  ];

  void openFeature(Feature feature) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => feature.tag == 'دستیار صوتی'
          ? const VoiceAssistantScreen()
          : FeatureScreen(feature: feature),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(index: index, children: pages),
        bottomNavigationBar: NavigationBar(
          height: 70,
          backgroundColor: panel,
          indicatorColor: champagne.withValues(alpha: .16),
          selectedIndex: index,
          onDestinationSelected: (value) => setState(() => index = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'خانه'),
            NavigationDestination(icon: Icon(Icons.search_rounded), selectedIcon: Icon(Icons.manage_search_rounded), label: 'جستجوی خطا'),
            NavigationDestination(icon: Icon(Icons.history_rounded), selectedIcon: Icon(Icons.history), label: 'سوابق'),
            NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'پروفایل'),
          ],
        ),
      ),
    );
  }
}

class Feature {
  final String title;
  final String subtitle;
  final IconData icon;
  final String tag;
  const Feature(this.title, this.subtitle, this.icon, this.tag);
}

const List<Feature> features = [
  Feature('انتخاب برند و مدل', 'دسترسی به اطلاعات اختصاصی هر دستگاه', Icons.grid_view_rounded, 'بانک دستگاه‌ها'),
  Feature('راهنمای قطعات', 'شناخت، تست و بررسی قطعات پکیج', Icons.handyman_outlined, 'قطعات'),
  Feature('نقشه و شماتیک برد', 'مسیرها و بخش‌های مدار الکترونیکی', Icons.memory_rounded, 'تعمیر برد'),
  Feature('آموزش تصویری', 'آموزش‌های مرحله‌به‌مرحله تعمیراتی', Icons.play_circle_outline_rounded, 'آموزش'),
  Feature('ابزارهای محاسباتی', 'محاسبات کاربردی و ابزار اندازه‌گیری', Icons.calculate_outlined, 'ابزار'),
  Feature('علاقه‌مندی‌ها', 'دسترسی سریع به موارد ذخیره‌شده', Icons.bookmark_border_rounded, 'ذخیره‌ها'),
  Feature('ثبت گزارش تعمیر', 'ثبت جزئیات و نتیجه هر سرویس', Icons.note_add_outlined, 'گزارش کار'),
  Feature('تست و اندازه‌گیری', 'راهنمای ابزار و روش‌های سنجش', Icons.tune_rounded, 'اندازه‌گیری'),
  Feature('دستیار صوتی', 'جستجو و راهنمای صوتی فارسی و انگلیسی', Icons.record_voice_over_rounded, 'دستیار صوتی'),
  Feature('منابع فنی', 'مراجع و مستندات قابل استناد', Icons.library_books_outlined, 'مستندات'),
  Feature('پنل مدیریت', 'مدیریت و انتشار محتوای بانک', Icons.admin_panel_settings_outlined, 'مدیریت محتوا'),
];

class HomeScreen extends StatelessWidget {
  final ValueChanged<Feature> onOpen;
  final VoidCallback onSearch;
  const HomeScreen({super.key, required this.onOpen, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _HomeHeader()),
          SliverToBoxAdapter(child: _HeroCard(onTap: () => onOpen(const Feature(
            'عیب‌یابی هوشمند', 'تشخیص مرحله‌ای ایراد دستگاه', Icons.psychology_alt_rounded, 'عیب‌یابی',
          )))),
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: _SearchLauncher(onTap: onSearch),
          )),
          SliverToBoxAdapter(child: _SectionHeading(title: 'دسترسی سریع', action: 'همه بخش‌ها')),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _FeatureCard(feature: features[i], onTap: () => onOpen(features[i])),
                childCount: features.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 11,
                crossAxisSpacing: 11,
                childAspectRatio: 1.36,
              ),
            ),
          ),
          SliverToBoxAdapter(child: _SectionHeading(title: 'وضعیت بانک اطلاعات', action: 'آفلاین')),
          SliverToBoxAdapter(child: _DatabaseStatusCard()),
          const SliverToBoxAdapter(child: SizedBox(height: 22)),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 17, 20, 18),
    child: Row(children: [
      Container(
        width: 46, height: 46,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [champagne, Color(0xFF9B7940)]),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(Icons.local_fire_department_rounded, color: ink, size: 29),
      ),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('پکیج‌یار', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.5)),
        Text('دستیار تخصصی تعمیرکاران', style: TextStyle(color: softText, fontSize: 11)),
      ])),
      IconButton(
        onPressed: () => _message(context, 'اعلان‌ها', 'در حال حاضر اعلان جدیدی وجود ندارد.'),
        icon: Icon(Icons.notifications_none_rounded, color: champagne),
        style: IconButton.styleFrom(backgroundColor: panel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      ),
    ]),
  );
}

class _HeroCard extends StatelessWidget {
  final VoidCallback onTap;
  const _HeroCard({required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 18),
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topRight, end: Alignment.bottomLeft,
        colors: [Color(0xFF17253E), Color(0xFF0E172B), Color(0xFF0E172B)],
      ),
      borderRadius: BorderRadius.circular(23),
      border: Border.all(color: champagne.withValues(alpha: .38)),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 18, offset: const Offset(0, 8))],
    ),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(color: champagne.withValues(alpha: .13), borderRadius: BorderRadius.circular(8)),
          child: Text('SMART DIAGNOSIS', style: TextStyle(color: champagne, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .7)),
        ),
        const SizedBox(height: 12),
        Text('عیب‌یابی هوشمند', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text('از نشانه خرابی تا مسیر بررسی و تعمیر', style: TextStyle(color: Color(0xFFC0CADD), fontSize: 11, height: 1.6)),
        const SizedBox(height: 15),
        FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: champagne, foregroundColor: ink,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          ),
          child: Text('شروع عیب‌یابی', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ),
      ])),
      const SizedBox(width: 8),
      Container(
        width: 83, height: 100,
        decoration: BoxDecoration(
          color: champagne.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: champagne.withValues(alpha: .18)),
        ),
        child: Icon(Icons.settings_suggest_rounded, size: 54, color: champagne),
      ),
    ]),
  );
}

class _SearchLauncher extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchLauncher({required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
      child: Row(children: [
        Icon(Icons.search_rounded, color: champagne),
        SizedBox(width: 11),
        Expanded(child: Text('جستجوی برند، مدل یا کد خطا...', style: TextStyle(color: softText, fontSize: 12))),
        Icon(Icons.arrow_back_ios_new_rounded, color: softText, size: 14),
      ]),
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String action;
  const _SectionHeading({required this.title, required this.action});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
    child: Row(children: [
      Expanded(child: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
      Text(action, style: TextStyle(color: champagne, fontSize: 10, fontWeight: FontWeight.w600)),
    ]),
  );
}

class _FeatureCard extends StatelessWidget {
  final Feature feature;
  final VoidCallback onTap;
  const _FeatureCard({required this.feature, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    // Keep the cards navy in both themes; lift the light-theme shade slightly.
    color: _lightPalette ? const Color(0xFF1A2944) : const Color(0xFF101A30),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: champagne.withValues(alpha: _lightPalette ? .36 : .28), width: 1.0),
          boxShadow: [
            // A cool navy-blue glow replaces the yellow cast in dark mode.
            BoxShadow(
              color: const Color(0xFF496A9A).withValues(alpha: _lightPalette ? .12 : .20),
              blurRadius: 15,
              spreadRadius: 0.4,
              offset: const Offset(0, 0),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: .14),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 39, height: 39,
              decoration: BoxDecoration(
                color: champagne.withValues(alpha: _lightPalette ? .15 : .10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(feature.icon, color: champagne, size: 22),
            ),
            const Spacer(),
            Icon(Icons.arrow_outward_rounded, color: const Color(0xFFD8E2F2), size: 15),
          ]),
          const Spacer(),
          Text(feature.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 12, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(feature.tag, style: const TextStyle(color: Color(0xFFD3DEEF), fontSize: 10, fontWeight: FontWeight.w500)),
        ]),
      ),
    ),
  );
}

class _DatabaseStatusCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(18, 11, 18, 0),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
    child: Row(children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: green.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.cloud_done_outlined, color: green)),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ساختار آماده دریافت بانک آفلاین', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text('اطلاعات فنی پس از بررسی منبع بارگذاری می‌شوند.', style: TextStyle(color: softText, fontSize: 10)),
      ])),
      Icon(Icons.chevron_left_rounded, color: softText),
    ]),
  );
}

const List<String> packageBrands = [
  'BUTAN بوتان',
  'IRANRADIATOR ایران رادیاتور',
  'LORCH لورچ',
  'ISATIS ایساتیس',
  'AIRFEL',
  'BAYMAK بایماک',
  'FALKE فالکه',
  'SILVER ALZAN سیلور الزان',
  'MERCURY مرکوری',
  'DUO THERM',
  'RAY INTERNATIONAL',
  'FONDITAL فوندیتال',
  'UNICAL یونیکال',
  'SAUNIER DUVAL سونیه دوال',
  'BAYKAN بایکان',
  'BYKAN VISTA',
  'ZASS زاس',
  'NOVAFLORIDA نوافلوریدا',
  'POLAR پلاد',
  'TACHI تاچی',
  'GOLDIRAN گلدیران',
  'BOSCH بوش',
  'FERROLI فرولی',
  'BARRELLI بارلی',
  'ARISTON آریستون',
  'مکس لیت، پلاتینکس',
  'سونیه دوال',
  'LAMBERT لامبرت',
  'DEMRAD دمرد',
  'ITALTERM ایتال ترم',
  'DEOTERM دئوترم',
  'MEGATERM (گروه مگا) و ری',
  'مگاترم (گروه مکروری)',
  'CHAUFFAGEKAR شوفاژکار',
  'E.C.A',
  'RADIANT رادیانت',
  'MARS مارس',
  'NAVIEN ناوین',
  'VAILLANT وایلات',
  'BIYCAN بایکان',
  'IMERGAS ایمرگاز',
  'BAXI باکسی',
  'GEOMAT گئومات',
  'MISHEN میشن',
  'CHAPPEE شاپه',
  'GARMIRAN گرمیران',
  'ALEXIA الکسیا',
  'Roca روکا',
  'CLASS کلاس',
  'ALZAN الزان',
  'NOTA نوتا',
  'VIESSMANN ویسمن',
  'DEMIRDOKUM دمیر دوکوم',
  'AMATIS آماتیس',
  'WESTEN وستن',
];

String _statusLabelForEntry(Map<String, dynamic> entry) {
  final status = (entry['status'] ?? '').toString();
  if (status == 'verified_from_official_source' ||
      status == 'verified_from_official_manual') {
    return 'مطابقت داده‌شده با دفترچه سازنده';
  }
  if (status == 'community_reference_conflict') {
    return 'منبع غیررسمی؛ دارای تعارض در مدل یا شرح';
  }
  if (status == 'community_reference') {
    return 'تجربه تعمیرکاران و منابع غیررسمی';
  }
  if (status == 'needs_technical_review') return 'نیازمند تطبیق فنی';
  if (status == 'needs_review') return 'نیازمند بازبینی منبع';
  return 'وضعیت منبع نامشخص';
}

bool _isCommunityReference(Map<String, dynamic> entry) {
  final status = (entry['status'] ?? '').toString();
  return status.startsWith('community_reference') ||
      entry['source_class'] == 'technician_and_unofficial' ||
      entry['source_class'] == 'community_conflict';
}

Color _communityWarningColor() =>
    _lightPalette ? const Color(0xFFB42318) : const Color(0xFFFF7777);

void _showCommunitySourceInfo(
    BuildContext context, Map<String, dynamic> entry) {
  final urls = (entry['community_reference_urls'] as List? ?? [])
      .map((value) => value.toString())
      .where((value) => value.isNotEmpty)
      .toList();
  showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: _lightPalette
                ? [const Color(0xF2F7FAFF), const Color(0xE8E8EEF7)]
                : [const Color(0xE82A3B55), const Color(0xE8111D31)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: _communityWarningColor().withValues(alpha: .55)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .24),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.info_outline_rounded,
                    color: _communityWarningColor(), size: 25),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    (entry['status'] == 'community_reference_conflict'
                        ? 'منابع غیررسمی؛ اختلاف یا ابهام ثبت‌شده'
                        : 'تجربه تعمیرکاران و منابع غیررسمی'),
                    style: TextStyle(
                      color: _communityWarningColor(),
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              Text(
                (entry['community_notice'] ??
                        'این اطلاعات از منابع غیررسمی گردآوری شده و تأییدیه سازنده نیست.')
                    .toString(),
                style: TextStyle(
                    color: _lightPalette
                        ? const Color(0xFF263449)
                        : const Color(0xFFF2E8E8),
                    height: 1.8,
                    fontSize: 13),
              ),
              if ((entry['community_procedure_note'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  entry['community_procedure_note'].toString(),
                  style: TextStyle(
                    color: _communityWarningColor(),
                    height: 1.65,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if ((entry['community_confidence'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'درجه اطمینان این مرجع: ${entry['community_confidence']}',
                  style: TextStyle(
                    color: _communityWarningColor(),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if ((entry['community_conflict_reason'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  entry['community_conflict_reason'].toString(),
                  style: TextStyle(
                    color: _communityWarningColor(),
                    fontWeight: FontWeight.w700,
                    height: 1.7,
                    fontSize: 12,
                  ),
                ),
              ],
              if ((entry['source_title'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 14),
                Text('منبع استخراج: ${entry['source_title']}',
                    style: TextStyle(color: softText, fontSize: 11)),
              ],
              if ((entry['source_page'] ?? '').toString().isNotEmpty)
                Text('شناسه/صفحه منبع: ${entry['source_page']}',
                    style: TextStyle(color: softText, fontSize: 11)),
              if (urls.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('منابع تکمیلی برای مقایسه',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                for (final url in urls)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: SelectableText(url,
                        style: TextStyle(
                            color: _communityWarningColor(), fontSize: 10)),
                  ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: champagne,
                    foregroundColor: ink,
                  ),
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('متوجه شدم'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _communitySourceButton(
    BuildContext context, Map<String, dynamic> entry) {
  if (!_isCommunityReference(entry)) return const SizedBox.shrink();
  final conflict = entry['status'] == 'community_reference_conflict';
  return Align(
    alignment: Alignment.centerRight,
    child: TextButton.icon(
      onPressed: () => _showCommunitySourceInfo(context, entry),
      icon: Icon(Icons.info_outline_rounded,
          size: 16, color: _communityWarningColor()),
      label: Text(
        conflict
            ? 'منبع غیررسمی؛ اختلاف منابع یا مدل'
            : 'درباره منبع غیررسمی این اطلاعات',
        style: TextStyle(
          color: _communityWarningColor(),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class ErrorSearchScreen extends StatefulWidget {
  const ErrorSearchScreen({super.key});
  @override
  State<ErrorSearchScreen> createState() => _ErrorSearchScreenState();
}

class _ErrorSearchScreenState extends State<ErrorSearchScreen> {
  final controller = TextEditingController();
  late final Future<PackageYarDatabase> _databaseFuture;
  String category = 'همه';

  @override
  void initState() {
    super.initState();
    _databaseFuture = PackageYarDatabase.load();
  }

  void _showErrorDetails(Map<String, dynamic> entry) {
    final causes = (entry['possible_causes'] as List? ?? []).join('، ');
    final checks = (entry['safe_checks'] as List? ?? []).join('\n• ');
    final technician = (entry['technician_checks'] as List? ?? []).join('\n• ');
    final explanationStyle = TextStyle(
      color: _isCommunityReference(entry) ? _communityWarningColor() : null,
      fontWeight: _isCommunityReference(entry) ? FontWeight.w600 : FontWeight.normal,
      height: 1.65,
    );
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${entry['brand'] ?? ''} - ${entry['code'] ?? ''}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                entry['summary']?.toString() ?? '',
                style: TextStyle(
                  color: _isCommunityReference(entry)
                      ? _communityWarningColor()
                      : null,
                  fontWeight: _isCommunityReference(entry)
                      ? FontWeight.w700
                      : FontWeight.normal,
                ),
              ),
              if (_isCommunityReference(entry)) ...[
                const SizedBox(height: 8),
                _communitySourceButton(context, entry),
              ],
              if (causes.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('علت‌های احتمالی', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(causes, style: explanationStyle),
              ],
              if (checks.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('بررسی‌های ایمن', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('• $checks', style: explanationStyle),
              ],
              if (technician.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('بررسی تکنسین', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('• $technician', style: explanationStyle),
              ],
              if ((entry['safety'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('نکته ایمنی', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(entry['safety'].toString()),
              ],
              if ((entry['source_title'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('منبع: ${entry['source_title']}'),
                if ((entry['source_page'] ?? '').toString().isNotEmpty)
                  Text(entry['source_page'].toString()),
                Text('وضعیت: ${_statusLabelForEntry(entry)}'),
              ],
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('بستن'))],
      ),
    );
  }
  final stt.SpeechToText _voiceSearch = stt.SpeechToText();
  bool _voiceSearchListening = false;
  final categories = ['همه', ...packageBrands];

  Future<void> _startVoiceSearch() async {
    final available = await _voiceSearch.initialize(
      onStatus: (status) { if (mounted) setState(() => _voiceSearchListening = status == 'listening'); },
      onError: (_) { if (mounted) setState(() => _voiceSearchListening = false); },
    );
    if (!available) { if (mounted) _message(context, 'جستجوی صوتی', 'موتور تشخیص گفتار روی این دستگاه در دسترس نیست.'); return; }
    if (_voiceSearchListening) { await _voiceSearch.stop(); return; }
    setState(() => _voiceSearchListening = true);
    await _voiceSearch.listen(
      localeId: 'fa-IR',
      listenFor: const Duration(seconds: 30),
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          controller.text = result.recognizedWords;
          controller.selection = TextSelection.collapsed(offset: controller.text.length);
        });
      },
    );
  }
  @override
  void dispose() { controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _PageHeader(title: 'جستجوی کد خطا', subtitle: 'کد خطا، برند یا مدل دستگاه را وارد کنید.'),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
        child: TextField(
          controller: controller,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'مثلاً E01 یا کد خطا...',
            prefixIcon: Icon(Icons.search_rounded, color: champagne),
            suffixIcon: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(onPressed: _startVoiceSearch, tooltip: 'جستجوی صوتی فارسی', icon: Icon(_voiceSearchListening ? Icons.mic : Icons.mic_none_rounded, color: _voiceSearchListening ? const Color(0xFFB94C4C) : champagne)),
            IconButton(onPressed: () { controller.clear(); setState(() {}); }, icon: Icon(Icons.close_rounded, color: softText)),
          ]),
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => setState(() {}),
        ),
      ),
      SizedBox(
        height: 39,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final selected = category == categories[i];
            return ChoiceChip(
              label: Text(categories[i], style: TextStyle(fontSize: 11, color: selected ? ink : softText)),
              selected: selected,
              onSelected: (_) => setState(() => category = categories[i]),
              selectedColor: champagne,
              backgroundColor: panel,
              side: BorderSide(color: selected ? champagne : line),
              showCheckmark: false,
            );
          },
        ),
      ),
      Expanded(
        child: FutureBuilder<PackageYarDatabase>(
          future: _databaseFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(child: Text('بارگذاری بانک اطلاعاتی ناموفق بود: ${snapshot.error ?? ''}'));
            }
            final results = snapshot.data!.searchErrors(query: controller.text, brand: category).take(250).toList();
            if (results.isEmpty) {
              return Center(child: Text(controller.text.trim().isEmpty
                  ? 'برای نمایش کدها، یک برند انتخاب کنید یا کد خطا را جستجو کنید.'
                  : 'موردی در بانک اطلاعاتی برای این جستجو پیدا نشد.',
                textAlign: TextAlign.center, style: TextStyle(color: softText)));
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              itemCount: results.length,
              separatorBuilder: (_, __) => const SizedBox(height: 9),
              itemBuilder: (context, index) {
                final entry = results[index];
                final models = (entry['models'] as List? ?? []).join('، ');
                return Card(
                  color: panel,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: line),
                  ),
                  child: ListTile(
                    onTap: () => _showErrorDetails(entry),
                    title: Text('${entry['code'] ?? ''}  •  ${entry['brand'] ?? ''}',
                      style: TextStyle(color: champagne, fontWeight: FontWeight.bold)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          entry['summary']?.toString() ?? '',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _isCommunityReference(entry)
                                ? _communityWarningColor()
                                : null,
                            fontWeight: _isCommunityReference(entry)
                                ? FontWeight.w700
                                : FontWeight.normal,
                          ),
                        ),
                        if (_isCommunityReference(entry))
                          _communitySourceButton(context, entry),
                        if (models.isNotEmpty) Text('مدل: $models',
                          style: TextStyle(color: softText, fontSize: 10)),
                        Text('وضعیت منبع: ${_statusLabelForEntry(entry)}',
                          style: TextStyle(color: softText, fontSize: 10)),
                      ]),
                    ),
                    trailing: Icon(Icons.chevron_left, color: champagne),
                  ),
                );
              },
            );
          },
        ),
      ),
    ]),
  );
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _PageHeader(title: 'سوابق تعمیرات', subtitle: 'گزارش‌ها و پرونده‌های ثبت‌شده شما'),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
        child: Row(children: [
          const Expanded(child: Text('پرونده‌های من', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
          FilledButton.icon(
            onPressed: () => _message(context, 'ثبت تعمیر جدید', 'فرم ثبت گزارش تعمیر در مرحله بعدی طراحی تکمیل می‌شود.'),
            icon: Icon(Icons.add, size: 17),
            label: Text('ثبت جدید', style: TextStyle(fontSize: 11)),
            style: FilledButton.styleFrom(backgroundColor: champagne, foregroundColor: ink),
          ),
        ]),
      ),
      Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.folder_open_rounded, color: champagne, size: 54),
        SizedBox(height: 13),
        Text('هنوز گزارشی ثبت نشده است', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        SizedBox(height: 6),
        Text('پس از ثبت اولین تعمیر، سوابق اینجا نمایش داده می‌شوند.', style: TextStyle(color: softText, fontSize: 11)),
      ]))),
    ]),
  );
}

class ProfileScreen extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  const ProfileScreen({super.key, required this.themeMode, required this.onThemeChanged});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      const _PageHeader(title: 'پروفایل و تنظیمات', subtitle: 'مدیریت حساب کاربری و اشتراک'),
      Container(
        margin: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF17253E), panel]),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: line),
        ),
        child: Row(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: champagne.withValues(alpha: .15), borderRadius: BorderRadius.circular(17)), child: Icon(Icons.person_rounded, color: champagne, size: 29)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('کاربر پکیج‌یار', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            SizedBox(height: 4),
            Text('برای تکمیل پروفایل وارد شوید', style: TextStyle(color: softText, fontSize: 10)),
          ])),
          TextButton(onPressed: () => _message(context, 'ورود به حساب', 'صفحات ورود با موبایل، کد تأیید و تکمیل پروفایل در مرحله بعد ساخته می‌شوند.'), child: Text('ورود', style: TextStyle(color: champagne))),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: champagne.withValues(alpha: .3))),
          child: Row(children: [
            Icon(Icons.workspace_premium_rounded, color: champagne, size: 30),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('اشتراک حرفه‌ای', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              SizedBox(height: 4),
              Text('دسترسی کامل به ابزارها و بانک تخصصی', style: TextStyle(color: softText, fontSize: 10)),
            ])),
            TextButton(onPressed: () => _message(context, 'اشتراک حرفه‌ای', 'صفحه معرفی پلن‌ها و پرداخت در مرحله بعدی اضافه می‌شود.'), child: Text('مشاهده', style: TextStyle(color: champagne))),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      _ProfileGroup(title: 'حساب کاربری', items: [
        _ProfileItem('ویرایش پروفایل', Icons.manage_accounts_outlined),
        _ProfileItem('امنیت و دستگاه‌ها', Icons.security_outlined),
      ]),
      _ThemeModeTile(themeMode: themeMode, onChanged: onThemeChanged),
      _ProfileGroup(title: 'تنظیمات و پشتیبانی', items: [
        _ProfileItem('تنظیمات برنامه', Icons.settings_outlined),
        _ProfileItem('به‌روزرسانی برنامه', Icons.system_update_alt_rounded),
        _ProfileItem('درباره پکیج‌یار', Icons.info_outline_rounded),
      ]),
      _ProfileGroup(title: 'مدیریت محتوا', items: [
        _ProfileItem('پنل مدیریت بانک اطلاعاتی', Icons.admin_panel_settings_outlined),
        _ProfileItem('انتشار نسخه محتوا', Icons.cloud_upload_outlined),
      ]),
    ]),
  );
}

class _ThemeModeTile extends StatelessWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;
  const _ThemeModeTile({required this.themeMode, required this.onChanged});

  String get _label {
    switch (themeMode) {
      case ThemeMode.light: return 'روشن';
      case ThemeMode.dark: return 'تاریک';
      case ThemeMode.system: return 'خودکار (تنظیم گوشی)';
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
      child: Row(children: [
        Icon(Icons.palette_outlined, color: champagne),
        const SizedBox(width: 12),
        const Expanded(child: Text('حالت نمایش', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
        PopupMenuButton<ThemeMode>(
          tooltip: 'انتخاب حالت نمایش',
          initialValue: themeMode,
          onSelected: onChanged,
          color: panel,
          itemBuilder: (_) => const [
            PopupMenuItem(value: ThemeMode.light, child: Text('روشن')),
            PopupMenuItem(value: ThemeMode.dark, child: Text('تاریک')),
            PopupMenuItem(value: ThemeMode.system, child: Text('خودکار (تنظیم گوشی)')),
          ],
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(_label, style: TextStyle(color: champagne, fontSize: 11, fontWeight: FontWeight.w700)),
            const SizedBox(width: 4),
            Icon(Icons.expand_more_rounded, color: champagne, size: 18),
          ]),
        ),
      ]),
    ),
  );
}

class _ProfileGroup extends StatelessWidget {
  final String title;
  final List<_ProfileItem> items;
  const _ProfileGroup({required this.title, required this.items});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(right: 3, bottom: 8), child: Text(title, style: TextStyle(color: softText, fontSize: 11, fontWeight: FontWeight.bold))),
      Material(
        color: panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (int i = 0; i < items.length; i++) ...[
            ListTile(
              dense: true,
              leading: Icon(items[i].icon, color: champagne, size: 21),
              title: Text(items[i].title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              trailing: Icon(Icons.chevron_left_rounded, color: softText, size: 19),
              onTap: () => _message(context, items[i].title, 'این بخش در مرحله تکمیل اسکلت اپلیکیشن فعال می‌شود.'),
            ),
            if (i != items.length - 1) Divider(height: 1, indent: 52, endIndent: 12, color: line),
          ],
        ]),
      ),
    ]),
  );
}

class _ProfileItem {
  final String title;
  final IconData icon;
  const _ProfileItem(this.title, this.icon);
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const _PageHeader({required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 21, 20, 13),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      Text(subtitle, style: TextStyle(color: softText, fontSize: 11)),
    ]),
  );
}

class FeatureScreen extends StatelessWidget {
  final Feature feature;
  const FeatureScreen({super.key, required this.feature});

  @override
  Widget build(BuildContext context) => _ModuleLandingScreen(feature: feature);
}

class _ModuleEntry {
  final String title;
  final String subtitle;
  final IconData icon;
  const _ModuleEntry(this.title, this.subtitle, this.icon);
}

class _ModuleLandingScreen extends StatelessWidget {
  final Feature feature;
  const _ModuleLandingScreen({super.key, required this.feature});

  List<_ModuleEntry> get entries {
    switch (feature.tag) {
      case 'عیب‌یابی':
        return const [
          _ModuleEntry('انتخاب برند', 'تعیین سازنده دستگاه', Icons.grid_view_rounded),
          _ModuleEntry('انتخاب مدل', 'انتخاب مدل و نسل دستگاه', Icons.devices_other_rounded),
          _ModuleEntry('انتخاب نشانه خرابی', 'شرح علائم مشاهده‌شده', Icons.troubleshoot_rounded),
          _ModuleEntry('نتیجه عیب‌یابی', 'علت‌های احتمالی و مسیر بررسی', Icons.fact_check_outlined),
          _ModuleEntry('راهنمای بررسی مرحله‌ای', 'ثبت نتیجه هر مرحله', Icons.checklist_rounded),
        ];
      case 'بانک دستگاه‌ها':
        return const [
          _ModuleEntry('بانک برندها', 'فهرست سازندگان پکیج', Icons.grid_view_rounded),
          _ModuleEntry('مدل‌های هر برند', 'مدل، ظرفیت و نسل دستگاه', Icons.devices_rounded),
          _ModuleEntry('کدهای خطای دستگاه', 'خطاها بر اساس برند و مدل', Icons.error_outline_rounded),
          _ModuleEntry('مشخصات فنی', 'اطلاعات و مستندات هر مدل', Icons.article_outlined),
        ];
      case 'قطعات':
        return const [
          _ModuleEntry('دسته‌بندی قطعات', 'قطعات مکانیکی، برقی و کنترلی', Icons.category_outlined),
          _ModuleEntry('شناخت قطعه', 'ساختار و وظیفه قطعه', Icons.precision_manufacturing_outlined),
          _ModuleEntry('روش تست و اندازه‌گیری', 'شرایط و ابزار آزمون', Icons.electrical_services_outlined),
          _ModuleEntry('عیب‌یابی و تعویض', 'نشانه‌ها و نکات سرویس', Icons.handyman_outlined),
        ];
      case 'تعمیر برد':
        return const [
          _ModuleEntry('بانک بردها', 'بردهای مرتبط با برند و مدل', Icons.memory_rounded),
          _ModuleEntry('نقشه و شماتیک', 'نقشه‌ها و مسیرهای مدار', Icons.schema_outlined),
          _ModuleEntry('شناخت قطعات برد', 'قطعات و بخش‌های الکترونیکی', Icons.developer_board_outlined),
          _ModuleEntry('راهنمای تعمیر', 'فرآیند بررسی و تعمیر ایمن', Icons.build_circle_outlined),
        ];
      case 'آموزش':
        return const [
          _ModuleEntry('آموزش‌های پایه', 'مفاهیم و اصول کار پکیج', Icons.school_outlined),
          _ModuleEntry('آموزش سرویس', 'بازدید و نگهداری دوره‌ای', Icons.cleaning_services_outlined),
          _ModuleEntry('آموزش تعمیرات', 'آموزش‌های تخصصی مرحله‌ای', Icons.handyman_outlined),
          _ModuleEntry('ویدئوها و تصاویر', 'محتوای چندرسانه‌ای آموزشی', Icons.play_circle_outline_rounded),
        ];
      case 'ابزار':
        return const [
          _ModuleEntry('محاسبات کاربردی', 'ابزارهای محاسباتی تعمیرکار', Icons.calculate_outlined),
          _ModuleEntry('ابزار اندازه‌گیری', 'راهنمای استفاده از ابزارها', Icons.speed_rounded),
          _ModuleEntry('تبدیل واحدها', 'واحدهای متداول فنی', Icons.swap_horiz_rounded),
          _ModuleEntry('جدول‌های مرجع', 'جداول و مقادیر مستند', Icons.table_chart_outlined),
        ];
      case 'ذخیره‌ها':
        return const [
          _ModuleEntry('خطاهای ذخیره‌شده', 'کدها و راهنماهای نشان‌شده', Icons.bookmark_added_outlined),
          _ModuleEntry('آموزش‌های ذخیره‌شده', 'مطالب منتخب شما', Icons.video_library_outlined),
          _ModuleEntry('قطعات منتخب', 'دسترسی سریع به قطعات', Icons.build_outlined),
        ];
      case 'گزارش کار':
        return const [
          _ModuleEntry('ثبت تعمیر جدید', 'ساخت پرونده سرویس', Icons.note_add_outlined),
          _ModuleEntry('اطلاعات مشتری', 'مشخصات و راه تماس', Icons.person_search_outlined),
          _ModuleEntry('شرح ایراد و اقدامات', 'ثبت عیب، کار انجام‌شده و نتیجه', Icons.edit_note_rounded),
          _ModuleEntry('گزارش‌های قبلی', 'جستجو و مشاهده سوابق', Icons.history_rounded),
        ];
      case 'اندازه‌گیری':
        return const [
          _ModuleEntry('مولتی‌متر', 'راهنمای انتخاب حالت و اندازه‌گیری', Icons.electrical_services_outlined),
          _ModuleEntry('ابزارهای فشارسنجی', 'معرفی ابزار و کاربرد', Icons.speed_rounded),
          _ModuleEntry('جدول مقادیر مرجع', 'مقادیر مستند بر اساس قطعه', Icons.table_chart_outlined),
          _ModuleEntry('نکات ایمنی', 'اصول کار ایمن با تجهیزات', Icons.health_and_safety_outlined),
        ];
      case 'مستندات':
        return const [
          _ModuleEntry('دفترچه‌های راهنما', 'مستندات سازندگان', Icons.menu_book_outlined),
          _ModuleEntry('نقشه‌های فنی', 'نقشه و دیاگرام دستگاه', Icons.account_tree_outlined),
          _ModuleEntry('برگه‌های اطلاعات قطعه', 'دیتاشیت و مشخصات قطعات', Icons.description_outlined),
          _ModuleEntry('منابع و مراجع', 'منبع و تاریخ اعتبار هر مطلب', Icons.source_outlined),
        ];
      case 'مدیریت محتوا':
        return const [
          _ModuleEntry('ورود اطلاعات بانک', 'ورود برند، مدل، خطا و راهکار', Icons.input_rounded),
          _ModuleEntry('بررسی و تأیید داده‌ها', 'کنترل منبع و صحت محتوا', Icons.fact_check_outlined),
          _ModuleEntry('مدیریت نسخه‌ها', 'انتشار به‌روزرسانی بانک', Icons.cloud_upload_outlined),
          _ModuleEntry('پشتیبان‌گیری و بازیابی', 'مدیریت نسخه آفلاین', Icons.backup_outlined),
        ];
      default:
        return const [
          _ModuleEntry('شروع کار', 'ورود به بخش و مشاهده راهنما', Icons.play_arrow_rounded),
          _ModuleEntry('فهرست اطلاعات', 'مرور محتوای دسته‌بندی‌شده', Icons.list_alt_rounded),
          _ModuleEntry('راهنمای استفاده', 'توضیحات و نکات کاربردی', Icons.help_outline_rounded),
        ];
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: Text(feature.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF17253E), Color(0xFF0E172B)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: champagne.withValues(alpha: .38)),
            ),
            child: Row(children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: champagne.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)), child: Icon(feature.icon, color: champagne, size: 27)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(feature.title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text(feature.subtitle, style: const TextStyle(color: Color(0xFFC0CADD), fontSize: 10, height: 1.6)),
              ])),
            ]),
          ),
          const SizedBox(height: 17),
          const _SectionHeading(title: 'بخش‌های این ماژول', action: 'دسترسی داخلی'),
          const SizedBox(height: 10),
          for (final entry in entries)
            _ModuleEntryTile(
              entry: entry,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => _ModuleSectionScreen(feature: feature, entry: entry),
              )),
            ),
          const SizedBox(height: 12),
          FutureBuilder<PackageYarDatabase>(
            future: PackageYarDatabase.load(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const _NoticeCard(
                  title: 'در حال بارگذاری بانک آفلاین',
                  detail: 'اطلاعات فنی از فایل‌های داخلی برنامه خوانده می‌شوند.',
                  icon: Icons.storage_rounded,
                );
              }
              final db = snapshot.data!;
              return _NoticeCard(
                title: 'بانک اطلاعات آفلاین آماده استفاده',
                detail: '${db.errors.length} رکورد کد خطا، ${db.brands.length} برند و ${db.guides.length} مطلب و راهنمای فنی در برنامه ثبت شده است.',
                icon: Icons.storage_rounded,
              );
            },
          ),
          const SizedBox(height: 12),
          const _SafetyNote(),
        ],
      ),
    ),
  );
}

class _ModuleEntryTile extends StatelessWidget {
  final _ModuleEntry entry;
  final VoidCallback onTap;
  const _ModuleEntryTile({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
    child: Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: champagne.withValues(alpha: .12), borderRadius: BorderRadius.circular(13)), child: Icon(entry.icon, color: champagne, size: 22)),
        title: Text(entry.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(entry.subtitle, style: TextStyle(color: softText, fontSize: 10))),
        trailing: Icon(Icons.chevron_left_rounded, color: softText),
      ),
    ),
  );
}

class _ModuleSectionScreen extends StatefulWidget {
  final Feature feature;
  final _ModuleEntry entry;
  const _ModuleSectionScreen({required this.feature, required this.entry});

  @override
  State<_ModuleSectionScreen> createState() => _ModuleSectionScreenState();
}

class _ModuleSectionScreenState extends State<_ModuleSectionScreen> {
  final TextEditingController _search = TextEditingController();
  String _filter = 'همه';
  late final Future<PackageYarDatabase> _databaseFuture;

  bool get _isBrandPage =>
      widget.entry.title == 'بانک برندها' ||
      widget.entry.title == 'انتخاب برند' ||
      widget.entry.title.contains('مدل');

  bool get _isErrorPage =>
      widget.entry.title.contains('کد') ||
      widget.entry.title.contains('خطا') ||
      widget.entry.title.contains('عیب‌یابی') ||
      widget.entry.title.contains('نتیجه عیب');

  @override
  void initState() {
    super.initState();
    _databaseFuture = PackageYarDatabase.load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _statusLabel(String status) {
    if (status == 'verified_from_official_source' ||
        status == 'verified_from_official_manual') {
      return 'مطابقت داده‌شده با دفترچه سازنده';
    }
    if (status == 'community_reference_conflict') return 'منبع غیررسمی؛ تعارض در مدل/شرح';
    if (status == 'community_reference') return 'تجربه تعمیرکاران و منابع غیررسمی';
    if (status == 'needs_technical_review') return 'نیازمند تطبیق فنی';
    if (status == 'needs_review') return 'نیازمند بازبینی منبع';
    return 'وضعیت منبع مشخص نشده';
  }

  void _showGuideDetails(Map<String, dynamic> guide) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(guide['title']?.toString() ?? 'راهنمای فنی'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if ((guide['summary'] ?? '').toString().isNotEmpty)
                Text(guide['summary'].toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(guide['repair_guidance']?.toString() ?? ''),
              if ((guide['safety'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text('نکته ایمنی',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(guide['safety'].toString()),
              ],
              const SizedBox(height: 12),
              Text('دسته: ${guide['category'] ?? 'عمومی'}'),
              Text('منبع: ${guide['source_title'] ?? guide['source'] ?? 'نامشخص'}'),
              Text('وضعیت: ${_statusLabel(guide['status']?.toString() ?? '')}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('بستن'),
          ),
        ],
      ),
    );
  }

  void _showErrorDetails(Map<String, dynamic> entry) {
    final technical = (entry['technician_checks'] as List? ?? []).join('\n\n');
    final models = (entry['models'] as List? ?? []).join('، ');
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${entry['brand'] ?? ''} - ${entry['code'] ?? ''}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                entry['summary']?.toString() ?? '',
                style: TextStyle(
                  color: _isCommunityReference(entry)
                      ? _communityWarningColor()
                      : null,
                  fontWeight: _isCommunityReference(entry)
                      ? FontWeight.w700
                      : FontWeight.normal,
                ),
              ),
              if (_isCommunityReference(entry)) ...[
                const SizedBox(height: 8),
                _communitySourceButton(context, entry),
              ],
              if (models.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('مدل: $models'),
              ],
              if (technical.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('شرح و نکات منبع',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(technical),
              ],
              if ((entry['safety'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('نکته ایمنی',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(entry['safety'].toString()),
              ],
              const SizedBox(height: 12),
              Text('منبع: ${entry['source_title'] ?? 'نامشخص'}'),
              if ((entry['source_page'] ?? '').toString().isNotEmpty)
                Text('شناسه صفحه: ${entry['source_page']}'),
              Text('وضعیت: ${_statusLabel(entry['status']?.toString() ?? '')}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('بستن'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _filteredGuides(PackageYarDatabase database) {
    var rows = database.searchGuides(query: _search.text);
    final tag = widget.feature.tag;
    if (tag == 'تعمیر برد') {
      rows = rows.where((x) =>
          x['category'] == 'تعمیر برد (\$)' ||
          x['category'] == 'ترفند برد (\$)' ||
          x['category'] == 'قطعات').toList();
    } else if (tag == 'قطعات') {
      rows = rows.where((x) =>
          x['category'] == 'قطعات' || x['category'] == 'مهارت فنی').toList();
    } else if (tag == 'آموزش') {
      rows = rows.where((x) =>
          x['category'] == 'مهارت فنی' ||
          x['category'] == 'تجهیزات' ||
          x['category'] == 'مستندات').toList();
    } else if (tag == 'ابزار' || tag == 'اندازه‌گیری') {
      rows = rows.where((x) =>
          x['category'] == 'تجهیزات' ||
          x['category'] == 'ترفند برد (\$)').toList();
    } else if (tag == 'مستندات') {
      rows = rows.where((x) =>
          x['category'] == 'مستندات' ||
          x['category'] == 'تعمیر برد (\$)').toList();
    }
    if (_filter == 'منبع رسمی') {
      rows = rows.where((x) =>
          x['status'] == 'verified_from_official_source' ||
          x['status'] == 'verified_from_official_manual').toList();
    } else if (_filter == 'منابع غیررسمی') {
      rows = rows.where((x) =>
          x['status'] == 'community_reference' ||
          x['status'] == 'community_reference_conflict').toList();
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        body: FutureBuilder<PackageYarDatabase>(
          future: _databaseFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: Text('بارگذاری بانک اطلاعاتی ناموفق بود: ${snapshot.error ?? ''}'),
              );
            }
            final database = snapshot.data!;
            final brands = database.brands;
            final visibleBrands = brands.where((item) {
              final name = item['name']?.toString() ?? '';
              final aliases = (item['aliases'] as List? ?? []).join(' ');
              final query = _search.text.trim().toLowerCase();
              return query.isEmpty ||
                  name.toLowerCase().contains(query) ||
                  aliases.toLowerCase().contains(query);
            }).toList();

            final errors = _isErrorPage
                ? database.searchErrors(query: _search.text).where((entry) {
                    if (_filter == 'منبع رسمی') {
                      return entry['status'] == 'verified_from_official_source' ||
                          entry['status'] == 'verified_from_official_manual';
                    }
                    if (_filter == 'منابع غیررسمی') {
                      return _isCommunityReference(entry);
                    }
                    return true;
                  }).take(250).toList()
                : <Map<String, dynamic>>[];
            final guides = !_isBrandPage && !_isErrorPage
                ? _filteredGuides(database)
                : <Map<String, dynamic>>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              children: [
                Text(widget.entry.subtitle,
                    style: TextStyle(color: softText, fontSize: 11)),
                const SizedBox(height: 14),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: _isBrandPage
                        ? 'جستجوی نام برند یا مدل...'
                        : _isErrorPage
                            ? 'جستجوی کد، برند یا شرح خطا...'
                            : 'جستجو در مطالب فنی...',
                    prefixIcon: Icon(Icons.search_rounded, color: champagne),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _search.clear();
                        setState(() {});
                      },
                      icon: Icon(Icons.close_rounded, color: softText),
                    ),
                  ),
                ),
                const SizedBox(height: 13),
                if (!_isBrandPage) ...[
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (final filter in const [
                        'همه',
                        'منبع رسمی',
                        'منابع غیررسمی'
                      ])
                        ChoiceChip(
                          label: Text(filter,
                              style: TextStyle(
                                  fontSize: 10,
                                  color: _filter == filter ? ink : softText)),
                          selected: _filter == filter,
                          onSelected: (_) => setState(() => _filter = filter),
                          selectedColor: champagne,
                          backgroundColor: panel,
                          side: BorderSide(
                              color: _filter == filter ? champagne : line),
                          showCheckmark: false,
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                if (_isBrandPage) ...[
                  _SectionHeading(
                      title: 'برندهای ثبت‌شده (${visibleBrands.length})',
                      action: 'بانک آفلاین'),
                  const SizedBox(height: 10),
                  if (visibleBrands.isEmpty)
                    const _NoticeCard(
                      title: 'برندی پیدا نشد',
                      detail: 'عبارت جستجو را تغییر دهید.',
                      icon: Icons.search_off_rounded,
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: visibleBrands.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 11,
                        crossAxisSpacing: 11,
                        childAspectRatio: 1.18,
                      ),
                      itemBuilder: (context, index) {
                        final item = visibleBrands[index];
                        final name = item['name']?.toString() ?? '';
                        final aliases = (item['aliases'] as List? ?? []);
                        final latinAlias = aliases.cast<String?>().firstWhere(
                          (x) => x != null && RegExp(r'[A-Za-z]').hasMatch(x),
                          orElse: () => null,
                        );
                        final cardName = latinAlias == null
                            ? name
                            : '$latinAlias $name';
                        return _BrandLogoCard(
                          brand: cardName,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => _BrandModelsScreen(brand: cardName),
                            ),
                          ),
                        );
                      },
                    ),
                ] else if (_isErrorPage) ...[
                  _SectionHeading(
                      title: 'نتایج کد خطا (${errors.length})',
                      action: 'بانک آفلاین'),
                  const SizedBox(height: 9),
                  if (errors.isEmpty)
                    const _NoticeCard(
                      title: 'نتیجه‌ای پیدا نشد',
                      detail: 'کد، نام برند یا بخشی از شرح خطا را جستجو کنید.',
                      icon: Icons.search_off_rounded,
                    )
                  else
                    for (final entry in errors)
                      Card(
                        color: panel,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: BorderSide(color: line),
                        ),
                        child: ListTile(
                          onTap: () => _showErrorDetails(entry),
                          title: Text(
                            '${entry['code'] ?? ''}  •  ${entry['brand'] ?? ''}',
                            style: TextStyle(
                                color: champagne,
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${entry['summary'] ?? ''}\n${_statusLabel(entry['status']?.toString() ?? '')}',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _isCommunityReference(entry)
                                        ? _communityWarningColor()
                                        : null,
                                    fontWeight: _isCommunityReference(entry)
                                        ? FontWeight.w700
                                        : FontWeight.normal,
                                  ),
                                ),
                                if (_isCommunityReference(entry))
                                  _communitySourceButton(context, entry),
                              ],
                            ),
                          ),
                          trailing:
                              Icon(Icons.chevron_left, color: champagne),
                        ),
                      ),
                ] else ...[
                  _SectionHeading(
                      title: 'مطالب فنی (${guides.length})',
                      action: 'بانک آفلاین'),
                  const SizedBox(height: 9),
                  if (guides.isEmpty)
                    const _NoticeCard(
                      title: 'مطلبی پیدا نشد',
                      detail: 'عبارت جستجو را تغییر دهید یا بخش دیگری را انتخاب کنید.',
                      icon: Icons.search_off_rounded,
                    )
                  else
                    for (final guide in guides)
                      Card(
                        color: panel,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: BorderSide(color: line),
                        ),
                        child: ListTile(
                          onTap: () => _showGuideDetails(guide),
                          title: Text(guide['title']?.toString() ?? '',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              '${guide['summary'] ?? ''}\n${guide['category'] ?? ''} • ${_statusLabel(guide['status']?.toString() ?? '')}',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          trailing:
                              Icon(Icons.chevron_left, color: champagne),
                        ),
                      ),
                ],
                const SizedBox(height: 15),
                const _SafetyNote(),
              ],
            );
          },
        ),
      ),
    );
  }
}

String? _brandLogoAsset(String brand) {
  final value = brand.toUpperCase();
  const logos = <String, String>{
    'IRANRADIATOR': 'iran_radiator.webp',
    'LORCH': 'lorch.webp',
    'ISATIS': 'eysatis.webp',
    'TACHI': 'tachi.webp',
    'GOLDIRAN': 'goldiran.webp',
    'BOSCH': 'bosch.webp',
    'ARISTON': 'ariston.webp',
    'MARS': 'mars.webp',
    'CHAUFFAGEKAR': 'chauffagekar.webp',
    'BAXI': 'baxi.webp',
    'CHAPPEE': 'chappee.webp',
    'GARMIRAN': 'garmiran.webp',
    'ALZAN': 'alzan.webp',
    'NOTA': 'nota.webp',
    'VIESSMANN': 'viessmann.webp',
    'DEMIRDOKUM': 'demirdokum.webp',
    'AMATIS': 'amatis.webp',
    'WESTEN': 'westen.webp',
    'FERROLI': 'ferroli.webp',
    'IMERGAS': 'immergas.webp',
    'VAILLANT': 'vaillant.webp',
    'BIYCAN': 'baykan.webp',
    'SAUNIER': 'saunier_duval.webp',
    'AIRFEL': 'airfel.webp',
    'BAYMAK': 'baymak.webp',
    'FALKE': 'falke.webp',
    'DEM RAD': 'demrad.webp',
    'DUO': 'duo_therm.webp',
    'RADIANT': 'ray_international.webp',
    'MERCURY': 'mercury.webp',
    'TAVAN': 'tavan.webp',
    'MAGARM': 'magarm.webp',
    'SILVER': 'silver_alzan.webp',
    'ZASS': 'zass.webp',
    'FONDITAL': 'fondital.webp',
    'BYKAN': 'bykan_vista.webp',
  };
  for (final entry in logos.entries) {
    if (value.contains(entry.key)) return 'assets/brands/${entry.value}';
  }
  return null;
}

class _BrandLogoCard extends StatelessWidget {
  final String brand;
  final VoidCallback onTap;
  const _BrandLogoCard({required this.brand, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final asset = _brandLogoAsset(brand);
    return Material(
      color: panel,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: champagne.withValues(alpha: .30)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: Container(
                    width: double.infinity,
                    height: 88,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F8FA),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: asset == null
                        ? Center(
                            child: Text(
                              brand.split(' ').first.toUpperCase(),
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF243650),
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                letterSpacing: .3,
                              ),
                            ),
                          )
                        : Image.asset(
                            asset,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Center(
                              child: Text(
                                brand.split(' ').first.toUpperCase(),
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF243650),
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                brand,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text('مشاهده مدل‌ها', style: TextStyle(color: softText, fontSize: 9)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandModelsScreen extends StatelessWidget {
  final String brand;
  const _BrandModelsScreen({required this.brand});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: Text(brand, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: line)),
          child: Row(children: [
            Icon(Icons.devices_other_rounded, color: champagne, size: 28),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('مدل‌های $brand', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text('ظرفیت، نسل دستگاه و نسخه برد در این فهرست قرار می‌گیرد.', style: TextStyle(color: softText, fontSize: 10)),
            ])),
          ]),
        ),
        const SizedBox(height: 18),
        FutureBuilder<PackageYarDatabase>(
          future: PackageYarDatabase.load(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return const _NoticeCard(
                title: 'خطا در بارگذاری بانک مدل‌ها',
                detail: 'فایل اطلاعات مدل‌ها بارگذاری نشد.',
                icon: Icons.error_outline,
              );
            }
            final models = snapshot.data!.modelsForBrand(brand);
            if (models.isEmpty) {
              return const _NoticeCard(
                title: 'مدل تأییدشده‌ای ثبت نشده است',
                detail: 'برای این برند هنوز فهرست مدل قابل استناد در بانک موجود نیست.',
                icon: Icons.info_outline,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مدل‌های ثبت‌شده (${models.length})',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...models.map((model) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: line)),
                  child: Row(children: [
                    Icon(Icons.device_hub_outlined, color: champagne, size: 19),
                    const SizedBox(width: 10),
                    Expanded(child: Text(model, style: const TextStyle(fontSize: 12))),
                  ]),
                )),
              ],
            );
          },
        ),
      ]),
    ),
  );
}

class _NoticeCard extends StatelessWidget {
  final String title, detail;
  final IconData icon;
  const _NoticeCard({required this.title, required this.detail, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: champagne, size: 23),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(detail, style: TextStyle(color: softText, fontSize: 11, height: 1.7)),
      ])),
    ]),
  );
}

class _SafetyNote extends StatelessWidget {
  const _SafetyNote();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: const Color(0xFF30271B), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF6D5730))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.shield_outlined, color: champagne, size: 21),
      SizedBox(width: 9),
      Expanded(child: Text('راهنماهای ایمنی هرگز شامل حذف یا دور زدن حفاظت‌های گاز، شعله، دود و دما نخواهند بود.', style: TextStyle(color: Color(0xFFE8D8B4), fontSize: 10, height: 1.7))),
    ]),
  );
}


class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({super.key});
  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _text = TextEditingController();
  String _language = 'fa-IR';
  String _status = 'برای شروع، زبان را انتخاب و میکروفون را لمس کنید.';
  bool _available = false;
  bool _listening = false;
  bool _speaking = false;
  double _speed = .48;

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    _tts.setCompletionHandler(() { if (mounted) setState(() => _speaking = false); });
    _tts.setCancelHandler(() { if (mounted) setState(() => _speaking = false); });
  }

  Future<void> _initializeSpeech() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (!mounted) return;
        setState(() {
          _listening = status == 'listening';
          if (status == 'done' || status == 'notListening') {
            _status = _text.text.trim().isEmpty ? 'گفتاری دریافت نشد؛ دوباره تلاش کنید.' : 'گفتار به متن تبدیل شد.';
          }
        });
      },
      onError: (error) {
        if (!mounted) return;
        setState(() {
          _listening = false;
          _status = 'تشخیص گفتار در دسترس نیست: \${error.errorMsg}';
        });
      },
    );
    if (!mounted) return;
    setState(() {
      _available = available;
      _status = available
          ? "آماده دریافت گفتار ${_language == 'fa-IR' ? 'فارسی' : 'انگلیسی'}"
          : 'موتور تشخیص گفتار روی این دستگاه در دسترس نیست.';
    });
  }

  Future<void> _startListening() async {
    if (!_available) {
      await _initializeSpeech();
      if (!_available) return;
    }
    await _tts.stop();
    setState(() { _speaking = false; _text.clear(); _status = 'در حال گوش‌دادن...'; });
    await _speech.listen(
      localeId: _language,
      listenFor: const Duration(seconds: 45),
      pauseFor: const Duration(seconds: 5),
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _text.text = result.recognizedWords;
          _text.selection = TextSelection.collapsed(offset: _text.text.length);
          if (result.finalResult) _status = 'گفتار دریافت شد. متن را بررسی کنید.';
        });
      },
    );
  }

  Future<void> _speakText() async {
    final value = _text.text.trim();
    if (value.isEmpty) {
      setState(() => _status = 'ابتدا گفتار یا متن موردنظر را وارد کنید.');
      return;
    }
    await _tts.stop();
    await _tts.setLanguage(_language);
    await _tts.setSpeechRate(_speed);
    setState(() { _speaking = true; _status = 'در حال پخش صوت...'; });
    await _tts.speak(value);
  }

  Future<void> _changeLanguage(String value) async {
    await _speech.stop();
    await _tts.stop();
    setState(() {
      _language = value;
      _listening = false;
      _speaking = false;
      _status = value == 'fa-IR' ? 'زبان فارسی انتخاب شد.' : 'English language selected.';
    });
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('دستیار صوتی پکیج‌یار', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF17253E), Color(0xFF0E172B)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: champagne.withValues(alpha: .42)),
              boxShadow: [BoxShadow(color: champagne.withValues(alpha: .10), blurRadius: 18)],
            ),
            child: Column(children: [
              Row(children: [
                Icon(Icons.record_voice_over_rounded, color: champagne, size: 25),
                const SizedBox(width: 9),
                const Expanded(child: Text('گفت‌وگوی صوتی دو‌زبانه', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(color: champagne.withValues(alpha: .13), borderRadius: BorderRadius.circular(8)),
                  child: Text('FA / EN', style: TextStyle(color: champagne, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ]),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                value: _language,
                dropdownColor: const Color(0xFF17253E),
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                iconEnabledColor: const Color(0xFFE3C77A),
                decoration: InputDecoration(
                  labelText: 'زبان گفتار و پاسخ صوتی',
                  labelStyle: const TextStyle(color: Color(0xFFE8EDF6), fontSize: 12, fontWeight: FontWeight.w600),
                  floatingLabelStyle: const TextStyle(color: Color(0xFFE3C77A), fontSize: 12, fontWeight: FontWeight.w700),
                  filled: true,
                  fillColor: const Color(0xFF0E172B),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: Colors.white.withValues(alpha: .28)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE3C77A), width: 1.3),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'fa-IR', child: Text('فارسی', style: TextStyle(color: Colors.white))),
                  DropdownMenuItem(value: 'en-US', child: Text('English', style: TextStyle(color: Colors.white))),
                ],
                onChanged: (value) { if (value != null) _changeLanguage(value); },
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: _listening ? () => _speech.stop() : _startListening,
                borderRadius: BorderRadius.circular(60),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 94, height: 94,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _listening ? const Color(0xFFB94C4C) : champagne,
                    boxShadow: [BoxShadow(color: (_listening ? const Color(0xFFB94C4C) : champagne).withValues(alpha: .28), blurRadius: 22, spreadRadius: 3)],
                  ),
                  child: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded, color: const Color(0xFF17253E), size: 42),
                ),
              ),
              const SizedBox(height: 12),
              Text(_listening ? 'برای پایان لمس کنید' : 'برای صحبت لمس کنید', style: TextStyle(color: champagne, fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 8),
              Text(_status, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFC0CADD), fontSize: 11, height: 1.7)),
            ]),
          ),
          const SizedBox(height: 16),
          Text('متن تشخیص‌داده‌شده', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _text,
            minLines: 3,
            maxLines: 6,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(hintText: 'متن گفتار اینجا نمایش داده می‌شود؛ می‌توانید آن را ویرایش کنید.'),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _text.text.trim().isEmpty ? null : _speakText,
                icon: Icon(_speaking ? Icons.volume_up_rounded : Icons.play_arrow_rounded),
                label: const Text('خواندن متن'),
                style: FilledButton.styleFrom(backgroundColor: champagne, foregroundColor: const Color(0xFF17253E)),
              ),
            ),
            const SizedBox(width: 9),
            IconButton.filledTonal(
              onPressed: () async { await _tts.stop(); if (mounted) setState(() { _speaking = false; _status = 'پخش متوقف شد.'; }); },
              icon: const Icon(Icons.stop_rounded),
              tooltip: 'توقف صدا',
            ),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('سرعت خواندن', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              Slider(
                value: _speed,
                min: .25,
                max: .75,
                divisions: 10,
                activeColor: champagne,
                label: _speed.toStringAsFixed(2),
                onChanged: (value) => setState(() => _speed = value),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          const _NoticeCard(
            title: 'اتصال به پاسخ‌های فنی',
            detail: 'موتور دریافت گفتار و خواندن متن در این بخش قرار می‌گیرد. برای پاسخ‌گویی فنی به سؤال‌های آزاد، باید بانک اطلاعات تأییدشده یا سرویس هوش مصنوعی به برنامه متصل شود. جستجوی بانک محلی می‌تواند آفلاین باقی بماند.',
            icon: Icons.info_outline_rounded,
          ),
          const SizedBox(height: 12),
          const _SafetyNote(),
        ],
      ),
    ),
  );
}

class _ReadAloudButton extends StatefulWidget {
  final String text;
  const _ReadAloudButton({required this.text});
  @override
  State<_ReadAloudButton> createState() => _ReadAloudButtonState();
}

class _ReadAloudButtonState extends State<_ReadAloudButton> {
  final FlutterTts _tts = FlutterTts();
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _tts.setCompletionHandler(() { if (mounted) setState(() => _playing = false); });
  }

  @override
  void dispose() { _tts.stop(); super.dispose(); }

  Future<void> _toggle() async {
    if (_playing) {
      await _tts.stop();
      if (mounted) setState(() => _playing = false);
      return;
    }
    await _tts.setLanguage('fa-IR');
    await _tts.setSpeechRate(.48);
    if (mounted) setState(() => _playing = true);
    await _tts.speak(widget.text);
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _toggle,
    icon: Icon(_playing ? Icons.stop_circle_outlined : Icons.volume_up_rounded),
    label: Text(_playing ? 'توقف خواندن' : 'خواندن صوتی این صفحه'),
    style: OutlinedButton.styleFrom(
      foregroundColor: champagne,
      side: BorderSide(color: champagne.withValues(alpha: .5)),
      padding: const EdgeInsets.symmetric(vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    ),
  );
}


void _message(BuildContext context, String title, String detail) {
  showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: panel,
      title: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      content: Text(detail, style: TextStyle(color: softText, fontSize: 12, height: 1.7)),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('باشه', style: TextStyle(color: champagne)))],
    ),
  );
}