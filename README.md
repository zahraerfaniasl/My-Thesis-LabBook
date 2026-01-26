# My-Thesis-LabBook
# مستندات فنی: راه‌اندازی شبیه‌ساز CARLA روی سخت‌افزار مدرن

**تاریخ:** ۷ ژانویه ۲۰۲۶
**نویسنده:** [زهرا عرفانی]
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
* **نتیجه:** مواجهه با صفحه سیاه (Black Screen) و رزولوشن پایین بعد از نصب.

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

## ۴. نصب Docker و NVIDIA Container Toolkit (مهم‌ترین بخش)

برای اینکه CARLA بتواند از داخل داکر به کارت گرافیک RTX 4060 دسترسی داشته باشد، نصب `nvidia-container-toolkit` الزامی بود.

### گام ۱: پیش‌نیازها

```bash
?
```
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
# Set docker Runtime to recognize graphic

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

## ۵. دانلود ایمیج CARLA (فراز و نشیب‌ها)

### خطای نسخه (Tag Error)

ابتدا تلاش شد نسخه `0.9.10.1` دانلود شود:
`sudo docker pull carlasim/carla:0.9.10.1`

* **ارور:** `manifest for carlasim/carla:0.9.10.1 not found`
* **راه حل:** استفاده از تگ اصلی `0.9.10`.

### خطای شبکه (TLS Handshake)

در حین دانلود ارور زیر دریافت شد:

> `Error response from daemon: Get "https://registry-1.docker.io/...": net/http: TLS handshake timeout`

* **علت:** قطعی فیلترشکن یا مسدود بودن داکر هاب.
* **راه حل:** روشن کردن مجدد Hiddify روی حالت WARP(؟؟؟؟).

**دستور نهایی دانلود:**

```bash
sudo docker pull carlasim/carla:0.9.10

```

* **وضعیت نهایی:** `Status: Downloaded newer image for carlasim/carla:0.9.10`

---

## ۶. اجرای نهایی (Launch)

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

---

## ۷. راه‌اندازی محیط توسعه کلاینت (Client-Side Environment Setup)

**هدف:** ایجاد یک محیط ایزوله پایتون ۳.۷ روی سیستم میزبان (Ubuntu 22.04) جهت ارسال فرامین کنترلی به سرور شبیه‌ساز (که داخل داکر اجرا می‌شود) و دریافت داده‌های سنسور.

---

### ۷.۱. مدیریت نسخه پایتون (Python Version Management)

**صورت مسئله:** سیستم عامل Ubuntu 22.04 به‌صورت پیش‌فرض از Python 3.10 استفاده می‌کند، در حالی که API کلاینتِ CARLA 0.9.10 به شدت به Python 3.7 وابسته است. تغییر نسخه پایتون سیستمی ریسک شکستن OS را داشت.

**راهکار نهایی:**

استفاده از **Miniconda** جهت ساخت محیط ایزوله


۱. نصب Miniconda
```bash
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh
bash Miniconda3-latest-Linux-x86_64.sh -b -p $HOME/miniconda
source $HOME/miniconda/bin/activate

```

۲. ساخت محیط مجازی با پایتون  3.7 با نام `v2x_client`:

```bash
conda create -n v2x_client python=3.7 -y

```
Failed ❌

**چالش فنی:** تلاش برای نصب پکیج‌های Conda با خطای `CondaToSNonInteractiveError` (مشکل لایسنس کانال‌های پیش‌فرض) و `ReadTimeoutError` (کندی شبکه در دریافت متادیتا) مواجه شد.

* کد جایگزین (ساخت محیط مجازی با پایتون 3.7 با اجبار به استفاده از conda-forge و نادیده گرفتن لایسنس‌های اصلی):
  
```bash
# 1. افزایش زمان تایم‌اوت (برای حل مشکل کندی اینترنت)

# 1. Increase timeout period (for network ...)

conda config --set remote_read_timeout_secs 300.0

# 2. حذف کانال‌های پیش‌فرض مزاحم از کانفیگ (که ارور لایسنس میدهند)
# 2. Remove default annoying channels from config ( which cause licence error )

conda config --remove channels defaults --force

# 3. اضافه کردن کانال رایگان و متن باز (اجبار به استفاده از conda-forge)
# 3. Add gratis and open-source channel (use conda-forge)

conda config --add channels conda-forge
conda config --set channel_priority strict

# 4. ساخت محیط
# 4. Create enviroment
 
conda create -n v2x_client python=3.7 -y


```
۳. فعال‌سازی محیط
```bash
conda activate v2x_client

```

---

### ۷.۲. نصب فریم‌ورک محاسباتی (PyTorch Integration)

* **صورت مسئله:** نیاز به اجرای مدل‌های هوش مصنوعی (پروژه V2Xverse) روی کارت گرافیک RTX 4060.

```bash
pip install torch==1.13.1+cu117 torchvision==0.14.1+cu117 torchaudio==0.13.1 --extra-index-url https://download.pytorch.org/whl/cu117

```
Failed ❌
* **چالش فنی:**
* پایتون ۳.۷ توسط نسخه‌های جدید PyTorch پشتیبانی نمی‌شود.
* کارت RTX 4060 نیاز به CUDA 11.x دارد.
* نصب مستقیم با `pip` به دلیل حجم بالا (۱.۸ گیگابایت) و نوسان اینترنت مدام با خطای `RemoteDisconnected` قطع می‌شد.


* **راهکار نهایی:**
۱. انتخاب نسخه خاص `Torch 1.13.1` + `CUDA 11.7` (نقطه تقاطع سازگاری پایتون ۳.۷ و سخت‌افزار ۴۰۶۰).
۲. استفاده از استراتژی **دانلود دستی با قابلیت Resume** (`wget -c`) و سپس نصب لوکال فایل‌های Wheel (`.whl`):


```bash
# 1. نصب wget (اگر نصب نیست)
# 1. Install wget

sudo apt install wget -y

# 2. دانلود فایل اصلی PyTorch 1.13.1 (مخصوص پایتون 3.7 و CUDA 11.7)
# فلگ -c باعث می‌شود اگر اینترنت قطع شد، با اجرای دوباره دستور، دانلود از ادامه انجام شود.

# 2. Download main  PyTorch 1.13.1 file(particular for python 3.7 and CUDA 11.7)
# Flag -c operate for ....

wget -c https://download.pytorch.org/whl/cu117/torch-1.13.1%2Bcu117-cp37-cp37m-linux_x86_64.whl

# 3. دانلود TorchVision (مکمل بینایی ماشین)

# 3. Download TorchVision (machine vision complementary)

wget -c https://download.pytorch.org/whl/cu117/torchvision-0.14.1%2Bcu117-cp37-cp37m-linux_x86_64.whl

# 4. دانلود Torchaudio (فقط برای تکمیل وابستگی ها)
# 4. Download Torchaudio (to compelete applications)

wget -c https://download.pytorch.org/whl/cu117/torchaudio-0.13.1%2Bcu117-cp37-cp37m-linux_x86_64.whl

```
۳. نصب فایل های دانلود شده:

```bash

pip install torch-1.13.1+cu117-cp37-cp37m-linux_x86_64.whl
pip install torchvision-0.14.1+cu117-cp37-cp37m-linux_x86_64.whl
pip install torchaudio-0.13.1+cu117-cp37-cp37m-linux_x86_64.whl

```

---

### ۷.۳. نصب کتابخانه کلاینت CARLA (The Bridge Configuration)



* **تلاش ناموفق:** استفاده از دستور `pip install carla`.
* *علت شکست:* مخزن PyPI نسخه 0.9.15 را نصب می‌کند که پروتکل شبکه آن با سرور 0.9.10 سازگار نیست.
( کجا دستور اینستال کارلا دادیم؟ این همون بار اول انجام شد با موفقیت!!!)

* **راهکار نهایی (Manual .egg Injection):**
۱. دانلود فایل فشرده `CARLA_0.9.10.tar.gz`.
۲. استخراج انحصاری فایل `.egg` (کتابخانه کامپایل شده پایتون):
۳. نصب وابستگی‌های جانبی (`numpy`, `pygame`, `open3d`) از طریق pip.

```bash

# 1. ساخت پوشه و رفتن به آن
# 1. Create folder ...

mkdir -p ~/carla_client_lib
cd ~/carla_client_lib

# 2. دانلود فایل کلاینت (اگر قبلاً دانلود نشده)
# 2. download client file

wget -c https://carla-releases.s3.eu-west-3.amazonaws.com/Linux/CARLA_0.9.10.tar.gz

# 3. استخراج فایل Egg (قلب تپنده ارتباط با سرور)
# 3. extract Egg file 

tar -xvf CARLA_0.9.10.tar.gz CARLA_0.9.10/PythonAPI/carla/dist/carla-0.9.10-py3.7-linux-x86_64.egg --strip-components=4

# 4. نصب سایر کتابخانه‌های گرافیکی و محاسباتی مورد نیاز
# 4. install other required graphical and computing labs

pip install --default-timeout=1000 pygame numpy networkx open3d shapely

```

---

### ۷.۴. اتصال کلاینت به کانتینر داکر (Client-Docker Connectivity)


باید ببینیم آیا کلاینت (روی اوبونتو ۲۲) می‌تواند سرور (داخل داکر) را ببیند یا خیر. 
۱. یک فایل جدید ساخته و کد تست را اجرا کردیم:

```bash
# ساخت فایل تست
# creat test file

nano test_final.py

```
۲. کد زیر داخل فایل نوشته شد: 

```bash
import sys
import os
import glob
import time

try:
 # آدرس‌دهی داینامیک به فایل Egg که دانلود کردیم
# address the Egg file dynamically

    egg_file = os.path.expanduser("~/carla_client_lib/carla-0.9.10-py3.7-linux-x86_64.egg")
    sys.path.append(egg_file)
    import carla
    print("✅ Library Import Successful: carla")
except IndexError:
    print("❌ ERROR: carla egg file not found in ~/carla_client_lib")
    sys.exit(1)

def main():
    print("🔄 Attempting to connect to CARLA Server at localhost:2000...")
    try:
 # اتصال به سرور (با تایم‌اوت ۱۰ ثانیه)
# connect to server(by 10 sec timeout)

        client = carla.Client('localhost', 2000)
        client.set_timeout(10.0)
 # دریافت اطلاعات جهان
# get world information

        world = client.get_world()
        print(f"\n🌟 SUCCESS! Connected to Simulator.")
        print(f"🗺️  Map Name: {world.get_map().name}")
        print(f"🖥️  Server Version: {client.get_server_version()}")
        
    except RuntimeError as e:
        print(f"\n❌ CONNECTION FAILED: {e}")
        print("💡 Hint: Ensure Docker container is running with ports 2000-2002 mapped.")

if __name__ == '__main__':
    main()

```
فایل را ذخیره`(Ctrl+X, Y, Enter)`و اجرا کردیم: 

```bash
python test_final.py

```
Failed ❌

* **چالش فنی:** اسکریپت‌های پایتون در هنگام `import carla` با خطای `ModuleNotFoundError` مواجه می‌شدند، زیرا فایل `.egg` یک پکیج استاندارد نیست و در مسیرهای پیش‌فرض پایتون (`site-packages`) قرار ندارد.


* **راهکار نهایی(Smart Auto-Discovery Script):**
 
پیاده‌سازی یک مکانیزم "کشف خودکار" در ابتدای اسکریپت‌های پایتون که قبل از ایمپورت کردن ماژول، مسیر فایل`.egg`را پیدا کرده و به`sys.path`اضافه می‌کند:

```bash
import glob
import os
import sys
import time

# --- AUTO-DISCOVERY MAGIC ---
# این بخش خودکار می‌گردد تا فایل اگ را پیدا کند
# this part automatically finds the Egg file 

try:
    # جستجو در پوشه هوم و پوشه فعلی
# search in home and current folder

    search_paths = [
        os.path.expanduser("~/carla_client_lib/*.egg"),
        os.path.abspath("./*.egg"),
        os.path.expanduser("~/carla_sim/PythonAPI/carla/dist/*.egg") 
    ]
    
    found_egg = None
    for pattern in search_paths:
        eggs = glob.glob(pattern)
        if eggs:
            found_egg = eggs[0]
            break
            
    if found_egg:
        print(f"✅ Found CARLA Egg file: {found_egg}")
        sys.path.append(found_egg)
    else:
        print("❌ CRITICAL ERROR: Could not find any .egg file!")
        print("   Please ensure 'carla-0.9.10-py3.7-linux-x86_64.egg' exists in ~/carla_client_lib")
        sys.exit(1)

    import carla
    print("✅ Library Import Successful: carla")

except ImportError as e:
    print(f"❌ IMPORT ERROR: {e}")
    sys.exit(1)
# -----------------------------

def main():
    print("🔄 Attempting to connect to CARLA Server (localhost:2000)...")
    try:
        client = carla.Client('localhost', 2000)
        client.set_timeout(5.0)
        
        world = client.get_world()
        print(f"\n🌟 SUCCESS! Connected to Simulator.")
        print(f"🗺️  Map Name: {world.get_map().name}")
        
    except RuntimeError as e:
        print(f"\n❌ CONNECTION FAILED: {e}")
        print("💡 Hint: Is the Docker container running? (docker ps)")

if __name__ == '__main__':
    main()

```
یا این؟
```bash
sys.path.append(glob.glob("**/carla-*-py3.7-*.egg", recursive=True)[0])
import carla

```
نتیجه تست: اتصال موفقیت‌آمیز کلاینت (Ubuntu Host) به سرور (Docker Container) روی پورت`localhost:2000`و دریافت نام نقشه`(Town04)`.
