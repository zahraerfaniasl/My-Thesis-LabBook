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
