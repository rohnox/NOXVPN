# CHANGELOG

## 0.1.0 (1) — 2026-11-17 — فاز ۰: پایه
- برند مرکزی در `brand/` با تولید خودکار اسم اپ، شناسه‌ی پکیج، آیکون‌ها و اسپلش
- ۷ تم (بنفش ملایم، آبی یخی، شفق، آبی مینیمال، زرد مینیمال، صورتی مینیمال، مشکی خالص)
- فارسی و انگلیسی کامل، راست‌به‌چپ؛ ۶ زبان دیگر «در انتظار ترجمه»؛ تقویم شمسی/میلادی؛ اعداد فارسی/لاتین
- پایگاه داده‌ی محلی با مایگریشن نسخه‌دار؛ حافظه‌ی امن برای رمزها و لینک‌ها
- صفحه‌ها: اولین اجرا، خانه (کسوف در حالت قطع)، تنظیمات، تم، ظاهر، زبان، درباره (+ گزارش مشکل)
- بقیه‌ی بخش‌ها با برچسب «بعداً» و شماره‌ی فاز؛ هیچ اتصال یا عدد ساختگی
- تست‌ها، بررسی خودکار ترجمه‌ها، CI محلی و گیتهاب

## 0.1.0 (2) — 2026-11-17
- نوار پایین: خانه وسط؛ از راست: سرورها، آمار، خانه، مسیریابی، تنظیمات


## 0.2.0 (3) — 2026-11-17 — فاز ۱: تونل واقعی
- هسته‌ی sing-box 1.14.4 (arm64) و سرویس VPN اندروید با اعلان و دکمه‌ی قطع
- افزودن کانفیگ با لینک vless:// (REALITY، TLS، WS، gRPC، HTTPUpgrade، HTTP/2)
- ماشین حالت ۵ حالته؛ «وصل» فقط بعد از بررسی سلامت از داخل تونل
- کسوف متحرک در ۵ حالت و ۷ تم؛ صفحه‌ی جزئیات اتصال (IP قبل/بعد، مدت، حجم از هسته)
- روی Galaxy S26 Ultra با سرور واقعی وصل شد

## 0.3.0 (4) — 2026-11-17 — فاز ۲: اشتراک و سرورها
- پروتکل‌ها: VLESS، VMess، Trojan، Shadowsocks، Hysteria2، TUIC (WireGuard/OpenVPN با پیام «بعداً»)
- لینک اشتراک 3x-ui / ربکا / پاسارگاد (base64، متن، JSON) + حجم، انقضا، اسم، فاصله‌ی به‌روزرسانی، پشتیبانی
- به‌روزرسانی دستی و خودکار؛ اگر شکست بخورد لیست قبلی می‌ماند؛ تاریخچه‌ی به‌روزرسانی
- کانفیگ‌ها و آدرس اشتراک رمزشده (AES-GCM) ذخیره می‌شوند
- افزودن با لینک، کلیپ‌بورد، QR (دوربین/عکس)، فایل، و لینک از برنامه‌های دیگر — همیشه با صفحه‌ی تأیید
- صفحه‌ی سرورها: گروه‌ها، تست همه (پینگ TCP + تأخیر واقعی از هسته، بدون باز کردن تونل)، علاقه‌مندی، تست سرعت
- حالت خودکار با urltest هسته (تحمل ۵۰ میلی‌ثانیه)؛ کارت مصرف با هشدار «رو به اتمام»
- کانفیگ نسخه‌ی 0.2.0 خودکار منتقل می‌شود

## 0.4.0 (5) — 2026-11-17 — فاز ۲ب: رمزگذاری VLESS پست‌کوانتوم و XHTTP
- هسته‌ی Xray-core 26.11.9 کنار sing-box (یک کتابخانه‌ی واحد)، فقط برای سرورهایی که لازم دارند
- VLESS Encryption: X25519 و ML-KEM-768 (پست‌کوانتوم) — همان دو گزینه‌ی 3x-ui
- VLESS با XHTTP (path، host، mode، extra) و REALITY با pqv (ML-DSA-65)
- پل محلی SOCKS با رمز تصادفی؛ سوکت‌های Xray بیرون از تونل؛ حالت خودکار و تست تأخیر برای این سرورها هم کار می‌کند
- روی کامپیوتر با سرور واقعی Xray تست شد (X25519، ML-KEM-768، XHTTP، و تست منفی با کلید اشتباه)

## 0.5.0 (6) — 2026-11-17 — حالت خودکار، به‌روزرسانی خودکار، اطلاعیه
- گروه «همه»: حالت خودکار از بین همه‌ی سرورها (دستی + همه‌ی اشتراک‌ها) سریع‌ترین را انتخاب می‌کند
- انتخاب سرور یا «خودکار» در حالت وصل فوراً روی هسته اعمال می‌شود (بدون قطع‌ووصل)؛ عوض کردن گروه = اتصال دوباره با همان گروه
- نمایش سروری که حالت خودکار الان استفاده می‌کند (وصل) یا سریع‌ترین در آخرین تست (قطع)
- در حالت خودکار، سریع‌ترین سرورِ آخرین تست اول می‌آید تا از همان ثانیه‌ی اول اتصال خوب باشد
- به‌روزرسانی خودکار اشتراک: روشن/خاموش و فاصله (طبق پنل یا ۱/۳/۶/۱۲/۲۴ ساعت)؛ موقع باز شدن، برگشت به برنامه و هر ۱۰ دقیقه
- دکمه‌ی «به‌روزرسانی» کنار «تست همه»
- اطلاعیه‌ی پنل (هدر Announce در 3x-ui / Marzban / Rebecca / PasarGuard) بالای سرورها و داخل کارت اشتراک در خانه
- به‌روزرسانی اشتراک دیگر شناسه‌ی سرورها را عوض نمی‌کند: انتخاب، علاقه‌مندی و نتیجه‌ی تست‌ها حفظ می‌شود

## 0.6.0 (7) — 2026-11-17 — فاز S: فروشگاه
- سرور فروش جدید (`server/`، Python): پلن‌ها، سفارش، رسید، ساخت و تمدید کلاینت روی 3x-ui، بدون رمز پنل در اپ
- همه‌ی جواب‌های فروشگاه با کلید Ed25519 امضا می‌شود؛ اپ جواب بدون امضای درست یا قدیمیِ تکراری را رد می‌کند
- پرداخت کارت‌به‌کارت با عکس رسید و تأیید ادمین؛ تتر TRC20 با مبلغ یکتا و تأیید خودکار از روی شبکه‌ی ترون
- ربات تلگرام ادمین جدید: کارت سفارش با عکس رسید و دکمه‌های تأیید/رد/مبلغ اشتباه، پلن‌ها و قیمت‌ها، کارت و کیف پول، گزارش فروش، کد ورود پنل وب
- پنل وب موبایلی فارسی: داشبورد، سفارش‌ها، پلن‌ها، پنل‌ها (با تست اتصال)، پرداخت، متن‌های اپ، اشتراک‌ها، گزارش کارها؛ ورود با کد یکبارمصرف تلگرام
- اپ: صفحه‌ی پلن‌ها، پرداخت کارت (کپی، انتخاب عکس رسید)، پرداخت تتر (مبلغ دقیق، آدرس، QR، شمارش معکوس)، پیگیری زنده، «اشتراکت فعال شد» با لینک، سفارش‌های من
- اشتراک خریده‌شده خودکار به اپ اضافه می‌شود (حتی اگر اپ وسط کار بسته شده باشد)؛ دکمه‌ی «تمدید» روی اشتراک‌هایی که از فروشگاه خریده شده‌اند
- چند آدرس برای سرور فروش (اول ایران، بعد خارج)؛ اگر یکی در دسترس نباشد بعدی امتحان می‌شود
- متن حریم خصوصی به‌روز شد (فروشگاه فقط شناسه‌ی تصادفی دستگاه و سفارش‌ها را می‌فرستد)
- تا سرور فروش نصب نشود، فروشگاه در اپ پیام «هنوز راه‌اندازی نشده» نشان می‌دهد
## 0.7.0 (8) — 2026-11-18 — فاز ۳: مسیریابی، DNS و کیل‌سوییچ
- تب «مسیریابی»: حالت جهانی / هوشمند (ایران مستقیم) / مستقیم، پروفایل‌ها، مسدود کردن تبلیغات
- قانون‌ها (دامنه، پسوند، کلمه، IP/CIDR، لیست ایران، لیست تبلیغات) با اولویت قابل جابه‌جایی؛ «چرا؟» برای هر آدرس
- لیست ایران داخل اپ: ۵۷٬۵۵۹ دامنه و ۲٬۷۷۵ بازه‌ی IP (Chocolate4U، GPL-3.0)
- تونل جدا برای اپ‌ها (فقط این‌ها / همه جز این‌ها) با انتخاب‌گر اپ و لیست آماده‌ی اپ‌های ایرانی
- DNS: Cloudflare / Google / Quad9 / AdGuard با DoH یا DoT یا دستی، DNS جدا برای سایت‌های مستقیم، FakeIP
- کیل‌سوییچ: با قطع سرور تونل می‌ماند و ترافیک مسدود است؛ پشتیبانی از Always-on اندروید (آخرین اتصال رمزشده با Keystore)
- تنظیمات اتصال: IPv6، پشته‌ی TUN، MTU، تشخیص اسم سایت، شبکه‌ی محلی؛ «برای اعمال، دوباره وصل شو»
- صفحه‌ی تست نشت: IP، DNS، IPv6 (نتیجه‌ی صادقانه، از جمله «نامشخص»)
- کانفیگ‌ها با sing-box رسمی بررسی شد؛ حالت هوشمند با سرور واقعی: سایت ایرانی مستقیم، بقیه از VPN
## 0.8.0 (9) — 2026-11-18 — فاز ۴: پایداری و ضد فیلتر
- زنجیره‌ی جایگزین: سرور بی‌جواب → تا ۳ سرور دیگر گروه بدون قطع تونل (اول آن‌هایی که اخیراً کار کرده‌اند)، با پیام «X جواب نداد؛ الان Y»
- تاریخچه‌ی سلامت سرورها از اتصال‌های واقعی
- Fragment TLS، اثرانگشت uTLS (Chrome/Firefox/Safari/iOS/Android/Edge/تصادفی)، Mux (فقط سرور sing-box، با هشدار)
- اسکنر IP تمیز برای کانفیگ‌های پشت Cloudflare (حداکثر ۲۰۰ آدرس، ۸ همزمان، فقط با VPN خاموش) و ساخت سرور با IP انتخابی
- حالت ساده «ضد فیلتر: خودکار»؛ گزینه‌ها روی تست تأخیر هم اعمال می‌شوند
- اتصال واقعی با Fragment و Firefox موفق؛ اسکن واقعی از ایران: ۱۵ از ۴۰ آدرس سالم در ۷ ثانیه
## 0.9.0 (10) — 2026-11-18 — فاز ۵ (آمار) + کاشی تنظیمات سریع + پشتیبان رمزشده
- تب «آمار»: امروز / ۷ / ۳۰ روز، نمودار ۱۴ روز (روز شمسی)، به تفکیک سرور، لیست اتصال‌ها، پاک کردن آمار
- اعداد فقط از شمارنده‌ی هسته؛ ترافیکِ زمانی که اپ بسته بوده هم (بدون شمارش دوباره) ثبت می‌شود
- کاشی تنظیمات سریع اندروید: وضعیت واقعی، اتصال با آخرین کانفیگ / قطع
- پشتیبان رمزشده (PBKDF2 + AES-256-GCM) از سرورها، اشتراک‌ها و تنظیمات؛ بازیابی بدون تکرار
## 0.10.0 (11) — 2026-11-18 — فاز ۷ (بخش دوم)
- ویجت صفحه‌ی اصلی (وضعیت واقعی + اتصال/قطع)، میانبر «اتصال / قطع» روی آیکون اپ
- اتصال با روشن شدن گوشی (اختیاری، پیش‌فرض خاموش)
- قفل اپ با قفل خود اندروید (اثر انگشت / چهره / رمز)، جلوگیری از اسکرین‌شات
- ترجمه‌ی کامل عربی، ترکی، آلمانی، روسی، فرانسوی و چینی (۸ زبان)
## 0.11.0 (12) — 2026-11-18 — فاز ۶ (OpenVPN و WireGuard) + مدیریت اشتراک
- تب پایین «OpenVPN/WG» به‌جای «مسیریابی»؛ مسیریابی رفت داخل تنظیمات
- وارد کردن فایل ‎.ovpn و ‎.conf (و لینک wireguard://)، انتخاب، تغییر نام، نام کاربری و رمز، حذف با تأیید
- هر دو داخل همان هسته‌ی sing-box 1.14 (endpoint)؛ مسیریابی، DNS، کیل‌سوییچ و آمار برایشان هم کار می‌کند
- فقط پروفایل انتخاب‌شده وصل می‌شود (دو OpenVPN با یک حساب همدیگر را بیرون نمی‌کنند)
- سازگار با خروجی میکروتیک (TCP، AES-256-CBC، SHA1، بدون remote-cert-tls) و پنل‌ها (UDP، tls-crypt، tls-auth، چند remote)
- تست واقعی روی کامپیوتر با سرور OpenVPN و WireGuard محلی: هر سه نوع وصل شد، رمز اشتباه رد شد
- اشتراک‌ها: ویرایش نام (بر نام پنل برتری دارد) و لینک (اول دانلود می‌شود)، حذف با تأیید؛ دکمه‌ی «مدیریت» کنار «به‌روزرسانی»
- سرورهای دستی: تغییر نام؛ حذف همه‌چیز با پیغام تأیید
## 0.12.0 (13) — 2026-11-18 — پایان فاز ۷
- تنظیمات > پیشرفته (دیگر «بعداً» نیست): گزارش اتصال (اپ + هسته، کپی / ذخیره / پاک کردن)، گزارش کامل اختیاری
- گزارش اپ هیچ‌وقت لینک، UUID، کلید یا رمز را نمی‌نویسد (تست دارد)
- باتری: وضعیت «اجرا در پس‌زمینه» + دکمه‌ی اجازه، راهنمای سامسونگ، انیمیشن کامل / کم‌مصرف / خاموش
- انیمیشن تب خانه وقتی تب دیگری باز است دیگر کار نمی‌کند (مصرف باتری بی‌دلیل)
- اتصال خودکار روی وای‌فای بدون رمز (اندروید ۱۲+، با اپ بسته، بدون مجوز موقعیت مکانی)
- دسترس‌پذیری: همه‌ی دکمه‌ها حداقل ۴۸ dp، برچسب برای صفحه‌خوان، کنتراست متن ۴٫۵:۱ در هر ۷ تم (تست خودکار)
- گزینه‌ی OpenVPN صفحه‌ی خوش‌آمد مستقیم به تب OpenVPN/WG می‌رود؛ دیگر هیچ بخش «بعداً»ای در اپ نیست
## 0.12.1 (14) — 2026-11-18 — رفع باگ WireGuard
- WireGuard روی شبکه‌ی بدون IPv6 (بیشتر شبکه‌های ایران) حتی handshake نمی‌فرستاد: سوکت دوتایی IPv4+IPv6 هسته با خطای IPv6 کلاً از کار می‌افتاد. حالا WireGuard از یک خروجی direct جدا با یک اتصال UDP مستقیم به سرور می‌رود
- فایل WireGuard فقط-IPv4 (مثل 3x-ui): IPv6 فوراً رد و DNS فقط IPv4 می‌دهد تا اپ‌ها معطل نشوند
- بازسازی و تأیید با سرور WireGuard خود Xray (همان تنظیمات ربات فروش)
## 0.13.0 (15) — 2026-11-18 — رفع گیر کردن دکمه‌ی اتصال، نمایش خطای واقعی، تنظیمات پروتکل، امکانات اندروید، اشتراک‌گذاری پراکسی
- باگ: قطع کردن وسط «در حال اتصال» (قبل از روشن شدن هسته) پیام توقف را به سرویسی می‌فرستاد که هنوز شروع نشده بود؛ اپ بعداً هسته را روشن می‌کرد و دکمه روی «در حال قطع» قفل می‌ماند. حالا اتصال لغو می‌شود
- نگهبان: اگر «در حال قطع» بیش از ۱۰ ثانیه بماند (یا دوباره بزنی)، وضعیت واقعی از اندروید خوانده می‌شود؛ سمت اندروید هم بعد از ۸ ثانیه سرویس را به هر حال تمام می‌کند؛ بستن هسته دیگر روی رشته‌ی اصلی اجرا نمی‌شود
- زیر «اتصال برقرار نشد» حالا خطای واقعی هسته (مثلاً handshake یا رمز اشتباه) و دکمه‌ی گزارش اتصال دیده می‌شود
- گزارش اتصال: بخش «خرابی» (علت پایان اجراهای قبلی از خود اندروید، خرابی‌های جاوا، گزارش خرابی هسته؛ بدون فایل کانفیگ)
- تنظیمات پروتکل: WireGuard (MTU، keepalive)، OpenVPN (کمترین TLS، گواهی قدیمی)، Hysteria2 (پهنای باند)، TUIC (کنترل ازدحام، UDP)
- امکانات اندروید: افزودن کاشی سریع / ویجت / میانبر با یک دکمه، VPN همیشه‌روشن، اتصال با روشن شدن، اعلان‌ها، باتری
- اشتراک‌گذاری پراکسی: SOCKS5 + HTTP روی یک پورت برای دستگاه‌های روی همان وای‌فای / هات‌اسپات، با نام کاربری و رمز (تست واقعی: رمز درست ۲۰۰، رمز غلط رد)
## 0.13.1 (16) — 2026-11-18 — تشخیص WireGuard
- گزارش کاربر: همه‌ی اتصال‌های WireGuard بعد از ۴ تا ۸ ثانیه «context canceled»؛ با سطح گزارش عادی معلوم نبود سرور جواب می‌دهد یا نه
- «گزارش کامل» حالا سطح debug است تا handshake خود WireGuard (فرستاده شد / جواب آمد / تمام نشد) نوشته شود
- وقتی WireGuard وصل نشود، اپ به فارسی می‌گوید کدام است: سرور اصلاً جواب نداد (معمولاً شبکه WireGuard را بسته)، handshake شد ولی ترافیک برنمی‌گردد، یا گزارش کامل را روشن کن
- عبارت‌ها با هسته‌ی واقعی بررسی شدند (سرور مرده: sending + did not complete؛ سرور زنده: received handshake response)

## 0.14.0 (17) — 2026-11-20 — نسخه‌ی ۴ رابط کاربری (۴ تب)
- نوار پایین ۴ تبی: خانه، سرورها، فروشگاه، تنظیمات. آمار و مسیریابی در تنظیمات؛ فایل‌های WireGuard/OpenVPN یک گروه در تب سرورها.
- خانه: اطلاعیه‌ی پنل بالای صفحه؛ روز و حجم باقی‌مانده + دکمه‌ی به‌روزرسانی اشتراک + دکمه‌ی «+»؛ نقشه‌ی نقطه‌ای دنیا پشت کسوف با کشور IP خروجی واقعی؛ کارت سرور با پرچم موج‌دار (فقط بعد از اتصال و از IP واقعی)، هسته و پروتکل، تأخیر، IP خروجی، سرعت دانلود/آپلود؛ اتصال خودکار به بهترین سرور، وضعیت جایگزینی خودکار، نمودار پینگ زنده (هر ۱۰ ثانیه، فقط وقتی خانه روی صفحه است).
- دکمه‌ی «+» با ۵ راه: کلیپ‌بورد، آدرس، QR، فایل (json/conf/ovpn/txt؛ فایل WG/OVPN خودکار به گروه فایل‌ها می‌رود)، ساخت دستی کانفیگ (VLESS/VMess/Trojan/SS/Hysteria2/TUIC؛ همان پارسر لینک).
- سرورها: جستجو، فیلتر پروتکل، تب گروه‌ها (دیدن گروه دیگر قطع و وصل نمی‌کند؛ انتخاب سرور فقط یک بار)، تست تأخیر، «سریع‌ترین»، برچسب هسته، «UDP · آماده» برای سرورهای UDP تست‌نشده، نوار «بکش تا وصل شوی».
- فروشگاه: تا سرور فروش راه نیفتاده «هنوز فعال نیست» بدون محصول یا قیمت ساختگی؛ بعد از راه‌اندازی، همان فروشگاه واقعی.
- تنظیمات: جستجو، حالت «ساده» و «همه‌ی تنظیمات».
- آدرس‌های تست: آدرس تست تأخیر و آدرس IP خروجی + جایگزین، با بررسی آدرس، دکمه‌ی پیش‌فرض و «امتحان کن». IP خروجی از هر دو آدرس هم‌زمان پرسیده می‌شود.
- ۲۴۵ تست + ۴۴ تصویر صفحه + ۳۸ تست سرور فروش، CI سبز.

## 0.16.0 (22/23) — 2026-11-21 — موتور OpenVPN 3 (پشت پرچم، فقط ساخت آزمایشی)
- موتور دوم OpenVPN 3 (هسته‌ی C++ با مجوز MPL-2.0، OpenSSL 3، فقط arm64) کنار sing-box؛ پرچم `openvpn_enabled` در `brand.yaml` همچنان `false` است و با آن هیچ کد بومی در APK نیست و فایل‌های OpenVPN مثل قبل روی sing-box اجرا می‌شوند.
- ساخت آزمایشی با پرچم روشن: `tools\build-apk.ps1 -Bump -OpenVpn` (پوشه‌ی جدا `D:\nexusvpn-release\<نسخه>-ovpn3\`)؛ حدود ۲٫۹۵ مگابایت بزرگ‌تر.
- فقط وقتی پرچم روشن، کتابخانه‌ی بومی در همین ساخت باشد، و پروفایل یک فایل OpenVPN باشد که هسته بفهمد؛ بقیه‌ی پروتکل‌ها بدون تغییر.
- خطاهای روشن: رمز/نام کاربری رد شد، سرور جواب نداد، خطای TLS، رمزِ مشترک نیست، ساخت رابط VPN ناموفق، پروفایل پذیرفته نشد (۸ زبان). تغییر شبکه (Wi-Fi ↔ موبایل) با pause / resume / reconnect.
- تیک «هسته‌ی OpenVPN» فقط بعد از یک اتصال واقعی با همین موتور و بررسی سلامت از داخل تونل (و فقط اگر همه‌ی ترافیک IPv4 در تونل باشد).
- روی شبیه‌ساز اندروید ۱۴ (x86_64) با سرور آزمایشی MikroTik-مانند و پنل-مانند وصل شد؛ روی گوشی واقعی هنوز آزمایش نشده. گزارش: `docs\reports\rev-4-1-openvpn-integration.md`.
- ۴۵۶ تست واحد/ویجت (۳۸ تازه)، تحلیل بدون خطا.
## 0.17.1 — 2026-11-23 — Home prompt, step H2: dot-matrix flag (model D)
- The silk-wave flag is gone. One shared component (`features/flags/dot_flag.dart`, used only by the Home config box and the Servers cards) draws the flag as a hexagonal grid of small round dots (pitch 4 dp, radius 46 % of the pitch), each dot in the flag's colour (3 x 3 supersampling under every dot).
- Full size and colour on the flag side; from 30 % of the card width the dots shrink to 40 % and fade to nothing by 74 %, before the text block, so text sits on plain navy. Black / navy flag parts are lifted to dim dots. The flag keeps its own proportions and is mirrored to the side opposite the text (left in RTL, right in LTR).
- Rendered once per (country, card size, density, side) into a cached `ui.Image` (LRU 16); no animation, no blur, no per-frame work. Unknown country: faint dotted card with a small globe.
- Tests: fade/dim/cache/mirror unit tests, goldens for TR, DE, US, AT, JP in LTR and RTL, selected and not (`dotflag_ltr.png`, `dotflag_rtl.png`); all other goldens regenerated. 543 tests, analyzer clean.

## 0.17.2 — 2026-11-23 — Home prompt (revised): banner, flag timing, layout, Ping pill
- Announcement banner: only when the subscription has one, no dismiss button (X removed, dismissal storage deleted), nothing invented otherwise; its height change is animated so the content below moves smoothly.
- Flag timing: the config box shows the exit country's flag the moment it is known (also in Auto mode, not only after the health check). Root cause of "exit IP shown, no flag": the exit-IP check took the first answer, and an address that sends only the bare IP could win over one that also names the country. Now the first answer WITH a country wins at once; a bare-IP answer waits at most 1.5 s for a sibling that has the country (`UrlIpChecker`, 4 unit tests).
- Layout: the globe zone is the flexible part (160 .. 240 dp, about 240 on 800 dp tall screens); the config box sits right under it and a free zone of 120 dp is kept under the box for the floating button; short screens scroll.
- Floating button: default place is the physical LEFT edge, vertically centred (button + pill) in the free zone under the config box, and it follows that zone until the user moves it (`placed`); "Reset position" returns there. The room for the Ping pill is always reserved under the button (it never flips above).
- Ping pill bug fixed: it was 170 dp wide and clamped to the screen, so at an edge it sat off to the side. It is now at most button + 12 dp wide and exactly centred under the button (widget tests: left edge, middle, right edge, lowest position, and while dragging; 6 dp gap).
- 551 tests, analyzer clean. Not done: offline GeoIP database for the exit country (waiting for the licence decision), banner default line (cancelled by the revised prompt).

## 0.17.3 — 2026-11-23 — Home prompt (proportions): sizing function, compact config box, all sizes
- `home_sizing.dart`: one pure function (A = height, banner, usage pill, 114 dp button zone, 4 gaps of 10 dp): globe = clamp(0.60 B, 180, min(300, 0.78 width)), box = clamp(B - globe, 150, 190); tight screens shrink the box first (150), then the globe (160), then the page scrolls; tall screens grow globe, box, then spacing (+50 % max); big system text lets the box grow up to 1.25 x. Worked examples as unit tests (360x780 with banner: globe 269 / box 179; 360x640: 160 / 150; 412x915: 300 / 190; 320x568: scrolls).
- Config box rebuilt compact (about 165-190 dp instead of 243): row 1 = green status with its dot at the start, core badge and ping at the end; row 2 = the name, one line; one glass panel with 2 x 2 cells (exit IP + copy, duration; download and upload with live speed and session total). Labels 11 sp, values 15 sp, 14 dp paddings. Text inside the box is capped at 1.3 x; values shrink instead of ellipsis; the box never overflows.
- Globe: the visible sphere now fills 96 % of its zone and the glow ring is thin (about 2 % of the diameter).
- Home layout: content column capped at 440 dp and centred (tablets, unfolded foldables); on a phone in landscape two columns (globe on one side; banner, usage pill, config box on the other). Banner and usage pill heights are measured, so globe and box follow the banner's animation without a jump.
- Tests: sizing unit tests; layout test on 8 sizes (320x568, 360x640, 360x780, 390x844, 412x915, tablet 800x1280, landscape 780x360, foldable 673x841) x banner / no banner x LTR / RTL x font scale 1.0 / 1.3 (no overflow, proportions, free zone, button position); 64 matrix goldens in `test/golden/goldens/home_matrix/`. 682 tests, analyzer clean.

## 0.17.4 — 2026-11-23 — Servers screen redesign: core group first, then configs and subscriptions
- New order: compact header (title, count; search, add, a ⋮ menu) → a small "Core" label and its chips (All, sing-box, Xray, with counts) → a separate "Configs & subscriptions" label and its chips (each subscription, My configs, WG/OVPN files) → the list (group name + count, sort toggle, test-all bolt) → cards. The two chip groups are independent: the core filter never changes the group and vice versa (switching group resets the core filter).
- Removed from the page: the always-open search field (now opens from the magnifier; closing it clears the filter), the big "Connect fastest" button, the separate "Test all" button row, the automatic-connection card, the subscription announcement card (Home banner and subscription details still show it). They live in the ⋮ menu: connect fastest, test all, update, manage, subscriptions, automatic connection (checked item, only in a subscription group).
- Server cards: flag card of at least 72 dp (radius 20), two lines (name with a star for favourites; core badge + protocol), latency in a pill on the flag side, radio and aqua border when selected; no emoji flag (the dot-matrix flag is the flag). Unreachable servers are dimmed (still selectable).
- Sort by ping (default, toggle "list order"): answered fast to slow, untested, then unreachable last; favourites lead their class; ties keep the panel's order.
- List bottom padding 120 dp so the last card clears the floating button and the bottom menu.
- New strings (8 languages): Core, Configs & subscriptions, Sort: ping, Sort: list order.
- Tests: screen behaviour (layout order, search, menu, failover item, sort, dimmed unreachable) and a layout matrix of 8 sizes x LTR/RTL x font scale 1.0/1.3 (no overflow, cards >= 72 dp, last card clear of the menu); 32 goldens in `test/golden/goldens/servers_matrix/`. Practical phone test plan: `docs/servers-practical-test.md`.

## 0.17.5 — 2026-11-23 — Owner's phone test: core row, connect button, "everything goes to the same country"
- Servers > Core row now also lists WireGuard and OpenVPN as soon as such a file exists in the app (whatever group is shown). Tapping one opens the files group filtered to that kind; tapping sing-box / Xray from the files side leads back to the servers. The files group also shows the core row.
- Connect button: while connecting the disc turns soft blue (turning light ring); when connected it turns emerald with a bright green light shining out from behind it (two glow layers, breathing). The Ping pill is back under the button at all times (dimmed and inert while the VPN is off, active when connected) and is drawn above the glow.
- "Whatever I choose connects to the same server": the automatic-connection (failover) check gave the server the user picked only 6 s, so on a slow network the app silently slid to the one server that answers (and remembered it). The chosen server now gets at least 15 s (fallbacks keep the setting). The menu switch for automatic connection is also shown in the "All" view (it switches every subscription). The log now records `choice: <server> (sN, host)` on every connect. Root cause on the owner's phone is NOT yet proven: needs the connection log of a test (docs/servers-practical-test.md section 9).
- sing-box vs Xray: unchanged on purpose. Every ordinary VLESS / VMess / Trojan / Shadowsocks config already runs inside sing-box; only VLESS Encryption (ML-KEM / X25519) and XHTTP need Xray-core because sing-box 1.14 cannot speak them.
- Tests: core-row WireGuard/OpenVPN test, patient first try, a "connecting" golden; all goldens regenerated.

## 0.17.6 — 2026-11-23 — Exit IP follows the server in use; glow back; Ping only when connected
- Fixed: picking another server while connected switched the core correctly but Home kept showing the exit IP and country of the first connection (e.g. Netherlands) for every server. After every live switch (a pick, or automatic mode moving) the app now clears the old address and asks again (log line `exit after switching server`).
- The green glow around the connected button is back to the earlier soft halo; the Ping pill appears under the button once the tunnel is up (not before). Connecting stays soft blue.

## 0.17.0+31 — 2026-11-24 — Settings tab reorganised (nothing removed)
- The Settings tab is now a search field, a Simple / Advanced switch and ten groups: Account and subscription, Connection, Routing and DNS, Cores and protocols, Floating button, Appearance and language, Notifications, Security and privacy, Data and backup, Support and about. Each group opens its own page; each row carries a title, a description and a switch / value / chevron. Advanced rows have a small "Advanced" tag and show only in Advanced mode (search always finds them and lights the row up).
- Every existing setting kept its stored key and its behaviour; only the place changed. One owner page per setting: "Connect when the phone starts" and "Always-on VPN" now live only in Connection (Security and Android pages are gone), anti-censorship / TUN stack / MTU / sniffing / core log / protocols are in Cores and protocols, IPv6 and LAN bypass in Routing and DNS, theme / language / digits / calendar / Home IP / animation / haptics in Appearance and language, the old Advanced and Android screens are dissolved into Connection (battery, open Wi-Fi, tile / widget / shortcut, share proxy, health-check address). The privacy statement moved from About to Security and privacy > Privacy.
- The old Simple / Full switch value (`settings.mode`: `full`) still works and means Advanced.
- 24 unused translation strings removed (all eight languages); 19 new strings added.
- Tests: structure and search (every setting reachable, every stored key owned, one owner per row), Simple / Advanced visibility, font scale 1.3 without overflow, twelve new goldens (top page, Connection, Appearance and language; fa + en; x1.0 + x1.3).

## 0.17.0+32 — 2026-11-24 — Brand system: one folder, one command, built on GitHub
- `brand/` is now the single source of the name, icons and colors. It holds `brand.yaml` plus six images (icon, adaptive foreground, themed monochrome, notification silhouette, logo; background color or image) and a plain-language `README.md` for editing it on the GitHub web interface. Everything in it is a **neutral placeholder** ("Your Brand VPN", ring with a dot) until the real files are put there.
- New keys in `brand.yaml`: full and short name, tagline, support/privacy URL, primary/accent/notification colors, default language, `device_id_salt`, and the Android application id with a loud warning (it is still the placeholder `dev.placeholder.vpnclient`; changing it after release breaks updates).
- `dart run tool/validate_brand.dart` checks the folder with friendly messages (missing file, wrong or too small size, notification icon with colors or without transparency, name too long for the launcher, bad color/id/theme). `dart run tool/apply_brand.dart` generates everything (in-app config, launcher icons classic/round/adaptive/themed, status-bar, tile and shortcut icons, widget previews, Android 12 splash, names and colors); it can be run again any time. Generated files are no longer committed; Gradle refuses to build when the brand was not applied or changed afterwards.
- GitHub: `build-android.yml` validates the brand on every push and pull request, and builds the arm64-v8a APK on main, on `v…` tags (with a GitHub Release) and on demand; secrets `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`; without them the APK is debug-signed and the run summary says so. versionCode = run number + offset. `ci.yml` now only checks.
- The old names are gone from the source, resources and translations: Dart package `vpn_app`, native engine `ovpnengine`, env vars without the `NEXUS_` prefix, intent actions built from the package name, User-Agent and backup file name from the brand. Backups made earlier still restore. A test fails if an old name comes back.
- Not done here (next steps): the foreground notification, widgets, quick tile and shortcuts using the new icons (B4 to B8).

## 0.17.0+34 — 2026-11-24 — The brand on the notification, widgets, tile and shortcuts
- Notification: title = brand name, text = "Connected" and the server name (an IP address, link or key in a server name is removed first), the connected time is the system chronometer, accent colour and white icon from the brand, Disconnect action, channel name and description localized with the brand name, put back at once if swiped away (Android 14).
- New setting, off by default: Settings > Notifications > "Show live speeds" (up and down speed in the notification header, redrawn at most every 3 seconds).
- Two resizable home-screen widgets: a small round connect button (four looks by colour and shape) and a medium one with the short name, state, server, remaining days and data (or ∞). A tap toggles; with no saved server, no VPN permission or an ended subscription the app opens instead. Redrawn only on a real state change; no update timer.
- Quick Settings tile: brand short name and monochrome brand icon; long press opens the app. Launcher shortcuts: Connect / Disconnect (label follows the state) and Servers (opens the Servers tab), with brand icons.
- `apply_brand` also generates the widget text colours (dark or light, chosen for the brand surface).
- Native texts in all eight languages (they follow the phone's language). Docs: `docs/surfaces.md`.
- Tests: JVM unit tests for the notification text and the widget rules (`gradlew :app:testDebugUnitTest`), structure tests for the surfaces, tests for the numbers pushed to the widgets.

## 0.17.0 (35) — 2026-11-24 — shop as a mini-app of the website (closed, API not mapped yet)
- Shop tab: capabilities + remote kill switch, public plans, login (SMS code, password, Telegram, "I have a subscription"), customer home, buy / renew / top-up with card-to-card (receipt), gateway (deep link back), crypto and wallet, orders, wallet, tickets, referral, profile, devices and sessions, website pages in a restricted WebView.
- The API is a *proposal* (`docs/shop-api-contract.md`), mapped in `brand.yaml` (`shop_api`); fake server for tests; the shop stays closed (`shop_enabled: false`).
- Settings > Security and privacy: block screenshots in the shop, lock the account area.
- Tests: API client, flows (idempotency, sync, offline cache, logout, lock), screens, goldens (fa/en, x1.0/x1.3).
