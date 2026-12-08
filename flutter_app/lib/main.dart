import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PackageYarApp());
}

class AppColors {
  static const navy = Color(0xFF0B1728);
  static const panel = Color(0xFF14243A);
  static const panelLight = Color(0xFF1B304B);
  static const gold = Color(0xFFE2B765);
  static const goldLight = Color(0xFFFFDFA0);
  static const text = Color(0xFFF4F6FA);
  static const muted = Color(0xFF9EADBF);
  static const background = Color(0xFF081321);
}

class PackageYarApp extends StatelessWidget {
  const PackageYarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      brightness: Brightness.dark,
      primary: AppColors.gold,
      surface: AppColors.panel,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'پکیج‌یار PRO',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: AppColors.panel,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF263B55)),
          ),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedIndex = 0;
  final pages = const [
    DashboardPage(),
    FaultSearchPage(),
    BrandsPage(),
    ToolsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.panel,
        indicatorColor: AppColors.gold.withValues(alpha: .18),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'خانه'),
          NavigationDestination(icon: Icon(Icons.manage_search), label: 'عیب‌یابی'),
          NavigationDestination(icon: Icon(Icons.local_fire_department_outlined), label: 'برندها'),
          NavigationDestination(icon: Icon(Icons.handyman_outlined), label: 'ابزارها'),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [AppColors.goldLight, AppColors.gold],
                      ),
                    ),
                    child: const Icon(Icons.settings_suggest_rounded,
                        color: AppColors.navy, size: 29),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('پکیج‌یار', style: TextStyle(
                          color: AppColors.text, fontSize: 22,
                          fontWeight: FontWeight.w900)),
                        Text('دستیار تخصصی تعمیرکاران پکیج',
                          style: TextStyle(color: AppColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _open(context, 'اعلان‌ها'),
                    icon: const Icon(Icons.notifications_none_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.panel, foregroundColor: AppColors.gold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _open(context, 'پروفایل کاربر'),
                    icon: const Icon(Icons.person_outline_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.panel, foregroundColor: AppColors.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFF243B58), Color(0xFF14243A), Color(0xFF101D30)],
                  ),
                  border: Border.all(color: AppColors.gold.withValues(alpha: .35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text('نسخه حرفه‌ای تکنسین',
                        style: TextStyle(color: AppColors.goldLight, fontSize: 11,
                          fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 14),
                    const Text('عیب دستگاهت رو\nهوشمند پیدا کن',
                      style: TextStyle(color: AppColors.text, fontSize: 25,
                        height: 1.45, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    const Text('برند، مدل یا کد خطا را جست‌وجو کن و سریع به مسیر تعمیر برس.',
                      style: TextStyle(color: AppColors.muted, height: 1.7, fontSize: 13)),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => _open(context, 'عیب‌یابی هوشمند'),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('شروع عیب‌یابی'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.navy,
                        minimumSize: const Size(double.infinity, 52),
                        textStyle: const TextStyle(fontWeight: FontWeight.w900),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              const SectionHeading(title: 'دسترسی سریع', subtitle: 'همه ابزارهای موردنیاز تعمیرکار'),
              const SizedBox(height: 13),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.48,
                children: [
                  QuickTile(icon: Icons.search_rounded, title: 'جستجوی کد خطا',
                    detail: 'یافتن علت و راه‌حل', onTap: () => _open(context, 'جستجوی کد خطا')),
                  QuickTile(icon: Icons.local_fire_department_rounded, title: 'برند و مدل پکیج',
                    detail: 'انتخاب دستگاه', onTap: () => _open(context, 'برندها و مدل‌ها')),
                  QuickTile(icon: Icons.memory_rounded, title: 'تعمیر برد',
                    detail: 'نقشه و عیب‌یابی برد', onTap: () => _open(context, 'راهنمای تعمیر برد')),
                  QuickTile(icon: Icons.menu_book_rounded, title: 'آموزش تعمیرات',
                    detail: 'راهنمای مرحله‌به‌مرحله', onTap: () => _open(context, 'آموزش تعمیرات')),
                  QuickTile(icon: Icons.calculate_outlined, title: 'ابزار محاسباتی',
                    detail: 'اندازه‌گیری و محاسبه', onTap: () => _open(context, 'ابزارهای محاسباتی')),
                  QuickTile(icon: Icons.history_rounded, title: 'سوابق تعمیرات',
                    detail: 'گزارش کارهای قبلی', onTap: () => _open(context, 'سوابق تعمیرات')),
                ],
              ),
              const SizedBox(height: 25),
              const SectionHeading(title: 'مسیرهای تخصصی', subtitle: 'برای دسترسی سریع‌تر به دانش فنی'),
              const SizedBox(height: 12),
              _FeatureRow(icon: Icons.electrical_services_rounded,
                title: 'بانک اطلاعات قطعات', subtitle: 'سنسورها، پمپ، فن، شیر گاز و مبدل',
                onTap: () => _open(context, 'بانک اطلاعات قطعات')),
              const SizedBox(height: 10),
              _FeatureRow(icon: Icons.account_tree_outlined,
                title: 'شماتیک و نقشه برد', subtitle: 'مسیرها، قطعات و نقاط تست',
                onTap: () => _open(context, 'شماتیک و نقشه برد')),
              const SizedBox(height: 10),
              _FeatureRow(icon: Icons.bookmark_border_rounded,
                title: 'علاقه‌مندی‌ها', subtitle: 'مطالب و خطاهای ذخیره‌شده',
                onTap: () => _open(context, 'علاقه‌مندی‌ها')),
            ]),
          ),
        ),
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  const SectionHeading({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(width: 4, height: 34, decoration: BoxDecoration(
        color: AppColors.gold, borderRadius: BorderRadius.circular(8))),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: AppColors.text,
          fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
      ])),
    ],
  );
}

class QuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;
  const QuickTile({super.key, required this.icon, required this.title,
    required this.detail, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.panel,
    borderRadius: BorderRadius.circular(19),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFF263B55)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Icon(icon, color: AppColors.gold, size: 25),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: AppColors.text,
              fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 4),
            Text(detail, style: const TextStyle(color: AppColors.muted, fontSize: 10)),
          ]),
        ]),
      ),
    ),
  );
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _FeatureRow({required this.icon, required this.title,
    required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.panel,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(children: [
          Container(width: 44, height: 44,
            decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, color: AppColors.gold)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: AppColors.text,
              fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          ])),
          const Icon(Icons.chevron_left_rounded, color: AppColors.muted),
        ]),
      ),
    ),
  );
}

class FaultSearchPage extends StatelessWidget {
  const FaultSearchPage({super.key});
  @override
  Widget build(BuildContext context) => const SimpleModulePage(
    title: 'عیب‌یابی هوشمند',
    subtitle: 'کد خطا یا نشانه خرابی را وارد کن',
    icon: Icons.manage_search_rounded,
    items: ['جستجو بر اساس کد خطا', 'جستجو بر اساس نشانه خرابی', 'راهنمای تست قطعات'],
  );
}

class BrandsPage extends StatelessWidget {
  const BrandsPage({super.key});
  @override
  Widget build(BuildContext context) => const SimpleModulePage(
    title: 'برندها و مدل‌ها',
    subtitle: 'انتخاب سازنده و مدل دستگاه',
    icon: Icons.local_fire_department_outlined,
    items: ['ایران رادیاتور', 'بوتان', 'بوش', 'آریستون', 'فرولی', 'لورچ'],
  );
}

class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});
  @override
  Widget build(BuildContext context) => const SimpleModulePage(
    title: 'ابزارهای تعمیرکار',
    subtitle: 'ابزارهای کاربردی و محاسباتی',
    icon: Icons.handyman_outlined,
    items: ['محاسبه ظرفیت و فشار', 'جدول مقاومت سنسورها', 'راهنمای اندازه‌گیری مولتی‌متر'],
  );
}

class SimpleModulePage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> items;
  const SimpleModulePage({super.key, required this.title,
    required this.subtitle, required this.icon, required this.items});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 12),
      Row(children: [
        Icon(icon, color: AppColors.gold, size: 30),
        const SizedBox(width: 12),
        Expanded(child: Text(title, style: const TextStyle(
          color: AppColors.text, fontSize: 22, fontWeight: FontWeight.w900))),
      ]),
      const SizedBox(height: 8),
      Text(subtitle, style: const TextStyle(color: AppColors.muted)),
      const SizedBox(height: 22),
      TextField(
        style: const TextStyle(color: AppColors.text),
        decoration: InputDecoration(
          hintText: 'جستجو در $title ...',
          hintStyle: const TextStyle(color: AppColors.muted),
          prefixIcon: const Icon(Icons.search, color: AppColors.gold),
          filled: true, fillColor: AppColors.panel,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none),
        ),
      ),
      const SizedBox(height: 18),
      Expanded(child: ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) => _FeatureRow(
          icon: Icons.article_outlined,
          title: items[index],
          subtitle: 'برای مشاهده جزئیات انتخاب کن',
          onTap: () => _open(context, items[index]),
        ),
      )),
    ]),
  );
}

void _open(BuildContext context, String title) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.construction_rounded, color: AppColors.gold, size: 48),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(color: AppColors.text,
            fontWeight: FontWeight.w900, fontSize: 20)),
          const SizedBox(height: 8),
          const Text('این بخش در مرحله بعد به بانک اطلاعات و ابزارهای تخصصی متصل می‌شود.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, height: 1.8)),
        ]),
      )),
    ),
  ));
}
