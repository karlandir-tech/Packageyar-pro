# PackageYar PRO — Product & Technical Specification

## Product
Build a real, installable Android application named «پکیج‌یار هوشمند (PackageYar PRO)» for beginner and professional wall-mounted boiler technicians in Iran.

## Platform and UI
- Implementation target: Flutter/Dart; Android is only a generated Flutter platform host.
- Persian-only UI, RTL, Vazirmatn TTF bundled under Android resources.
- Palette: background #0A1024; card surface #1A2140; champagne gold #E3C77A; ivory text #F4ECD8; secondary text #8E93A8.
- 20dp rounded corners, thin gold strokes, subtle motion and haptic feedback, phone-responsive layouts.
- Bottom navigation: خانه | جستجوی خطا | سوابق | پروفایل.

## Screens and flows
- Onboarding: welcome → continue without account (free tier) or sign-in → verification code → profile completion.
- Home: prominent Smart Diagnosis action, 10-section grid, recent repairs.
- Brand selection → model selection.
- Error-code search → error detail: brand, model, board revision, source, verification status, expandable expert section.
- Diagnosis: brand/model/board revision plus error code or symptoms → prioritized causes → cause/repair detail (test method, component, solution, image, safety warning, save to history).
- Component guide and detail pages for pump, fan, gas valve, NTC, PCB, heat exchanger, and electrode.
- PCB diagrams with zoom and component legend.
- Visual training with beginner/pro levels and paid-content locks.
- Calculators: NTC, pressure transducer, water flow, multimeter guide.
- Repair history and report form: customer, phone, address, brand, model, error, component, cost, photo.
- Favorites for error codes, components, training, and schematics.
- Profile: edit profile, subscription management, paywall, settings, security/devices, admin panel, content publishing, and user-confirmed APK update.

## Data integrity and local storage
- Local SQLite database (Room) with tables/entities for brand, model, board revision, error code, cause, component, test method, schematic, training, source, favorite, and repair history.
- Every technical record must include brand, model, board_version, source, status (verified / needs_review), and dates.
- needs_review must be visibly labeled «نیازمند تأیید».
- Initial brand catalogue: بوتان، ایران‌رادیاتور، لورچ، ایساتیس، تاچی، شوفاژکار، آریستون، ایمرگاس، بوش، فرولی, and other common brands.
- Never fabricate error codes or technical specifications. Technical content enters the database only when supported by a traceable source and managed through the admin workflow.

## Offline/online behavior
- Search and diagnosis must work fully offline from the local database.
- When connected, retrieve delta content updates using content version numbers.
- Subscription validity must be verified server-side using secure tokens; never trust a local subscription flag.

## Backend and administration
- API hosted on Cloudflare Workers; Supabase database with Row Level Security enabled and correctly scoped on every exposed table.
- Web and in-app admin capabilities: users, subscriptions, content database editing, content version publishing, and APK release publishing.
- Roles: user and admin.

## Subscription
- Limited free tier (for example, selected brands and capped diagnosis usage).
- Paid professional tier unlocks all brands, schematics, training, and expert sections.
- Paywall includes price, billing period, restore-purchase action, terms, and privacy links.

## Safety
- Never provide instructions to bypass or disable gas, flame, flue/smoke, or temperature protections.
- Show a persistent safety warning on relevant pages.

## Architecture
- MVVM + Repository; Hilt or Koin; Room; Retrofit or Ktor; Navigation Compose.
- Separate data, domain, ui, sync, and billing modules.
- Maintainable, secure, extensible code.

## Delivery phases
### Version 1
Theme, navigation, home, local database, offline diagnosis and search, repair history, favorites, sign-in, and profile.
### Version 2
Schematics, training, calculators, subscriptions, synchronization, admin panel, and APK update flow.

## Acceptance criteria
- Installable Android APK builds successfully.
- Persian RTL layout works on Android phones.
- Offline search and diagnosis do not require a network.
- No fabricated technical records are shipped.
- All technical records show source and verification state.
- Safety restrictions are enforced in both content and UI.
- Server authorization and Supabase RLS are tested before production use.
