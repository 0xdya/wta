# WTA - Website To App

سكربت bash بسيط يحوّل أي موقع ويب إلى تطبيق مستقل على سطح مكتب لينكس، مع أيقونة قابلة للتخصيص تظهر في قائمة التطبيقات.

## التثبيت

### التثبيت السريع (أمر واحد)

```bash
curl -fsSL https://raw.githubusercontent.com/0xdya/wta/main/install.sh | bash
```

### التثبيت اليدوي

```bash
git clone https://github.com/0xdya/wta.git
cd wta
chmod +x install.sh
./install.sh
```

## المتطلبات

- curl
- ImageMagick
- fzf *(اختياري — لتشغيل الواجهة التفاعلية الكاملة في الطرفية)*
- Chromium أو أي متصفح مبني عليه مثل Brave, Vivaldi, Helium ... `يدعم --app`
- Firefox أو أي متصفح مبني عليه مثل Zen Browser, LibreWolf, Floorp ... `يعمل ببروفايل مستقل و userChrome.css`

### تثبيت المتطلبات

**Arch**
```bash
sudo pacman -S curl imagemagick fzf chromium
```

**Fedora**
```bash
sudo dnf install curl ImageMagick fzf chromium
```

**Debian / Ubuntu**
```bash
sudo apt install curl imagemagick fzf chromium
```

> يمكنك استبدال `chromium` بأي متصفح مدعوم آخر مثل `brave` أو `firefox` أو `zen-browser`.

## الاستخدام

### الوضع التفاعلي

```bash
wta
```

1. اختر المتصفح.
   ![اختيار المتصفح](img/1.png)
2. اكتب اسم التطبيق.
   ![اسم التطبيق](img/2.png)
3. اكتب رابط الموقع.
   ![رابط الموقع](img/3.png)
4. حدّد مسار الأيقونة (اختياري).
   ![الأيقونة](img/4.png)

### الاستخدام السريع

```bash
wta AppName URL [icon]
```

لتحديد المتصفح:

```bash
WTA_BROWSER=brave wta AppName URL [icon]
```

لتحديد بروفايل محدد في متصفحات Chromium (في حال وجود أكثر من بروفايل):

```bash
WTA_BROWSER=helium-browser WTA_PROFILE="Profile 1" wta AppName URL [icon]
```

لاستيراد الكوكيز وبيانات تسجيل الدخول من بروفايل Firefox / Zen موجود:

```bash
WTA_BROWSER=zen-browser WTA_IMPORT_PROFILE=~/.zen/my-profile wta AppName URL [icon]
```

## أوامر أخرى

| الأمر | الوظيفة |
|---|---|
| `wta -l` | عرض التطبيقات التي أنشأتها |
| `wta -e youtube` | تعديل تطبيق محدد (الرابط، الاسم، الأيقونة، المتصفح، البروفايل) |
| `wta -d` | إضافة أو إزالة اختصار تطبيق `WTA` نفسه في قائمة التطبيقات |
| `wta -u` | تحديث الأداة |
| `wta -r youtube` | حذف تطبيق محدد |

## إزالة الأداة

```bash
./uninstall.sh
```

> احذف تطبيقاتك أولًا بـ `wta -r` قبل إزالة الأداة.