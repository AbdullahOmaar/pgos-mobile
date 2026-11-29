# pgos-mobile — تطبيق موبايل اوس (Flutter)

تطبيق المالك لإدارة الشركة من موبايله — صورة حية من قاعدة اوس (`pgos_`) + أفعال معتمدة محدودة.

- **الخطة:** `~/workspace/ops-system/PGOS-FLUTTER-APP-PLAN-2026-11-29.md`
- **العقود:** `~/workspace/ops-system/PGOS-FLUTTER-CONTRACTS-v1.md` (v1 — P1-T1)
- **الحالة:** P1-T2 — هيكل + CI + سطر إصدار. لا كود واجهة قبل العقود؛ الشاشات الحقيقية في P1-T3/P1-T6.

## التشغيل

```sh
flutter pub get
flutter gen-l10n
flutter run \
  --dart-define=SUPABASE_URL=<url> \
  --dart-define=SUPABASE_ANON_KEY=<publishable key>
```

بلا إعدادات بيئة يُقلع التطبيق بلا عميل Supabase (وضع دخاني للسبلاش).

### الفلافيورز (dev/prod)

فلافيورز مسماة حوالين نفس قيم dart-define — كل بيئة تشاور على إعداداتها
من غير تمرير قيم يدوي (`lib/core/config/app_config.dart`):

- `dev` (الافتراضي): مشروع teacher-app الحالي (`qkwdyqocazwhojpyifbv`).
- `prod`: مشروع اوس الجديد (`akmcnqthsloivdyqdcfn`).

العنوان افتراضه من الفلافيور، وقيمة `SUPABASE_URL` الصريحة تتجاوزه دائمًا؛
والمفتاح القابل للنشر يفضل من dart-define فقط — سكربت الإطلاق بيجلبه وقت
التشغيل من الاتصال المسجل (لا يُحفظ في الكود أبدًا):

```sh
scripts/run_flavor.sh dev    # أو prod
```

## بوابة الفحص

```sh
./scripts/check.sh   # pub get + gen-l10n + ARB parity + analyze + test
```

## ملاحظات

- اسم التطبيق/Bundle ID **محفوظ للمالك** — حزمة أندرويد/iOS مؤقتة (`com.example.pgos`) وتُستبدل عند إنشاء الريبو بقراره.
- الخطوط في `assets/fonts/` تُضاف في P1-T3 (IBM Plex Sans Arabic — OFL).
- مجلدا `android/` و`ios/` مولّدان بـ`flutter create` (SDK 3.50.1) بحزمة مؤقتة `com.example.pgos` — تُستبدل بقرار المالك عند إنشاء الريبو.
