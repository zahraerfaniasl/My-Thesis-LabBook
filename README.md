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
# مستندات فنی: راه‌اندازی شبیه‌ساز CARLA روی سخت‌افزار مدرن

**تاریخ:** ۷ ژانویه ۲۰۲۶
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
بسیار عالی. این یک گزارش فنی استاندارد (Engineering Log) است که تمام مراحل، چالش‌ها و راهکارهای اجرایی این جلسه را مستند می‌کند. این متن دقیقاً آماده کپی شدن در گزارش نهایی شماست.

---

## ۸. راه‌اندازی محیط توسعه کلاینت (Client-Side Environment Setup)

**هدف:** ایجاد یک محیط ایزوله پایتون ۳.۷ روی سیستم میزبان (Ubuntu 22.04) جهت ارسال فرامین کنترلی به سرور شبیه‌ساز (که داخل داکر اجرا می‌شود) و دریافت داده‌های سنسور.

### ۸.۱. مدیریت نسخه پایتون (Python Version Management)

* **صورت مسئله:** سیستم عامل Ubuntu 22.04 به‌صورت پیش‌فرض از Python 3.10 استفاده می‌کند، در حالی که API کلاینتِ CARLA 0.9.10 به شدت به Python 3.7 وابسته است. تغییر نسخه پایتون سیستمی ریسک شکستن OS را داشت.
* **چالش فنی:** تلاش برای نصب پکیج‌های Conda با خطای `CondaToSNonInteractiveError` (مشکل لایسنس کانال‌های پیش‌فرض) و `ReadTimeoutError` (کندی شبکه در دریافت متادیتا) مواجه شد.
* **راهکار نهایی:**
1. استفاده از **Miniconda** جهت ساخت محیط ایزوله.
2. تغییر کانال پیش‌فرض به `conda-forge` جهت دور زدن محدودیت‌های لایسنس:
```bash
conda config --add channels conda-forge
conda config --set channel_priority strict

```


3. ساخت محیط مجازی با نام `v2x_client`:
```bash
conda create -n v2x_client python=3.7 -y

```





### ۸.۲. نصب فریم‌ورک محاسباتی (PyTorch Integration)

* **صورت مسئله:** نیاز به اجرای مدل‌های هوش مصنوعی (پروژه V2Xverse) روی کارت گرافیک RTX 4060.
* **چالش فنی:**
* پایتون ۳.۷ توسط نسخه‌های جدید PyTorch پشتیبانی نمی‌شود.
* کارت RTX 4060 نیاز به CUDA 11.x دارد.
* نصب مستقیم با `pip` به دلیل حجم بالا (۱.۸ گیگابایت) و نوسان اینترنت مدام با خطای `RemoteDisconnected` قطع می‌شد.


* **راهکار نهایی:**
1. انتخاب نسخه خاص `Torch 1.13.1` + `CUDA 11.7` (نقطه تقاطع سازگاری پایتون ۳.۷ و سخت‌افزار ۴۰۶۰).
2. استفاده از استراتژی **دانلود دستی با قابلیت Resume** (`wget -c`) و سپس نصب لوکال فایل‌های Wheel (`.whl`):
```bash
pip install torch-1.13.1+cu117-cp37-cp37m-linux_x86_64.whl

```





### ۸.۳. نصب کتابخانه کلاینت CARLA (The Bridge Configuration)

* **تلاش ناموفق:** استفاده از دستور `pip install carla`.
* *علت شکست:* مخزن PyPI نسخه 0.9.15 را نصب می‌کند که پروتکل شبکه آن با سرور 0.9.10 سازگار نیست.


* **راهکار نهایی (Manual .egg Injection):**
1. دانلود فایل فشرده `CARLA_0.9.10.tar.gz`.
2. استخراج انحصاری فایل `.egg` (کتابخانه کامپایل شده پایتون):
```bash
tar -xvf CARLA_0.9.10.tar.gz .../carla-0.9.10-py3.7-linux-x86_64.egg

```


3. نصب وابستگی‌های جانبی (`numpy`, `pygame`, `open3d`) از طریق pip.



### ۸.۴. اتصال کلاینت به کانتینر داکر (Client-Docker Connectivity)

* **چالش فنی:** اسکریپت‌های پایتون در هنگام `import carla` با خطای `ModuleNotFoundError` مواجه می‌شدند، زیرا فایل `.egg` یک پکیج استاندارد نیست و در مسیرهای پیش‌فرض پایتون (`site-packages`) قرار ندارد.
* **راهکار نهایی (Smart Auto-Discovery Script):**
* پیاده‌سازی یک مکانیزم "کشف خودکار" در ابتدای اسکریپت‌های پایتون که قبل از ایمپورت کردن ماژول، مسیر فایل `.egg` را پیدا کرده و به `sys.path` اضافه می‌کند:


```python
sys.path.append(glob.glob("**/carla-*-py3.7-*.egg", recursive=True)[0])
import carla

```


* **نتیجه تست:** اتصال موفقیت‌آمیز کلاینت (Ubuntu Host) به سرور (Docker Container) روی پورت `localhost:2000` و دریافت نام نقشه (`Town04`).
