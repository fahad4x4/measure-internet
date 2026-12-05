# measure-internet

> A Bash script that measures your internet download speed, upload speed, ping, and web response time in one run.

[English](#english) | [العربية](#arabic)

![Bash](https://img.shields.io/badge/shell-bash-4EAA25?logo=gnubash&logoColor=white)
![License: Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-blue)

---

<a id="english"></a>

## English

### Overview

`internet_speed_test.sh` checks the quality of your internet connection and prints a short summary:

- **Download speed** — time to download a test file (10, 25 or 100 MB) from Cloudflare's public speed test endpoint (`https://speed.cloudflare.com/__down`).
- **Upload speed** — time to upload 5, 10 or 25 MB of data to `https://speed.cloudflare.com/__up`.
- **Ping time** — the average of 10 pings, with packet loss.
- **Response time** — the average of 3 requests to `https://www.google.com`.

Speeds are shown in both Mbit/s and MB/s, and the amount actually transferred is printed so a cut-short run is visible instead of silently reporting a low speed.

### Features

- Checks that `curl`, `ping`, and `awk` are installed before starting, and exits with a clear message if one is missing.
- Uses only `curl` for the speed tests; no extra speed test tool is needed.
- Retries each speed test once before reporting a failure.
- Warns when a transfer was cut short, so a slow reading is explained instead of trusted.
- `--json` for scripting and dashboards, `--size` to trade accuracy for speed.
- Colours are dropped when the output is redirected or `NO_COLOR` is set.

### Requirements

- Bash
- `curl`
- `ping`
- `awk`

For example, on Debian/Ubuntu:

```bash
sudo apt install curl iputils-ping gawk
```

### Installation

```bash
git clone https://github.com/fahad4x4/measure-internet.git
cd measure-internet
chmod +x internet_speed_test.sh
```

### Usage

```bash
./internet_speed_test.sh
```

| Option | Meaning |
| --- | --- |
| `-h`, `--help` | Show usage and exit |
| `-V`, `--version` | Show the script version and exit |
| `-s`, `--size SIZE` | `small` (10 MB), `normal` (25 MB, default) or `large` (100 MB) |
| `--host HOST` | Host used for the ping test (default: `google.com`) |
| `--url URL` | URL used for the response-time test |
| `--json` | Print one JSON object instead of the report |
| `-q`, `--quiet` | Print the result lines only |

Output format (values depend on your connection):

```text
Download:  71.28 Mbit/s  (8.91 MB/s)
           10.0 MB transferred
Upload:    35.43 Mbit/s  (4.43 MB/s)
           5.0 MB sent
Ping:      85.3 ms average to google.com (0% loss)
Response:  370 ms average (3 tries, https://www.google.com)
```

```bash
./internet_speed_test.sh --size small --json
./internet_speed_test.sh --host 1.1.1.1 --quiet
```

A full run takes a little while, since it includes a download, an upload, and 10 pings.

### Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Every test ran |
| `1` | The download test failed (the core measurement) |
| `2` | Finished, but a test failed or was cut short |

### Project structure

```text
measure-internet/
├── internet_speed_test.sh   # the measurement script
├── LICENSE                  # Apache License 2.0
└── README.md
```

### License

Released under the Apache License 2.0. See [LICENSE](LICENSE).

### Author

**Fahad ALGhathbar** — GitHub: [@fahad4x4](https://github.com/fahad4x4)

---

<a id="arabic"></a>

<div dir="rtl">

## العربية

### نظرة عامة

يقيس السكربت `internet_speed_test.sh` جودة اتصالك بالإنترنت ويعرض ملخصًا مختصرًا يشمل:

- **سرعة التنزيل** — الوقت اللازم لتنزيل ملف اختبار بحجم 10 أو 25 أو 100 ميغابايت من خدمة اختبار السرعة العامة لدى Cloudflare (`https://speed.cloudflare.com/__down`).
- **سرعة الرفع** — الوقت اللازم لرفع 5 أو 10 أو 25 ميغابايت من البيانات إلى `https://speed.cloudflare.com/__up`.
- **زمن الاستجابة (Ping)** — متوسط 10 طلبات ping، مع نسبة فقدان الحزم.
- **زمن استجابة الويب** — متوسط 3 طلبات إلى `https://www.google.com`.

تُعرض السرعة بوحدتين (Mbit/s وMB/s)، ويُطبع الحجم المنقول فعلًا حتى يظهر القياس المقتطع بدل أن يُقرأ رقم منخفض بلا تفسير.

### المزايا

- التحقق من تثبيت `curl` و`ping` و`awk` قبل البدء، والخروج برسالة واضحة إذا كانت إحداها غير مثبتة.
- يعتمد على `curl` وحده في اختبار السرعة، دون الحاجة إلى أداة اختبار سرعة إضافية.
- إعادة المحاولة مرة واحدة لكل اختبار سرعة قبل الإبلاغ عن الفشل.
- تحذير عند اقتطاع النقل، فيُفسَّر الرقم المنخفض بدل أن يُؤخذ كقياس صحيح.
- `--json` للاستخدام في السكربتات ولوحات المتابعة، و`--size` للمقايضة بين الدقة والسرعة.
- تُلغى الألوان عند توجيه الخرج إلى ملف أو عند ضبط `NO_COLOR`.

### المتطلبات

- Bash
- `curl`
- `ping`
- `awk`

على سبيل المثال، في Debian أو Ubuntu:

```bash
sudo apt install curl iputils-ping gawk
```

### التثبيت

```bash
git clone https://github.com/fahad4x4/measure-internet.git
cd measure-internet
chmod +x internet_speed_test.sh
```

### طريقة الاستخدام

```bash
./internet_speed_test.sh
```

| الخيار | المعنى |
| --- | --- |
| `-h`، `--help` | عرض الاستخدام والخروج |
| `-V`، `--version` | عرض إصدار السكربت والخروج |
| `-s`، `--size SIZE` | `small` (10 م.ب)، `normal` (25 م.ب، الافتراضي)، `large` (100 م.ب) |
| `--host HOST` | المضيف المستخدم في اختبار ping (الافتراضي: `google.com`) |
| `--url URL` | الرابط المستخدم في اختبار زمن الاستجابة |
| `--json` | طباعة كائن JSON واحد بدل التقرير |
| `-q`، `--quiet` | طباعة أسطر النتيجة فقط |

شكل المخرجات (تختلف القيم بحسب اتصالك):

```text
Download:  71.28 Mbit/s  (8.91 MB/s)
           10.0 MB transferred
Upload:    35.43 Mbit/s  (4.43 MB/s)
           5.0 MB sent
Ping:      85.3 ms average to google.com (0% loss)
Response:  370 ms average (3 tries, https://www.google.com)
```

```bash
./internet_speed_test.sh --size small --json
./internet_speed_test.sh --host 1.1.1.1 --quiet
```

### رموز الخروج

| الرمز | المعنى |
| --- | --- |
| `0` | نجحت كل الاختبارات |
| `1` | فشل اختبار التنزيل (القياس الأساسي) |
| `2` | انتهى، لكن أحد الاختبارات فشل أو اقتُطع |
Response time for https://www.google.com: <value> s
```

يستغرق التشغيل الكامل بعض الوقت، لأنه يتضمن تنزيلًا ورفعًا و10 طلبات ping.

### هيكل المشروع

```text
measure-internet/
├── internet_speed_test.sh   # سكربت القياس
├── LICENSE                  # رخصة Apache 2.0
└── README.md
```

### الرخصة

المشروع منشور بموجب رخصة Apache الإصدار 2.0. راجع ملف [LICENSE](LICENSE).

### المؤلف

**فهد الغثبر** — حساب GitHub: [@fahad4x4](https://github.com/fahad4x4)

</div>
