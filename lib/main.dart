import 'package:flutter/material.dart';

void main() => runApp(const PackageYarApp());

const Color ink = Color(0xFF2A3D5C);
const Color panel = Color(0xFF101A30);
const Color panel2 = Color(0xFF1A2945);
const Color champagne = Color(0xFFE3C77A);
const Color softText = Color(0xFFAAB5CA);
const Color line = Color(0xFF344765);
const Color green = Color(0xFF65C7A2);

class PackageYarApp extends StatelessWidget {
  const PackageYarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: champagne,
      brightness: Brightness.dark,
      surface: panel,
    );
    return MaterialApp(
      title: 'پکیج‌یار PRO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ink,
        colorScheme: scheme.copyWith(primary: champagne, secondary: champagne),
        appBarTheme: const AppBarTheme(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: panel,
          hintStyle: const TextStyle(color: softText, fontSize: 13),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: champagne, width: 1.3),
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  late final List<Widget> pages = [
    HomeScreen(onOpen: openFeature, onSearch: () => setState(() => index = 1)),
    const ErrorSearchScreen(),
    const HistoryScreen(),
    const ProfileScreen(),
  ];

  void openFeature(Feature feature) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FeatureScreen(feature: feature),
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
          gradient: const LinearGradient(colors: [champagne, Color(0xFF9B7940)]),
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(Icons.local_fire_department_rounded, color: ink, size: 29),
      ),
      const SizedBox(width: 11),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('پکیج‌یار', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.5)),
        Text('دستیار تخصصی تعمیرکاران', style: TextStyle(color: softText, fontSize: 11)),
      ])),
      IconButton(
        onPressed: () => _message(context, 'اعلان‌ها', 'در حال حاضر اعلان جدیدی وجود ندارد.'),
        icon: const Icon(Icons.notifications_none_rounded, color: champagne),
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
        colors: [Color(0xFF1A2945), Color(0xFF101A30), Color(0xFF101A30)],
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
          child: const Text('SMART DIAGNOSIS', style: TextStyle(color: champagne, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: .7)),
        ),
        const SizedBox(height: 12),
        const Text('عیب‌یابی هوشمند', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        const Text('از نشانه خرابی تا مسیر بررسی و تعمیر', style: TextStyle(color: Color(0xFFC0CADD), fontSize: 11, height: 1.6)),
        const SizedBox(height: 15),
        FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: champagne, foregroundColor: ink,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          ),
          child: const Text('شروع عیب‌یابی', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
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
        child: const Icon(Icons.settings_suggest_rounded, size: 54, color: champagne),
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
      child: const Row(children: [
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
      Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
      Text(action, style: const TextStyle(color: champagne, fontSize: 10, fontWeight: FontWeight.w600)),
    ]),
  );
}

class _FeatureCard extends StatelessWidget {
  final Feature feature;
  final VoidCallback onTap;
  const _FeatureCard({required this.feature, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: panel,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: line.withValues(alpha: .8))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 39, height: 39,
              decoration: BoxDecoration(color: champagne.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)),
              child: Icon(feature.icon, color: champagne, size: 22),
            ),
            const Spacer(),
            const Icon(Icons.arrow_outward_rounded, color: softText, size: 15),
          ]),
          const Spacer(),
          Text(feature.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(feature.tag, style: const TextStyle(color: softText, fontSize: 10)),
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
      Container(width: 38, height: 38, decoration: BoxDecoration(color: green.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.cloud_done_outlined, color: green)),
      const SizedBox(width: 11),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ساختار آماده دریافت بانک آفلاین', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text('اطلاعات فنی پس از بررسی منبع بارگذاری می‌شوند.', style: TextStyle(color: softText, fontSize: 10)),
      ])),
      const Icon(Icons.chevron_left_rounded, color: softText),
    ]),
  );
}

class ErrorSearchScreen extends StatefulWidget {
  const ErrorSearchScreen({super.key});
  @override
  State<ErrorSearchScreen> createState() => _ErrorSearchScreenState();
}

class _ErrorSearchScreenState extends State<ErrorSearchScreen> {
  final controller = TextEditingController();
  String category = 'همه';
  final categories = const ['همه', 'ایران‌رادیاتور', 'بوتان', 'لورچ', 'آریستون'];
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
            prefixIcon: const Icon(Icons.search_rounded, color: champagne),
            suffixIcon: IconButton(onPressed: controller.clear, icon: const Icon(Icons.close_rounded, color: softText)),
          ),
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
      Expanded(child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 76, height: 76, decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(24)), child: const Icon(Icons.manage_search_rounded, color: champagne, size: 38)),
            const SizedBox(height: 17),
            const Text('بانک کدهای خطا آماده بارگذاری است', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 7),
            const Text('در این مرحله فقط ساختار جستجو طراحی شده است. پس از ورود داده‌های تأییدشده، نتیجه‌ها بر اساس برند و مدل نمایش داده می‌شوند.', textAlign: TextAlign.center, style: TextStyle(color: softText, fontSize: 11, height: 1.8)),
          ]),
        ),
      )),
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
            icon: const Icon(Icons.add, size: 17),
            label: const Text('ثبت جدید', style: TextStyle(fontSize: 11)),
            style: FilledButton.styleFrom(backgroundColor: champagne, foregroundColor: ink),
          ),
        ]),
      ),
      Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: const [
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
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      const _PageHeader(title: 'پروفایل و تنظیمات', subtitle: 'مدیریت حساب کاربری و اشتراک'),
      Container(
        margin: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF1A2945), panel]),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: line),
        ),
        child: Row(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: champagne.withValues(alpha: .15), borderRadius: BorderRadius.circular(17)), child: const Icon(Icons.person_rounded, color: champagne, size: 29)),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('کاربر پکیج‌یار', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            SizedBox(height: 4),
            Text('برای تکمیل پروفایل وارد شوید', style: TextStyle(color: softText, fontSize: 10)),
          ])),
          TextButton(onPressed: () => _message(context, 'ورود به حساب', 'صفحات ورود با موبایل، کد تأیید و تکمیل پروفایل در مرحله بعد ساخته می‌شوند.'), child: const Text('ورود', style: TextStyle(color: champagne))),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: champagne.withValues(alpha: .3))),
          child: Row(children: [
            const Icon(Icons.workspace_premium_rounded, color: champagne, size: 30),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('اشتراک حرفه‌ای', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              SizedBox(height: 4),
              Text('دسترسی کامل به ابزارها و بانک تخصصی', style: TextStyle(color: softText, fontSize: 10)),
            ])),
            TextButton(onPressed: () => _message(context, 'اشتراک حرفه‌ای', 'صفحه معرفی پلن‌ها و پرداخت در مرحله بعدی اضافه می‌شود.'), child: const Text('مشاهده', style: TextStyle(color: champagne))),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      const _ProfileGroup(title: 'حساب کاربری', items: [
        _ProfileItem('ویرایش پروفایل', Icons.manage_accounts_outlined),
        _ProfileItem('امنیت و دستگاه‌ها', Icons.security_outlined),
      ]),
      const _ProfileGroup(title: 'تنظیمات و پشتیبانی', items: [
        _ProfileItem('تنظیمات برنامه', Icons.settings_outlined),
        _ProfileItem('به‌روزرسانی برنامه', Icons.system_update_alt_rounded),
        _ProfileItem('درباره پکیج‌یار', Icons.info_outline_rounded),
      ]),
      const _ProfileGroup(title: 'مدیریت محتوا', items: [
        _ProfileItem('پنل مدیریت بانک اطلاعاتی', Icons.admin_panel_settings_outlined),
        _ProfileItem('انتشار نسخه محتوا', Icons.cloud_upload_outlined),
      ]),
    ]),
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
      Padding(padding: const EdgeInsets.only(right: 3, bottom: 8), child: Text(title, style: const TextStyle(color: softText, fontSize: 11, fontWeight: FontWeight.bold))),
      Container(
        decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: line)),
        child: Column(children: [
          for (int i = 0; i < items.length; i++) ...[
            ListTile(
              dense: true,
              leading: Icon(items[i].icon, color: champagne, size: 21),
              title: Text(items[i].title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_left_rounded, color: softText, size: 19),
              onTap: () => _message(context, items[i].title, 'این بخش در مرحله تکمیل اسکلت اپلیکیشن فعال می‌شود.'),
            ),
            if (i != items.length - 1) const Divider(height: 1, indent: 52, endIndent: 12, color: line),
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
      Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      Text(subtitle, style: const TextStyle(color: softText, fontSize: 11)),
    ]),
  );
}

class FeatureScreen extends StatelessWidget {
  final Feature feature;
  const FeatureScreen({super.key, required this.feature});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: Text(feature.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Container(height: 1, color: line)),
      ),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF1A2945), panel]),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: line),
          ),
          child: Row(children: [
            Container(width: 48, height: 48, decoration: BoxDecoration(color: champagne.withValues(alpha: .13), borderRadius: BorderRadius.circular(14)), child: Icon(feature.icon, color: champagne, size: 27)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(feature.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(feature.subtitle, style: const TextStyle(color: softText, fontSize: 10)),
            ])),
          ]),
        ),
        const SizedBox(height: 18),
        const _NoticeCard(
          title: 'ساختار این بخش آماده است',
          detail: 'در مرحله بارگذاری داده‌ها، محتوای واقعی و تأییدشده به این صفحه متصل می‌شود. فعلاً هیچ کد خطا یا دستور تعمیر ساختگی نمایش داده نمی‌شود.',
          icon: Icons.layers_outlined,
        ),
        const SizedBox(height: 12),
        ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          collapsedBackgroundColor: panel,
          backgroundColor: panel,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: line)),
          collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: line)),
          leading: const Icon(Icons.verified_outlined, color: champagne),
          title: const Text('استاندارد اعتبارسنجی اطلاعات', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          children: const [
            Padding(
              padding: EdgeInsets.fromLTRB(15, 0, 15, 15),
              child: Text('هر داده فنی همراه برند، مدل، نسخه برد، منبع و وضعیت تأیید ثبت خواهد شد. داده‌های تأییدنشده از راهنمای قطعی تعمیر جدا می‌مانند.', style: TextStyle(color: softText, fontSize: 11, height: 1.8)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _SafetyNote(),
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
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(detail, style: const TextStyle(color: softText, fontSize: 11, height: 1.7)),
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
    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.shield_outlined, color: champagne, size: 21),
      SizedBox(width: 9),
      Expanded(child: Text('راهنماهای ایمنی هرگز شامل حذف یا دور زدن حفاظت‌های گاز، شعله، دود و دما نخواهند بود.', style: TextStyle(color: Color(0xFFE8D8B4), fontSize: 10, height: 1.7))),
    ]),
  );
}

void _message(BuildContext context, String title, String detail) {
  showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: panel,
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      content: Text(detail, style: const TextStyle(color: softText, fontSize: 12, height: 1.7)),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('باشه', style: TextStyle(color: champagne)))],
    ),
  );
}
