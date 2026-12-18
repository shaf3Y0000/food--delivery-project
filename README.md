# Food Delivery Time Prediction

مشروع machine learning بيتوقّع وقت توصيل الطلب بالدقايق، مع تطبيق ويب، ديبلوي على Docker، ومراقبة بـ Grafana.

## الموديل

- **الخوارزمية:** RandomForestRegressor (100 شجرة، max_depth = 6)
- **النتائج على بيانات الاختبار:** R² = **0.9021** · MAE = **8.15** دقيقة · RMSE = **11.21** دقيقة
- **الفيتشرز النهائية (5):** Preparation_Time_Min · Road_Distance_km · Traffic_Level · Vehicle_Type · Pickup_Zone

أهمية الفيتشرز: Road_Distance 53.8% · Vehicle_Type 28.8% · Traffic_Level 14.1% · Preparation_Time 3.25%

اتشال Weather و Delivery_Distance_Category لأن أهميتهم كانت 0.12% و 0.0%، والـ R² نزل من 0.9027 لـ 0.9021 بس.

## الملفات

| الملف | الوظيفة |
|---|---|
| `notebook.ipynb` | التدريب، التحليل، فحص الـ drift، وتصدير الموديل |
| `export.json` | الموديل بعد التصدير (الشجرات + الفيتشرز + 20 حالة اختبار) |
| `index.html` | التطبيق: صفحة بتقرا export.json وتحسب التوقع |
| `Dockerfile` | يبني صورة nginx فيها الصفحة |
| `docker-compose.yml` | يشغّل التطبيق + المراقبة كلها |
| `prometheus.yml` | إعداد Prometheus (سحب كل 5 ثواني) |
| `grafana/` | الداشبورد والداتاسورس بيتحمّلوا تلقائيًا |

## التشغيل

التطبيق + المراقبة كاملة:

```bash
docker compose up -d --build
```

| الخدمة | الرابط |
|---|---|
| التطبيق | http://localhost:8080 |
| Grafana | http://localhost:3000 (admin / admin) |
| Prometheus | http://localhost:9090 |

الداشبورد اسمها **Food Delivery App - Monitoring** وفيه 4 لوحات: عدد الريكوستات في الثانية، الاتصالات النشطة، استهلاك الـ CPU، واستهلاك الميموري.

التطبيق لوحده من Docker Hub:

```bash
docker run -d -p 8080:80 shaf3y0007/food-delivery:v1
```

## المراقبة

| الخدمة | الدور |
|---|---|
| `app` | nginx + الصفحة على بورت 8080 |
| `nginx-prometheus-exporter` | بيحوّل إحصائيات nginx لمقياس Prometheus |
| `cadvisor` | بيقيس استهلاك الكونتينرات (CPU / Memory) |
| `prometheus` | بيسحب المقياس كل 5 ثواني ويخزّنه |
| `grafana` | بيعرض كل ده في داشبورد |

تدفق البيانات: **التطبيق → exporters → Prometheus → Grafana**

## ملاحظة

المراقبة الحالية بتقيس صحة النظام واستهلاكه. مراقبة دقة الموديل نفسها على بيانات حقيقية (drift) هي الخطوة التالية، والخلية بتاعتها موجودة في الـ notebook.
