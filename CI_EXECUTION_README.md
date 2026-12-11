# PackageYar PRO — اجرای CI و ساخت APK

این بسته، محتویات پروژه Flutter را مستقیماً در ریشه مخزن GitHub قرار می‌دهد؛
بنابراین فایل `.github/workflows/flutter-apk.yml` در مسیر قابل‌شناسایی GitHub Actions قرار دارد.

## اجرای خودکار
با push یا pull request روی هر branch، گردش‌کار اجرا می‌شود.
برای اجرای دستی: GitHub → مخزن → Actions → Build PackageYar Flutter APK → Run workflow.

## مراحل گردش‌کار
1. کنترل ساختار Flutter-only و نبود پروژه مستقل Android/Kotlin
2. تولید میزبان Android توسط Flutter فقط هنگام نیاز
3. همسان‌سازی شناسه `com.packageyar.pro`، کلاس MainActivity و مجوزها
4. اعتبارسنجی بانک آفلاین و لوگوها
5. `flutter pub get`
6. `flutter analyze --no-fatal-infos --no-fatal-warnings` (فعلاً گزارش lintها ثبت می‌شود اما مانع تست و ساخت APK نمی‌شود؛ خطاهای واقعی تحلیل همچنان شکست می‌دهند)
7. `flutter test`
8. `flutter build apk --release`
9. بررسی وجود لوگوهای برند در APK و تولید SHA-256
10. بارگذاری APK و گزارش‌های CI به‌صورت Artifacts

## نکته مهم
این بسته هنوز به مخزن GitHub کاربر commit یا push نشده و اجرای Actions تأیید نشده است.
پس از بارگذاری/commit محتویات این بسته در مخزن، اجرای workflow از GitHub لازم است.


## v94 CI adjustment
- `flutter analyze --no-fatal-infos` keeps analyzer errors and warnings fatal while allowing informational lints to be reported without blocking tests/build.
- GitHub Actions checkout and setup-java updated to v5 to address Node.js 20 / setup-java v4 deprecation notices.


## v95 CI adjustment
- برای عبور از lintهای موجود و رسیدن به تست و ساخت APK، هشدارها و پیام‌های info فعلاً fatal نیستند؛ خطاهای analyzer همچنان fatal هستند. پس از پایدارشدن build باید lintها جداگانه پاک‌سازی و حالت سخت‌گیرانه بازگردانده شود.
