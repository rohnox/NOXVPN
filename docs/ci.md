# ساخت و CI

## روی همین کامپیوتر
```
powershell -File D:\nexusvpn\tools\ci-local.ps1          # بررسی‌ها و تست‌ها
powershell -File D:\nexusvpn\tools\ci-local.ps1 -Apk     # + ساخت APK
```
مراحل: دریافت پکیج‌ها ← برند به‌روز است؟ ← کلیدهای ترجمه ← فرمت ← analyze ← تست‌ها ← تست‌های عکس (golden) ← APK.

خروجی APK: `app\build\app\outputs\flutter-apk\` (یک فایل برای هر نوع پردازنده؛ برای گوشی‌های امروزی `app-arm64-v8a-release.apk`).

> قبل از هر APK که به کسی می‌دهی، عدد بعد از `+` در `app/pubspec.yaml` (`version: 0.1.0+N`) را یکی زیاد کن، وگرنه روی نسخه‌ی قبلی نصب نمی‌شود. روی گیتهاب این عدد خودکار است.

### APK نهایی برای پخش
```
powershell -File D:\nexusvpn\tools\build-apk.ps1 -Bump
```
شماره‌ی ساخت را یکی زیاد می‌کند، APK را با کلید انتشار می‌سازد، امضا را چک می‌کند و فایل‌ها را با اسم مرتب در `D:\nexusvpn-release\<نسخه>\` می‌گذارد (+ `SHA256SUMS.txt`). اگر مطمئن نیستی کدام را بفرستی، `...-universal.apk` روی همه‌ی گوشی‌ها نصب می‌شود.

ابزارها از `tools\env.ps1` تنظیم می‌شوند (فقط برای همان پنجره). گوگل مستقیم بسته است:
- Flutter و pub: `flutter-io.cn` (دانلود خود Flutter از `mirror.nju.edu.cn` چون سریع‌تر بود)
- Gradle (Google Maven، Maven Central، پلاگین‌ها): از پراکسی محلی v2rayN (`127.0.0.1:10808`) — وقتی پراکسی کار می‌کند سریع‌ترین راه است (~۹ مگابایت بر ثانیه).
- اگر پراکسی قطع بود: فایل `D:\nexusvpn-toolchain\gradle-home\init.d\google-mirror.gradle.off` را به `.gradle` تغییر نام بده تا همه‌چیز از آینه‌ی Tencent بیاید (مستقیم، ولی خیلی کندتر و گاهی قطع می‌شود).
- پکیج‌های Android SDK (platform-tools، platform 36، NDK 28.2): از `mirrors.cloud.tencent.com/AndroidSDK` (sha1 از فایل repository همان آینه)
- Go: `goproxy.cn`

## روی گیتهاب (بعد از ساخت ریپوی خصوصی)
`.github/workflows/ci.yml` روی هر push همین بررسی‌ها را اجرا می‌کند و APK را در بخش Artifacts همان اجرا می‌گذارد. آن‌جا آینه لازم نیست.

### امضای APK روی گیتهاب
بدون این دو secret، APK گیتهاب با کلید آزمایشی امضا می‌شود (فقط برای تست):
- `ANDROID_KEYSTORE_BASE64` — محتوای `<your-signing-folder>\release.p12` به base64:
  `[Convert]::ToBase64String([IO.File]::ReadAllBytes('<your-signing-folder>\release.p12'))`
- `ANDROID_KEYSTORE_PASSWORD` — همان رمز داخل `<your-signing-folder>\key.properties`

کلید امضا هرگز داخل ریپو نمی‌رود. از `<your-signing-folder>` دو نسخه‌ی پشتیبان نگه دار.

## تست‌های عکس (golden)
`app/test/golden/goldens/*.png` عکس واقعی صفحه‌ها با فونت وزیرمتن است. چون رندر فونت بین سیستم‌عامل‌ها کمی فرق دارد، این تست‌ها روی گیتهاب (لینوکس) اجرا نمی‌شوند و روی همین ویندوز چک می‌شوند. بعد از تغییر عمدی ظاهر:
```
flutter test --tags golden --update-goldens
```
