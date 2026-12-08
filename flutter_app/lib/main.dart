import 'package:flutter/material.dart';

void main() => runApp(const PackageYarApp());

class P {
  static const bg = Color(0xFF080F1D);
  static const surface = Color(0xFF111D2E);
  static const surface2 = Color(0xFF19283D);
  static const line = Color(0xFF293B52);
  static const gold = Color(0xFFE7B85F);
  static const gold2 = Color(0xFFFFD98A);
  static const white = Color(0xFFF4F6FA);
  static const muted = Color(0xFF93A3B8);
  static const blue = Color(0xFF67A9E8);
  static const green = Color(0xFF59C49A);
  static const red = Color(0xFFE78383);
}

class PackageYarApp extends StatelessWidget {
  const PackageYarApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'پکیج‌یار PRO',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: P.bg,
      colorScheme: const ColorScheme.dark(
        primary: P.gold, secondary: P.blue, surface: P.surface,
        onPrimary: P.bg, onSurface: P.white,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: P.bg, foregroundColor: P.white, elevation: 0,
        centerTitle: false, titleTextStyle: TextStyle(
          color: P.white, fontSize: 18, fontWeight: FontWeight.w800),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: P.surface,
        hintStyle: const TextStyle(color: P.muted, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: P.line)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: P.line)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: P.gold, width: 1.3)),
      ),
    ),
    builder: (context, child) => Directionality(
      textDirection: TextDirection.rtl, child: child ?? const SizedBox.shrink()),
    home: const MainShell(),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int tab = 0;
  final pages = const [HomePage(), DiagnosisPage(), BrandPage(), RepairPage(), ToolsPage()];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: tab, children: pages)),
    bottomNavigationBar: NavigationBar(
      height: 68, backgroundColor: P.surface,
      indicatorColor: P.gold.withValues(alpha: .15),
      selectedIndex: tab,
      onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'خانه'),
        NavigationDestination(icon: Icon(Icons.search_rounded), label: 'عیب‌یابی'),
        NavigationDestination(icon: Icon(Icons.local_fire_department_outlined), label: 'برندها'),
        NavigationDestination(icon: Icon(Icons.build_circle_outlined), label: 'تعمیرات'),
        NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'ابزارها'),
      ],
    ),
  );
}

class PageFrame extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const PageFrame({super.key, required this.child,
    this.padding = const EdgeInsets.fromLTRB(18, 12, 18, 24)});
  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [SliverPadding(
      padding: padding,
      sliver: SliverToBoxAdapter(child: child),
    )],
  );
}

class TopHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showProfile;
  const TopHeader({super.key, required this.title, required this.subtitle,
    this.showProfile = true});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 19),
    child: Row(children: [
      Container(width: 43, height: 43,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [P.gold2, P.gold]),
          borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.settings_suggest_rounded, color: P.bg, size: 26)),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900,
          color: P.white)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(fontSize: 11, color: P.muted)),
      ])),
      if (showProfile) ...[
        IconButton(onPressed: () => pushPage(context, const GenericInfoPage(
          title: 'اعلان‌ها', subtitle: 'اعلان‌های برنامه')),
          icon: const Icon(Icons.notifications_none_rounded, color: P.gold),
          style: IconButton.styleFrom(backgroundColor: P.surface)),
        const SizedBox(width: 5),
        IconButton(onPressed: () => pushPage(context, const GenericInfoPage(
          title: 'پروفایل کاربر', subtitle: 'تنظیمات حساب کاربری')),
          icon: const Icon(Icons.person_outline_rounded, color: P.gold),
          style: IconButton.styleFrom(backgroundColor: P.surface)),
      ],
    ]),
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12, top: 21),
    child: Row(children: [
      Container(width: 3, height: 18, decoration: BoxDecoration(
        color: P.gold, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 9),
      Expanded(child: Text(title, style: const TextStyle(
        color: P.white, fontSize: 15, fontWeight: FontWeight.w800))),
      if (action != null) TextButton(onPressed: onAction,
        child: Text(action!, style: const TextStyle(color: P.gold, fontSize: 11))),
    ]),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const TopHeader(title: 'پکیج‌یار PRO', subtitle: 'دستیار تخصصی تعمیرکاران پکیج'),
      Container(
        width: double.infinity, padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(23),
          gradient: const LinearGradient(begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF263D59), Color(0xFF15263B), Color(0xFF101A2A)]),
          border: Border.all(color: P.gold.withValues(alpha: .32))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.bolt_rounded, color: P.gold2, size: 17),
            const SizedBox(width: 5),
            const Text('همراه هوشمند تعمیرکار', style: TextStyle(
              color: P.gold2, fontSize: 11, fontWeight: FontWeight.w700)),
            const Spacer(),
            Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(color: P.green.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(20)),
              child: const Text('آفلاین', style: TextStyle(color: P.green, fontSize: 10))),
          ]),
          const SizedBox(height: 17),
          const Text('عیب‌یابی سریع،\nتعمیر اصولی و مطمئن',
            style: TextStyle(fontSize: 25, height: 1.45,
              fontWeight: FontWeight.w900, color: P.white)),
          const SizedBox(height: 7),
          const Text('کد خطا، مدل دستگاه یا نشانه خرابی را جست‌وجو کن.',
            style: TextStyle(color: P.muted, fontSize: 12, height: 1.7)),
          const SizedBox(height: 17),
          InkWell(
            onTap: () => pushPage(context, const DiagnosisPage()),
            borderRadius: BorderRadius.circular(14),
            child: Container(height: 48, padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(color: P.gold, borderRadius: BorderRadius.circular(14)),
              child: const Row(children: [
                Icon(Icons.manage_search_rounded, color: P.bg),
                SizedBox(width: 9),
                Text('شروع عیب‌یابی', style: TextStyle(color: P.bg,
                  fontWeight: FontWeight.w900, fontSize: 13)),
                Spacer(),
                Icon(Icons.arrow_back_rounded, color: P.bg),
              ]),
            ),
          ),
        ]),
      ),
      const SectionTitle('دسترسی سریع'),
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.62,
        children: [
          HomeAction(icon: Icons.search_rounded, title: 'جستجوی کد خطا',
            subtitle: 'علت و راه‌حل ایراد', onTap: () => pushPage(context, const DiagnosisPage())),
          HomeAction(icon: Icons.local_fire_department_rounded, title: 'برند و مدل پکیج',
            subtitle: 'بانک سازندگان', onTap: () => pushPage(context, const BrandPage())),
          HomeAction(icon: Icons.memory_rounded, title: 'تعمیر برد الکترونیک',
            subtitle: 'قطعات و شماتیک', onTap: () => pushPage(context, const BoardPage())),
          HomeAction(icon: Icons.menu_book_rounded, title: 'آموزش تعمیرات',
            subtitle: 'راهنمای تخصصی', onTap: () => pushPage(context, const RepairPage())),
          HomeAction(icon: Icons.calculate_outlined, title: 'ابزار محاسباتی',
            subtitle: 'تست و اندازه‌گیری', onTap: () => pushPage(context, const ToolsPage())),
          HomeAction(icon: Icons.history_rounded, title: 'سوابق تعمیرات',
            subtitle: 'گزارش کارها', onTap: () => pushPage(context, const GenericInfoPage(
              title: 'سوابق تعمیرات', subtitle: 'سوابق ذخیره‌شده تعمیرکار'))),
        ],
      ),
      const SectionTitle('بانک اطلاعات تخصصی', action: 'مشاهده همه',
        onAction: () => pushPage(context, const BrandPage())),
      const FeatureStrip(icon: Icons.local_fire_department_rounded,
        title: 'برندها و مدل‌های پکیج', subtitle: 'انتخاب دستگاه و مشاهده کدهای خطا'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.memory_rounded,
        title: 'راهنمای تعمیر برد', subtitle: 'شناخت قطعات، تست و مسیرهای عیب‌یابی'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.electrical_services_rounded,
        title: 'بانک قطعات', subtitle: 'سنسور، پمپ، فن، شیر گاز و مبدل'),
      const SectionTitle('کدهای خطای منتخب'),
      const ErrorRow(code: 'E01', title: 'عدم تشکیل شعله', brand: 'نمونه آموزشی'),
      const SizedBox(height: 8),
      const ErrorRow(code: 'E02', title: 'فعال شدن حفاظت حرارتی', brand: 'نمونه آموزشی'),
      const SizedBox(height: 8),
      const ErrorRow(code: 'E10', title: 'اختلال فشار مدار گرمایش', brand: 'نمونه آموزشی'),
      const SizedBox(height: 8),
      const Text('کدهای بالا صرفاً نمونه نمایشی‌اند؛ معنی خطا به برند و مدل وابسته است.',
        style: TextStyle(color: P.muted, fontSize: 10, height: 1.6)),
    ],
  ));
}

class HomeAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const HomeAction({super.key, required this.icon, required this.title,
    required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: P.surface, borderRadius: BorderRadius.circular(17),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(17),
      child: Container(padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(17),
          border: Border.all(color: P.line.withValues(alpha: .8))),
        child: Row(children: [
          Container(width: 39, height: 39,
            decoration: BoxDecoration(color: P.gold.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: P.gold, size: 21)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: P.white, fontSize: 11,
                  fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: P.muted, fontSize: 9)),
            ])),
        ]),
      ),
    ),
  );
}

class FeatureStrip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const FeatureStrip({super.key, required this.icon, required this.title,
    required this.subtitle});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
    decoration: BoxDecoration(color: P.surface,
      borderRadius: BorderRadius.circular(15), border: Border.all(color: P.line)),
    child: Row(children: [
      Icon(icon, color: P.gold, size: 23),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: P.white, fontSize: 12,
          fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: P.muted, fontSize: 10)),
      ])),
      const Icon(Icons.chevron_left_rounded, color: P.muted),
    ]),
  );
}

class DiagnosisPage extends StatefulWidget {
  const DiagnosisPage({super.key});
  @override
  State<DiagnosisPage> createState() => _DiagnosisPageState();
}
class _DiagnosisPageState extends State<DiagnosisPage> {
  final controller = TextEditingController();
  String filter = 'همه';
  final samples = const [
    ('E01', 'عدم تشکیل شعله', 'احتراق'),
    ('E02', 'فعال شدن ترموستات حد', 'ایمنی'),
    ('E10', 'افت فشار مدار گرمایش', 'فشار'),
    ('E25', 'اختلال گردش آب', 'گردش آب'),
    ('A03', 'خطای تخلیه دود', 'فن و دودکش'),
  ];
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final q = controller.text.trim().toLowerCase();
    final list = samples.where((e) =>
      (filter == 'همه' || e.$3 == filter) &&
      (q.isEmpty || e.$1.toLowerCase().contains(q) || e.$2.contains(q))).toList();
    return PageFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const TopHeader(title: 'عیب‌یابی و کد خطا', subtitle: 'جستجو بر اساس کد یا نشانه خرابی'),
      TextField(controller: controller, onChanged: (_) => setState(() {}),
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(
          hintText: 'مثلاً E01 یا عدم تشکیل شعله',
          prefixIcon: Icon(Icons.search, color: P.gold),
          suffixIcon: Icon(Icons.tune_rounded, color: P.muted),
        )),
      const SectionTitle('دسته‌بندی خطاها'),
      Wrap(spacing: 7, runSpacing: 7, children: ['همه','احتراق','ایمنی','فشار','گردش آب','فن و دودکش']
        .map((v) => ChoiceChip(label: Text(v), selected: filter == v,
          onSelected: (_) => setState(() => filter = v),
          selectedColor: P.gold.withValues(alpha: .2),
          backgroundColor: P.surface,
          side: BorderSide(color: filter == v ? P.gold : P.line),
          labelStyle: TextStyle(color: filter == v ? P.gold2 : P.muted, fontSize: 11))).toList()),
      const SectionTitle('نتایج جستجو'),
      if (list.isEmpty) const EmptyState(text: 'موردی پیدا نشد؛ کد یا عبارت دیگری وارد کن.'),
      ...list.map((e) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: ErrorRow(code: e.$1, title: e.$2, brand: 'دسته: ${e.$3}',
          onTap: () => pushPage(context, ErrorDetailPage(code: e.$1, title: e.$2))),
      )),
      const SizedBox(height: 8),
      const Text('توجه: این موارد داده نمونه برای طراحی هستند. بانک خطای معتبر باید به تفکیک برند و مدل تکمیل شود.',
        style: TextStyle(color: P.muted, fontSize: 10, height: 1.7)),
    ]));
  }
}

class ErrorRow extends StatelessWidget {
  final String code;
  final String title;
  final String brand;
  final VoidCallback? onTap;
  const ErrorRow({super.key, required this.code, required this.title,
    required this.brand, this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: P.surface, borderRadius: BorderRadius.circular(15),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(15),
      child: Padding(padding: const EdgeInsets.all(13), child: Row(children: [
        Container(width: 58, height: 45, alignment: Alignment.center,
          decoration: BoxDecoration(color: P.gold.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(11)),
          child: Text(code, textDirection: TextDirection.ltr,
            style: const TextStyle(color: P.gold2, fontWeight: FontWeight.w900, fontSize: 15))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: P.white, fontSize: 12,
            fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(brand, style: const TextStyle(color: P.muted, fontSize: 10)),
        ])),
        const Icon(Icons.chevron_left_rounded, color: P.muted),
      ])),
    ),
  );
}

class ErrorDetailPage extends StatelessWidget {
  final String code;
  final String title;
  const ErrorDetailPage({super.key, required this.code, required this.title});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('جزئیات کد خطا')),
    body: PageFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: double.infinity, padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(color: P.surface, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: P.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('کد خطا', style: TextStyle(color: P.muted, fontSize: 11)),
          const SizedBox(height: 7),
          Text(code, textDirection: TextDirection.ltr,
            style: const TextStyle(color: P.gold2, fontSize: 30, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Text(title, style: const TextStyle(color: P.white, fontSize: 16,
            fontWeight: FontWeight.w800)),
        ])),
      const SectionTitle('علت‌های احتمالی'),
      const BulletLine('خرابی یا قطع بودن قطعه مرتبط'),
      const BulletLine('اتصال نامناسب سیم‌کشی یا سوکت'),
      const BulletLine('اختلال در شرایط کاری دستگاه'),
      const SectionTitle('مراحل بررسی'),
      const StepLine(number: '۱', text: 'مدل دقیق پکیج و دفترچه فنی آن را بررسی کن.'),
      const StepLine(number: '۲', text: 'دستگاه را ایمن و طبق دستورالعمل سازنده از برق جدا کن.'),
      const StepLine(number: '۳', text: 'اتصالات و قطعات مرتبط را با ابزار مناسب آزمایش کن.'),
      const SectionTitle('نکته فنی'),
      const Text('معنی این کد بین برندها و حتی مدل‌های مختلف یک برند متفاوت است. تا زمان تعیین برند و مدل، این صفحه فقط قالب نمایشی است.',
        style: TextStyle(color: P.muted, fontSize: 12, height: 1.8)),
    ])),
  );
}

class BrandPage extends StatefulWidget {
  const BrandPage({super.key});
  @override
  State<BrandPage> createState() => _BrandPageState();
}
class _BrandPageState extends State<BrandPage> {
  final controller = TextEditingController();
  final brands = const [
    ('ایران رادیاتور','IR', 'پکیج دیواری'),
    ('بوتان','B', 'پکیج دیواری'),
    ('بوش','BSH', 'پکیج و سیستم گرمایشی'),
    ('آریستون','AR', 'پکیج دیواری'),
    ('لورچ','L', 'پکیج دیواری'),
    ('فرولی','F', 'پکیج دیواری'),
    ('ایساتیس','IS', 'پکیج دیواری'),
    ('بایکان','BY', 'پکیج دیواری'),
  ];
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final filtered = brands.where((b) => b.$1.contains(controller.text)).toList();
    return PageFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const TopHeader(title: 'برندهای پکیج', subtitle: 'ابتدا سازنده، سپس مدل دستگاه را انتخاب کن'),
      TextField(controller: controller, onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(hintText: 'جستجوی نام برند...',
          prefixIcon: Icon(Icons.search, color: P.gold))),
      const SectionTitle('انتخاب سازنده'),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        itemCount: filtered.length, gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.55),
        itemBuilder: (context, i) {
          final b = filtered[i];
          return InkWell(onTap: () => pushPage(context, BrandModelsPage(brand: b.$1)),
            borderRadius: BorderRadius.circular(17),
            child: Container(padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(color: P.surface, borderRadius: BorderRadius.circular(17),
                border: Border.all(color: P.line)),
              child: Row(children: [
                Container(width: 43, height: 43, alignment: Alignment.center,
                  decoration: BoxDecoration(color: P.gold.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(13)),
                  child: Text(b.$2, textAlign: TextAlign.center,
                    style: const TextStyle(color: P.gold2, fontSize: 13, fontWeight: FontWeight.w900))),
                const SizedBox(width: 9),
                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(b.$1, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: P.white, fontSize: 12, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(b.$3, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: P.muted, fontSize: 9)),
                  ])),
                const Icon(Icons.chevron_left, color: P.muted, size: 18),
              ])),
          );
        },
      ),
      const SizedBox(height: 14),
      const Text('فهرست برندها فعلاً نمونه اولیه است و با بانک اطلاعات تأییدشده تکمیل می‌شود.',
        style: TextStyle(color: P.muted, fontSize: 10, height: 1.7)),
    ]));
  }
}

class BrandModelsPage extends StatelessWidget {
  final String brand;
  const BrandModelsPage({super.key, required this.brand});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(brand)),
    body: PageFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('مدل‌های $brand', style: const TextStyle(color: P.white,
        fontSize: 20, fontWeight: FontWeight.w900)),
      const SizedBox(height: 7),
      const Text('مدل دستگاه را انتخاب کن تا کدهای خطا و راهنمای تعمیر نمایش داده شود.',
        style: TextStyle(color: P.muted, fontSize: 11, height: 1.7)),
      const SectionTitle('مدل‌های دستگاه'),
      ...['سری دیجیتال','سری آنالوگ','مدل فن‌دار','مدل بدون فن'].map((m) =>
        Padding(padding: const EdgeInsets.only(bottom: 9),
          child: FeatureStrip(icon: Icons.fireplace_rounded, title: m,
            subtitle: 'ورود به فهرست خطاها و اطلاعات فنی'))),
      const Text('نام مدل‌ها در این مرحله صرفاً نمایشی است؛ برای استفاده تعمیرگاهی باید با مدل‌های واقعی هر برند جایگزین شود.',
        style: TextStyle(color: P.muted, fontSize: 10, height: 1.7)),
    ])),
  );
}

class RepairPage extends StatelessWidget {
  const RepairPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      const TopHeader(title: 'راهنمای تعمیرات', subtitle: 'آموزش قطعات و روش‌های عیب‌یابی'),
      const SectionTitle('دسته‌بندی تعمیرات'),
      const FeatureStrip(icon: Icons.sensors_rounded, title: 'سنسورها و ترمیستورها',
        subtitle: 'تست، مقادیر و علائم خرابی'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.water_drop_outlined, title: 'پمپ و مدار آب',
        subtitle: 'هواگیری، گیرپاژ و تست عملکرد'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.air_rounded, title: 'فن و پرشر سوئیچ',
        subtitle: 'بررسی مسیر دود و تخلیه'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.local_fire_department_outlined, title: 'شیر گاز و جرقه‌زن',
        subtitle: 'بررسی ایمن سیستم احتراق'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.memory_rounded, title: 'برد الکترونیکی',
        subtitle: 'تست تغذیه، رله‌ها و قطعات'),
      const SectionTitle('محتوای آموزشی'),
      const StepLine(number: '۱', text: 'شناخت عملکرد قطعه و علائم خرابی'),
      const StepLine(number: '۲', text: 'روش تست با مولتی‌متر و ابزار مناسب'),
      const StepLine(number: '۳', text: 'تحلیل نتیجه تست و تصمیم تعمیر یا تعویض'),
    ],
  ));
}

class BoardPage extends StatelessWidget {
  const BoardPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تعمیر برد الکترونیکی')),
    body: PageFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('مرجع تخصصی برد پکیج', style: TextStyle(color: P.white,
        fontSize: 20, fontWeight: FontWeight.w900)),
      const SizedBox(height: 7),
      const Text('انتخاب بخش موردنظر برای بررسی مدار و قطعات',
        style: TextStyle(color: P.muted, fontSize: 11)),
      const SectionTitle('بخش‌های برد'),
      const FeatureStrip(icon: Icons.power_rounded, title: 'مدار تغذیه',
        subtitle: 'ورودی برق، فیوز، یکسوساز و رگولاتور'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.toggle_on_outlined, title: 'رله‌ها و خروجی‌ها',
        subtitle: 'فرمان پمپ، فن و شیر گاز'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.sensors_outlined, title: 'ورودی سنسورها',
        subtitle: 'مدار NTC و ورودی‌های کنترلی'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.schema_outlined, title: 'شماتیک و نقشه مدار',
        subtitle: 'نقشه وابسته به برند و شماره برد'),
      const SectionTitle('هشدار ایمنی'),
      const Text('تست برد متصل به برق شهر خطر برق‌گرفتگی و آتش‌سوزی دارد. عیب‌یابی عملی باید توسط فرد ماهر و با رعایت روش ایمن انجام شود.',
        style: TextStyle(color: P.red, fontSize: 12, height: 1.8)),
    ])),
  );
}

class ToolsPage extends StatelessWidget {
  const ToolsPage({super.key});
  @override
  Widget build(BuildContext context) => PageFrame(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      const TopHeader(title: 'ابزارهای تعمیرکار', subtitle: 'اندازه‌گیری و محاسبات کاربردی'),
      const FeatureStrip(icon: Icons.thermostat_outlined, title: 'جدول مقاومت NTC',
        subtitle: 'مقایسه مقاومت سنسور با دما'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.speed_rounded, title: 'تبدیل واحد فشار',
        subtitle: 'bar، psi و kPa'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.electrical_services_outlined, title: 'راهنمای مولتی‌متر',
        subtitle: 'اندازه‌گیری ولتاژ، مقاومت و پیوستگی'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.calculate_outlined, title: 'ماشین‌حساب فنی',
        subtitle: 'محاسبات سریع تعمیرگاهی'),
      const SectionTitle('سوابق و امکانات شخصی'),
      const FeatureStrip(icon: Icons.history_rounded, title: 'سوابق تعمیرات',
        subtitle: 'ثبت دستگاه، ایراد، قطعه و نتیجه کار'),
      const SizedBox(height: 9),
      const FeatureStrip(icon: Icons.bookmark_border_rounded, title: 'علاقه‌مندی‌ها',
        subtitle: 'خطاها و آموزش‌های ذخیره‌شده'),
    ],
  ));
}

class GenericInfoPage extends StatelessWidget {
  final String title;
  final String subtitle;
  const GenericInfoPage({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(child: Padding(padding: const EdgeInsets.all(25),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.construction_rounded, color: P.gold, size: 44),
        const SizedBox(height: 13),
        Text(title, style: const TextStyle(color: P.white,
          fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 7),
        Text(subtitle, textAlign: TextAlign.center,
          style: const TextStyle(color: P.muted, fontSize: 12)),
      ]))),
  );
}

class EmptyState extends StatelessWidget {
  final String text;
  const EmptyState({super.key, required this.text});
  @override
  Widget build(BuildContext context) => Container(width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: P.surface, borderRadius: BorderRadius.circular(15)),
    child: Text(text, textAlign: TextAlign.center,
      style: const TextStyle(color: P.muted, fontSize: 12)));
}

class BulletLine extends StatelessWidget {
  final String text;
  const BulletLine(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.circle, size: 7, color: P.gold),
      const SizedBox(width: 9),
      Expanded(child: Text(text, style: const TextStyle(
        color: P.white, fontSize: 12, height: 1.6))),
    ]),
  );
}

class StepLine extends StatelessWidget {
  final String number;
  final String text;
  const StepLine({super.key, required this.number, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 27, height: 27, alignment: Alignment.center,
        decoration: BoxDecoration(color: P.gold.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(9)),
        child: Text(number, style: const TextStyle(color: P.gold2,
          fontWeight: FontWeight.w900, fontSize: 11))),
      const SizedBox(width: 10),
      Expanded(child: Padding(padding: const EdgeInsets.only(top: 3),
        child: Text(text, style: const TextStyle(color: P.white,
          fontSize: 12, height: 1.7)))),
    ]),
  );
}

void pushPage(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}
