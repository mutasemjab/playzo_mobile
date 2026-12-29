# فحص الإصدار وتجهيزه

راجع [قائمة فحص التحديث والمتاجر](store-review.md) لاختبار البريد واللعب وتحديد الأعمال المتبقية قبل التقديم.

## الأدوات والتحقق

استُخدم Flutter 3.50.4 وDart 3.14.4 وJDK 21 وAndroid SDK 36. الحد الأدنى للمشروع Android 24 وiOS 15. على جهاز جديد جهّز أداة Flutter والإضافات الأصلية للمنصة ثم نفّذ الأوامر التالية.

```sh
flutter pub get --enforce-lockfile
flutter gen-l10n
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

يفحص الاختبار العادي تدفّق الحالة والواجهات والاتجاه والثيم ومقاسات الشاشة والأخطاء وإرسال النتائج. يختبر `test/api_flow_test.dart` العقود الفعلية عند تحديد PLAYZO_E2E فقط. يتحقق من الحساب، التفضيلات، القوائم، حالة اللعبة، الجولات، ترتيب البلد، التحديات، المشاركة، رفع صورة، تعديل اللعبة وإحصاءات المطور.

### خادم اختبار محلي مستقل

شغّل الأوامر التالية في جلسة PowerShell جديدة من مشروع Laravel على منفذ 8116 شاغر. تُنشئ قاعدة SQLite جديدة في مجلد الملفات المؤقتة. يرفع الاختبار صورة صغيرة إلى قرص local في Laravel، فاستخدم بيئة تطوير محلية. لا توجّه الاختبار إلى بيانات حقيقية.

```powershell
Set-Location C:\xampp\htdocs\playzo
$db = Join-Path $env:TEMP ("playzo-" + [guid]::NewGuid() + ".sqlite")
New-Item -ItemType File -Path $db
$env:APP_ENV = "testing"
$env:PLAYZO_TEST_OTP = "true"
$env:MAIL_MAILER = "array"
$env:APP_CONFIG_CACHE = "$db.config.php"
$env:APP_URL = "http://127.0.0.1:8116"
$env:DB_CONNECTION = "sqlite"
$env:DB_DATABASE = $db
$env:DB_FOREIGN_KEYS = "true"
$env:CACHE_DRIVER = "array"
$env:SESSION_DRIVER = "array"
php artisan migrate --seed
php artisan db:seed --class=PlayzoCatalogSeeder
php -S 127.0.0.1:8116 -t public server.php
```

من مجلد تطبيق Flutter نفّذ `.\tool\playzo.ps1 Contract`. أوقف خادم الاختبار بعد الانتهاء. الملفات الناتجة عن التحميل في بيئة التطوير منفصلة عن ملف SQLite.

## الخادم والتطبيق

1. حدّد المعرّف النهائي في Android وXcode وملفات الربط. ارفع رقم البناء في pubspec.yaml لكل إصدار جديد.
2. اضبط APP_URL على المضيف الفعلي مع HTTPS. يجب أن تأتي روابط المشاركة والأغلفة والألعاب المحلية من العنوان الصحيح. مرّر `API_BASE_URL` مع المسار الكامل المنتهي بـ `/api/v1`. الإعدادات المحلية خاصة بالتطوير.
3. فعّل مهام Laravel المجدولة للتحديات. اختبر اللغات، الجولات الموقّعة، انتهاء الجلسات، الروابط المنتهية، انقطاع الاتصال، وفتح الألعاب الخارجية داخل إطار معزول على أجهزة حقيقية.
4. راجع الأذونات وسياسة الخصوصية وإجراءات حذف الحساب والبيانات، دعم المستخدمين وحقوق نشر الألعاب ومحتوى المطوّرين قبل تقديم التطبيق. نص الخصوصية داخل التطبيق ملخّص. حذف الحساب ذاتيًا يحتاج إلى مسار في الخادم وواجهة مخصّصة. إحصاءات الإيرادات تقديرية ويحتاج الدفع الفعلي إلى نظام تسوية.
5. استبدل أمثلة مجلد deploy قبل نشرها. انشر `assetlinks.json` و`apple-app-site-association` من `/.well-known/` على مضيف روابط المشاركة باستخدام HTTPS وJSON. استخدم بصمة شهادة توقيع التطبيق لدى المتجر وApple Team ID. عدّل مسار `/s/*` إذا كان الخادم تحت مجلد فرعي. اختبر فتح رابط حقيقي من خارج التطبيق في حالتي التثبيت وعدم التثبيت.

## Android

انسخ android/key.properties.example محليًا إلى android/key.properties واملأ بيانات مفتاح الرفع المحفوظ خارج المشروع. لا ترفع الملف أو المفتاح إلى Git. يستخرج Gradle مضيف App Links من API_BASE_URL، ويرفض مسار البناء release إذا غاب HTTPS أو التوقيع. لا يوجد رجوع تلقائي إلى مفتاح debug.

```powershell
.\tool\playzo.ps1 Release -ApiUrl https://playzo.mutasemjaber.online/api/v1
```

ينتج الملف `build/app/outputs/bundle/release/app-release.aab`. يستخدم بناء الإصدار R8 مع قواعد ProGuard في `android/app/proguard-rules.pro` لتقليص شيفرة Java وKotlin وتمويه أسمائها وحذف الموارد غير المستخدمة.

ينسخ أمر `Release` ملف `build/app/outputs/mapping/release/mapping.txt` إلى `build/symbols/<version>/` بجوار رموز Dart. احتفظ بنسخة خاصة من هذا المجلد مع ملف الإصدار قبل تنظيف المشروع أو إعادة البناء. استخدم `retrace` مع ملف `mapping.txt` المطابق للبناء لاستعادة أسماء الدوال وأرقام الأسطر في تقارير أعطال Android. استخدم مسار اختبار داخلي قبل التوزيع.

## iOS

تحتاج إلى macOS وXcode وحساب مطوّر وتوقيع. افتح ios/Runner.xcworkspace واضبط Team وBundle Identifier وAssociated Domains وKeychain Sharing. تم ضبط PLAYZO_LINK_HOST في ios/Flutter/Links.xcconfig. عند تغيير المضيف يمكنك تجاوزه في LocalLinks.xcconfig دون بروتوكول أو مسار. استخدم مضيف روابط المشاركة نفسه.

```sh
flutter build ipa --release --dart-define=API_BASE_URL=https://playzo.mutasemjaber.online/api/v1 --obfuscate --split-debug-info=build/symbols/ios
```

تحقّق من المشغّل وحفظ الجلسة ورفع الصور والمشاركة على iPhone وiPad، ثم ارفع بناءً موقّعًا إلى TestFlight.

## الويب

```sh
flutter build web --release --no-web-resources-cdn --dart-define=API_BASE_URL=https://playzo.mutasemjaber.online/api/v1
```

استضف build/web على المضيف المسموح له بتضمين الألعاب. لتشغيل الألعاب التجريبية في الإنتاج استخدم نفس أصل Laravel وفق سياسة frame-ancestors. إذا اخترت مسارًا فرعيًا اضبط `--base-href` وتأكد من CORS ومسارات الملفات. للمعاينة المحلية فقط يمكن بناء الويب باستخدام `--dart-define=LOCAL_PREVIEW=true` على localhost أو 127.0.0.1.
