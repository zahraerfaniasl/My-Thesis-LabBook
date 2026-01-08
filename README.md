# My-Thesis-LabBook
# مستندات راه‌اندازی سرور CARLA
**تاریخ:** ۷ ژانویه ۲۰۲۶ (یا تاریخ امروز)

## هدف پروژه
اجرای شبیه‌ساز CARLA نسخه 0.9.10 روی اوبونتو 22.04 با کارت گرافیک RTX 4060.

---

## 🔴 مشکل اصلی
کارلا 0.9.10 قدیمی است و روی اوبونتو ۲۲ مستقیماً نصب نمی‌شود (مشکل عدم تطابق پایتون و وابستگی‌های سیستمی).

### ❌ تلاش‌های ناموفق 
1. نصب مستقیم فایل `.tar.gz` (منجر به ارور `Segmentation Fault` شد).
2. تلاش برای بیلد کردن از سورس (زمان‌بر و پر از ارور).

---

## ✅ راه حل نهایی (The Golden Path)
استفاده از **Docker** به همراه **NVIDIA Container Toolkit**.

### دستورات طلایی (به ترتیب اجرا):

#### ۱. کانفیگ انویدیا برای داکر
این دستور حیاتی است تا داکر بتواند کارت گرافیک را ببیند:

```bash
curl -fsSL [https://nvidia.github.io/libnvidia-container/gpgkey](https://nvidia.github.io/libnvidia-container/gpgkey) | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg

sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
بله، حتماً. این کار بسیار هوشمندانه‌ای است. این فایل دقیقاً همان چیزی است که به عنوان **"Engineering Log"** یا **"Technical Documentation"** شناخته می‌شود و ارزش آن از خودِ کدهای پروژه کمتر نیست.

من تمام تاریخچه چت، تلاش‌ها، خطاها و راه‌حل‌هایمان را مرور کردم و یک **مستند کامل، دقیق و مرحله‌به‌مرحله** برایت نوشتم. این متن با فرمت **Markdown** آماده شده است.

کافیست در گیت‌هاب (فایل `README.md`) یا در Notion یا یک فایل متنی ساده کپی کنی.

---

# مستندات فنی: راه‌اندازی شبیه‌ساز CARLA روی سخت‌افزار مدرن

**تاریخ:** ژانویه ۲۰۲۶
**نویسنده:** [نام شما]
**موضوع:** چالش‌ها و راهکارهای نصب CARLA 0.9.10 روی Ubuntu 22.04 با گرافیک RTX 4060

---

## ۱. مقدمه و مشخصات سخت‌افزاری

هدف اصلی پروژه، اجرای شبیه‌ساز CARLA (نسخه 0.9.10) برای پروژه V2Xverse بود. چالش اصلی، قدیمی بودن نرم‌افزار CARLA (محصول ۲۰۲۰) و جدید بودن سخت‌افزار (محصول ۲۰۲۴) بود.

* **GPU:** NVIDIA RTX 4060
* **Target OS:** Ubuntu Linux

---

## ۲. چالش انتخاب سیستم‌عامل (The OS Dilemma)

### تلاش‌های ناموفق (Ubuntu 18.04 & 20.04)

ابتدا تلاش شد طبق داکیومنت‌های قدیمی CARLA، از اوبونتو ۱۸ یا ۲۰ استفاده شود.

* **مشکل:** این نسخه‌های قدیمی دارای کرنل‌های قدیمی (Linux Kernel 4.x/5.4) هستند که کارت گرافیک‌های سری RTX 40 را به درستی نمی‌شناسند.
* **نتیجه:** مواجهه با صفحه سیاه (Black Screen)، عدم کارکرد Wi-Fi و رزولوشن پایین بعد از نصب.

### تصمیم نهایی (The Pivot)

* **انتخاب:** Ubuntu 22.04 LTS.
* **دلیل:** پشتیبانی ذاتی از سخت‌افزارهای جدید.
* **پیامد:** چون CARLA 0.9.10 روی اوبونتو ۲۲ نصب نمی‌شود (به دلیل حذف شدن Python 3.7)، استراتژی نصب به **Docker Containerization** تغییر یافت.

---

## ۳. مشکلات اولیه پس از نصب اوبونتو

### خطای قفل بودن مدیریت بسته (`apt`)

بلافاصله پس از نصب، تلاش برای نصب نرم‌افزار با ارور زیر مواجه شد:

> `Waiting for cache lock: Could not get lock /var/lib/dpkg/lock-frontend. It is held by process ... (unattended-upgr)`

* **تحلیل:** سیستم در پس‌زمینه در حال دانلود آپدیت‌های امنیتی بود.
* **راه حل:** صبر کردن (حدود ۱۵ دقیقه) تا پروسه خودکار تمام شود. (نباید پروسه Kill شود).

---

## ۴. عبور از سد اینترنت (Network & Censorship)

برای دانلود داکر و ایمیج‌های سنگین، نیاز به اینترنت آزاد بود.

### تلاش ۱: Lantern (ناموفق)

* فایل `.deb` لنترن دانلود و با دستور `sudo apt install` نصب شد.
* **مشکل:** برنامه از محیط گرافیکی اجرا نشد. دستور `lantern` در ترمینال اجرا شد اما ارور `command not found` یا عدم اتصال داد.

### تلاش ۲: Hiddify (موفقیت‌آمیز)

از ابزار Hiddify (مبتنی بر V2Ray/Sing-box) استفاده شد که بدون نصب کار می‌کند.

**دستورات اجرا:**

```bash
# دانلود نسخه AppImage
wget https://github.com/hiddify/hiddify-next/releases/download/v2.0.5/Hiddify-Linux-x64.AppImage

# قابل اجرا کردن فایل
chmod +x Hiddify-Linux-x64.AppImage

# اجرا
./Hiddify-Linux-x64.AppImage

```

* **تنظیمات:** استفاده از حالت **WARP** و تایید اتصال با دستور `curl -I https://www.google.com`.

---

## ۵. نصب Docker و NVIDIA Container Toolkit (مهم‌ترین بخش)

برای اینکه CARLA بتواند از داخل داکر به کارت گرافیک RTX 4060 دسترسی داشته باشد، نصب `nvidia-container-toolkit` الزامی بود.

### گام ۱: پیش‌نیازها

ابتدا ارور `curl not found` دریافت شد که با دستور زیر حل شد:

```bash
sudo apt update && sudo apt install curl -y

```

### گام ۲: اضافه کردن مخازن انویدیا

```bash
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg \
&& curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#' | \
sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list

```

### گام ۳: نصب و کانفیگ

```bash
sudo apt update
sudo apt install nvidia-container-toolkit -y

# تنظیم Runtime داکر برای شناختن گرافیک
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker

```

### گام ۴: تست حیاتی (Verification)

اجرای دستور زیر برای اطمینان از اینکه داکر گرافیک را می‌بیند:

```bash
sudo docker run --rm --gpus all ubuntu nvidia-smi

```

* **نتیجه:** جدول مشخصات GPU (RTX 4060) در خروجی نمایش داده شد. ✅

---

## ۶. دانلود ایمیج CARLA (فراز و نشیب‌ها)

### خطای نسخه (Tag Error)

ابتدا تلاش شد نسخه `0.9.10.1` دانلود شود:
`sudo docker pull carlasim/carla:0.9.10.1`

* **ارور:** `manifest for carlasim/carla:0.9.10.1 not found`
* **راه حل:** استفاده از تگ اصلی `0.9.10`.

### خطای شبکه (TLS Handshake)

در حین دانلود ارور زیر دریافت شد:

> `Error response from daemon: Get "https://registry-1.docker.io/...": net/http: TLS handshake timeout`

* **علت:** قطعی فیلترشکن یا مسدود بودن داکر هاب.
* **راه حل:** روشن کردن مجدد Hiddify روی حالت WARP.

### قطع شدن دانلود و Resume

در حین دانلود فایل حجیم (۱۰ گیگابایت)، به اشتباه `Ctrl+C` زده شد.

* **مشاهده:** پس از اجرای مجدد، لایه‌های دانلود شده پیام `Already exists` دادند و دانلود از لایه ناقص (لایه ۳ گیگابایتی) ادامه یافت.
* **نکته ظاهری:** ترمینال به دلیل آپدیت همزمان چند لایه دچار بهم‌ریختگی متنی (Glitch) شد که طبیعی بود و نادیده گرفته شد.

**دستور نهایی دانلود:**

```bash
sudo docker pull carlasim/carla:0.9.10

```

* **وضعیت نهایی:** `Status: Downloaded newer image for carlasim/carla:0.9.10`

---

## ۷. اجرای نهایی (Launch)

برای اجرای محیط گرافیکی CARLA از داخل داکر، نیاز به فوروارد کردن X11 بود.

**دستور نهایی اجرا (Successful Run Command):**

```bash
xhost + && sudo docker run \
  --privileged \
  --gpus all \
  --net=host \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
  carlasim/carla:0.9.10 \
  /bin/bash ./CarlaUE4.sh

```

### تحلیل پارامترها:

* `xhost +`: اجازه دادن به داکر برای نمایش تصویر روی مانیتور.
* `--gpus all`: دسترسی کامل به RTX 4060.
* `--net=host`: استفاده از شبکه سیستم میزبان (برای اتصال کدهای پایتون).
* `-e DISPLAY`: ست کردن متغیر محیطی نمایشگر.

---

**نتیجه:** پنجره شبیه‌ساز با موفقیت باز شد و شهر بارگذاری گردید. سیستم آماده فاز کدنویسی (Client-Side) است.
