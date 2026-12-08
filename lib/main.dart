import 'package:flutter/material.dart';

void main() => runApp(const PackageYarApp());

const navy = Color(0xFF101A2B);
const navyLight = Color(0xFF1B2A40);
const gold = Color(0xFFE0B65A);
const pageBg = Color(0xFF0B1220);
const muted = Color(0xFF9EACC0);

class PackageYarApp extends StatelessWidget {
  const PackageYarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'پکیج‌یار PRO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: pageBg,
        colorScheme: const ColorScheme.dark(
          primary: gold, secondary: gold, surface: navy,
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;
  final searchController = TextEditingController();

  final modules = const [
    ModuleData('عیب‌یابی هوشمند', 'تشخیص مرحله‌به‌مرحله ایراد پکیج', Icons.manage_search_rounded),
    ModuleData('برند و مدل پکیج', 'انتخاب سازنده و مشاهده مدل‌ها', Icons.grid_view_rounded),
    ModuleData('جستجوی کد خطا', 'یافتن معنی خطا و راهکار رفع آن', Icons.qr_code_scanner_rounded),
    ModuleData('راهنمای تعمیر قطعات', 'آموزش تست و تعویض قطعات', Icons.build_circle_outlined),
    ModuleData('شماتیک و نقشه برد', 'نقشه‌خوانی و عیب‌یابی برد الکترونیکی', Icons.memory_rounded),
    ModuleData('آموزش تصویری', 'آموزش مهارت‌های تعمیراتی', Icons.play_circle_outline_rounded),
    ModuleData('ابزارهای محاسباتی', 'اندازه‌گیری و محاسبات کاربردی', Icons.calculate_outlined),
    ModuleData('سوابق تعمیرات', 'ثبت و مرور پرونده‌های تعمیر', Icons.history_rounded),
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void openModule(ModuleData module) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ModulePage(module: module),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _header()),
              SliverToBoxAdapter(child: _welcomeCard()),
              SliverToBoxAdapter(child: _searchBox()),
              SliverToBoxAdapter(child: _sectionTitle('دسترسی سریع', 'همه ابزارهای موردنیاز تعمیرکار')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => ModuleCard(
                      data: modules[index],
                      onTap: () => openModule(modules[index]),
                    ),
                    childCount: modules.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.12,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _offlineBanner()),
              const SliverToBoxAdapter(child: SizedBox(height: 22)),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: navy,
          indicatorColor: gold.withOpacity(.16),
          selectedIndex: selectedTab,
          onDestinationSelected: (i) => setState(() => selectedTab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'خانه'),
            NavigationDestination(icon: Icon(Icons.book_outlined), label: 'دانشنامه'),
            NavigationDestination(icon: Icon(Icons.bookmark_border), label: 'ذخیره‌ها'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'حساب من'),
          ],
        ),
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
    child: Row(children: [
      Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [gold, Color(0xFF9D7130)]),
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Icon(Icons.local_fire_department_rounded, color: navy, size: 29),
      ),
      const SizedBox(width: 12),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('پکیج‌یار', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.4)),
        Text('PRO  •  دستیار تخصصی تعمیرکار', style: TextStyle(color: muted, fontSize: 11)),
      ])),
      IconButton(
        onPressed: () => _showInfo(),
        icon: const Icon(Icons.notifications_none_rounded, color: gold),
        style: IconButton.styleFrom(backgroundColor: navyLight),
      ),
    ]),
  );

  Widget _welcomeCard() => Container(
    margin: const EdgeInsets.symmetric(horizontal: 18),
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topRight, end: Alignment.bottomLeft,
        colors: [Color(0xFF263B59), Color(0xFF142238), Color(0xFF111C2E)],
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: gold.withOpacity(.28)),
    ),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('همراه مطمئن تعمیرات شما', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 7),
        const Text('از تشخیص عیب تا تعمیر تخصصی برد', style: TextStyle(color: Color(0xFFC1CDDC), fontSize: 12)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(9)),
          child: const Text('شروع عیب‌یابی  ←', style: TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ])),
      const SizedBox(width: 8),
      const Icon(Icons.settings_suggest_rounded, size: 74, color: gold),
    ]),
  );

  Widget _searchBox() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
    child: TextField(
      controller: searchController,
      onSubmitted: (value) => Navigator.push(context, MaterialPageRoute(
        builder: (_) => SearchPage(query: value),
      )),
      decoration: InputDecoration(
        hintText: 'جستجوی برند، مدل یا کد خطا...',
        hintStyle: const TextStyle(color: muted, fontSize: 13),
        prefixIcon: const Icon(Icons.search_rounded, color: gold),
        suffixIcon: IconButton(
          icon: const Icon(Icons.arrow_circle_left_rounded, color: gold),
          onPressed: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => SearchPage(query: searchController.text),
          )),
        ),
        filled: true, fillColor: navy,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withOpacity(.06))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withOpacity(.07))),
      ),
    ),
  );

  Widget _sectionTitle(String title, String subtitle) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(fontSize: 11, color: muted)),
    ]),
  );

  Widget _offlineBanner() => Container(
    margin: const EdgeInsets.symmetric(horizontal: 18),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: const Color(0xFF132B2A), borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF28544D))),
    child: const Row(children: [
      Icon(Icons.cloud_off_rounded, color: Color(0xFF75D6B2)),
      SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('آماده استفاده در حالت آفلاین', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFB8F0D8))),
        Text('بانک اطلاعات پایه روی دستگاه در دسترس خواهد بود.', style: TextStyle(fontSize: 10, color: Color(0xFF9BC8B8))),
      ])),
    ]),
  );

  void _showInfo() => showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: navy,
      title: const Text('پکیج‌یار PRO'),
      content: const Text('نسخه آغازین بازسازی Flutter. بانک خطا و محتوای تخصصی در مرحله‌های بعد تکمیل می‌شود.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('متوجه شدم'))],
    ),
  );
}

class ModuleData {
  final String title, subtitle;
  final IconData icon;
  const ModuleData(this.title, this.subtitle, this.icon);
}

class ModuleCard extends StatelessWidget {
  final ModuleData data;
  final VoidCallback onTap;
  const ModuleCard({super.key, required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: navy,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(.065)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 43, height: 43,
            decoration: BoxDecoration(color: gold.withOpacity(.12), borderRadius: BorderRadius.circular(13)),
            child: Icon(data.icon, color: gold, size: 24),
          ),
          const Spacer(),
          Text(data.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(data.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, fontSize: 10, height: 1.5)),
        ]),
      ),
    ),
  );
}

class ModulePage extends StatelessWidget {
  final ModuleData module;
  const ModulePage({super.key, required this.module});

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: Text(module.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 54, height: 54, decoration: BoxDecoration(color: gold.withOpacity(.13), borderRadius: BorderRadius.circular(16)), child: Icon(module.icon, color: gold, size: 29)),
            const SizedBox(width: 13),
            Expanded(child: Text(module.subtitle, style: const TextStyle(color: muted, fontSize: 13))),
          ]),
          const SizedBox(height: 24),
          const Text('برای شروع، موضوع موردنظر را انتخاب کنید.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          const InfoTile(icon: Icons.info_outline, title: 'محتوای تخصصی در حال آماده‌سازی', detail: 'این بخش در نسخه‌های بعدی با اطلاعات تأییدشده برندها، مدل‌ها و روش‌های عیب‌یابی تکمیل می‌شود.'),
          const SizedBox(height: 10),
          const InfoTile(icon: Icons.offline_pin_outlined, title: 'طراحی با رویکرد آفلاین', detail: 'هدف این است که اطلاعات اصلی بدون نیاز به اینترنت در دسترس تعمیرکار باشد.'),
        ]),
      ),
    ),
  );
}

class InfoTile extends StatelessWidget {
  final IconData icon;
  final String title, detail;
  const InfoTile({super.key, required this.icon, required this.title, required this.detail});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white.withOpacity(.06))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: gold),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 5),
        Text(detail, style: const TextStyle(color: muted, fontSize: 11, height: 1.6)),
      ])),
    ]),
  );
}

class SearchPage extends StatelessWidget {
  final String query;
  const SearchPage({super.key, required this.query});
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('نتایج جستجو')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('عبارت جستجو: ${query.isEmpty ? 'بدون عبارت' : query}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          const InfoTile(icon: Icons.search_off_rounded, title: 'هنوز نتیجه‌ای در بانک اطلاعات ثبت نشده', detail: 'پس از تکمیل بانک برندها، مدل‌ها و کدهای خطا، نتایج دقیق در این صفحه نمایش داده می‌شود.'),
        ]),
      ),
    ),
  );
}
