# My-Thesis-LabBook
# مستندات فنی: راه‌اندازی شبیه‌ساز CARLA روی سخت‌افزار مدرن

**تاریخ:** ۷ ژانویه ۲۰۲۶
**نویسنده:** [زهرا عرفانی اصل]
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


import carla
import random

def main():
    client = carla.Client('localhost', 2000)
    client.set_timeout(10.0)
    world = client.get_world()
    blueprint_library = world.get_blueprint_library()
    # ۱. ایجاد خودرو
    bp = blueprint_library.filter('model3')[0]
    spawn_point = random.choice(world.get_map().get_spawn_points())
    vehicle = world.spawn_actor(bp, spawn_point)
    # ۲. تنظیم حرکت خودکار
    vehicle.set_autopilot(True)
    # ۳. اضافه کردن سنسور دوربین (مثال)
    cam_bp = blueprint_library.find('sensor.camera.rgb')
    spawn_point = carla.Transform(carla.Location(x=2.5, z=0.7))
    sensor = world.spawn_actor(cam_bp, spawn_point, attach_to=vehicle)
    # دریافت داده
    sensor.listen(lambda image: print("Image captured: ", image.frame))

    print("Vehicle spawned! Press Ctrl+C to stop.")
    try:
        while True:
            world.wait_for_tick()
    except KeyboardInterrupt:
        pass
if name == '__main__':
    main()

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

# Set up Docker runtime to recognize the GPU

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

# 1. Increase timeout period (to solve slow internet issues)

conda config --set remote_read_timeout_secs 300.0

# 2. Remove default problematic channels from config (which cause license errors)

conda config --remove channels defaults --force

# 3. Add a free and open-source channel (forcing the use of conda-forge)

conda config --add channels conda-forge
conda config --set channel_priority strict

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
# 1. Install wget

sudo apt install wget -y


# 2. Download main PyTorch 1.13.1 file (for Python 3.7 and CUDA 11.7)
# The -c flag ensures that if internet connection drops, rerunning the command will resume download from where it left off.

wget -c https://download.pytorch.org/whl/cu117/torch-1.13.1%2Bcu117-cp37-cp37m-linux_x86_64.whl


# 3. Download TorchVision (computer vision companion)

wget -c https://download.pytorch.org/whl/cu117/torchvision-0.14.1%2Bcu117-cp37-cp37m-linux_x86_64.whl

# 4. Download Torchaudio (only for completing dependencies)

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

# 1. Create directory and navigate to it

mkdir -p ~/carla_client_lib
cd ~/carla_client_lib

# 2. Download client file 

wget -c https://carla-releases.s3.eu-west-3.amazonaws.com/Linux/CARLA_0.9.10.tar.gz

# 3. Extract Egg file 

tar -xvf CARLA_0.9.10.tar.gz CARLA_0.9.10/PythonAPI/carla/dist/carla-0.9.10-py3.7-linux-x86_64.egg --strip-components=4

# 4. Install other required graphical and computational libraries

pip install --default-timeout=1000 pygame numpy networkx open3d shapely

```

---

### ۷.۴. اتصال کلاینت به کانتینر داکر (Client-Docker Connectivity)


باید ببینیم آیا کلاینت (روی اوبونتو ۲۲) می‌تواند سرور (داخل داکر) را ببیند یا خیر. 
۱. یک فایل جدید ساخته و کد تست را اجرا کردیم:

```bash
# Creat test file

nano test_final.py

```
۲. کد زیر داخل فایل نوشته شد: 

```bash
import sys
import os
import glob
import time

try:
# Dynamic addressing for the downloaded Egg file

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
# Connect to server (with 10-second timeout)

        client = carla.Client('localhost', 2000)
        client.set_timeout(10.0)
# Get world information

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
# This section automatically findes the Egg file

try:
# search  in home and current directories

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

حتماً. این ادامه گزارش فنی است که دقیقاً وقایع اخیر (از لحظه ارور Import تا موفقیت نهایی) را پوشش می‌دهد. این بخش را می‌توانید دقیقاً زیر گزارش قبلی (بعد از بند ۸) اضافه کنید.

۹. رفع اشکال اتصال و وابستگی‌های سیستمی (Connectivity Troubleshooting)
پس از نصب اولیه محیط پایتون، در مرحله تست اتصال با دو چالش فنی مهم روبرو شدیم که مربوط به «مسیردهی پایتون» و «کتابخانه‌های باینری لینوکس» بود.

۹.۱. خطای عدم شناسایی ماژول (ModuleNotFoundError)

اقدام: اجرای اسکریپت تست اولیه (test_final.py).

خطای مشاهده شده:

Plaintext
ModuleNotFoundError: No module named 'carla'
تحلیل فنی: با وجود اینکه فایل .egg دانلود شده بود، مفسر پایتون (Python Interpreter) نمی‌توانست آن را پیدا کند. دلیل این امر، تفاوت جزئی در مسیر (Path) یا نام فایل در کد نسبت به فایل واقعی روی دیسک بود.

راهکار (Auto-Discovery Implementation): به جای آدرس‌دهی دستی (Hardcoded Path)، مکانیزم «کشف خودکار» با استفاده از کتابخانه glob پیاده‌سازی شد تا فایل .egg را فارغ از تغییر نام یا نسخه، پیدا کند و به sys.path اضافه نماید:

Python
# کد اصلاح شده برای پیدا کردن خودکار فایل
egg_path = glob.glob(os.path.expanduser("~/carla_client_lib/carla-*.egg"))[0]
sys.path.append(egg_path)
۹.۲. خطای وابستگی باینری (Missing Shared Object)

اقدام: اجرای مجدد اسکریپت پس از اصلاح مسیر.

خطای مشاهده شده:

Plaintext
ImportError: libxerces-c-3.2.so: cannot open shared object file: No such file or directory
تحلیل فنی: فایل .egg کارلا حاوی کدهای کامپایل شده C++ است. این کدها برای اجرا نیاز به کتابخانه‌های سیستمی خاصی دارند. کتابخانه libxerces-c (مسئول پردازش XML برای نقشه‌های OpenDRIVE) در توزیع استاندارد Ubuntu 22.04 نصب نیست، اما CARLA 0.9.10 به آن نیاز حیاتی دارد.

راهکار (System Dependency Injection): نصب دستی کتابخانه مورد نظر از مخازن اوبونتو:

Bash
sudo apt update
sudo apt install -y libxerces-c3.2
۹.۳. تایید نهایی زیرساخت (Final Validation)

اقدام: اجرای نهایی اسکریپت تست اتصال.

نتیجه:

شناسایی موفق فایل .egg.

اتصال موفق به سرور داکر روی پورت 2000.

دریافت اطلاعات نقشه: Town03.

Plaintext
🌟 SUCCESS! Connected to Simulator.
🗺️ Map Name: Town03
وضعیت فعلی پروژه: زیرساخت کلاینت-سرور کاملاً پایدار است. ما اکنون آماده اجرای فاز دوم (توسعه سنسور ISAC) هستیم.

آیا فایل isac_sensor.py و کد تستی که در پیام قبل فرستادم را ساختید؟ اگر بله، نتیجه اجرا را بفرستید تا تحلیل کنم.




یا این؟



```bash
sys.path.append(glob.glob("**/carla-*-py3.7-*.egg", recursive=True)[0])
import carla

```
نتیجه تست: اتصال موفقیت‌آمیز کلاینت (Ubuntu Host) به سرور (Docker Container) روی پورت`localhost:2000`و دریافت نام نقشه`(Town04)`.
