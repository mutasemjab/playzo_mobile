# Playzo · الهوية البصرية

## الشعار

يجمع الرمز حرف P وزرّ تشغيل وفراغًا مثلثًا وصاعقة بنفسجية. تظهر كلمة Playzo بالاتجاه اللاتيني دائمًا. أعط الرمز مساحة فارغة بمقدار ربع عرضه على الأقل، وحافظ على نسبة أبعاده. استخدم الرمز منفردًا في أيقونة التشغيل وشريط المتصفّح. استخدم الاسم بجانبه في رأس التطبيق ولوحة الإدارة. تظهر الكلمة بالأبيض على الخلفية الداكنة وبالحبر على الخلفية الفاتحة.

## الألوان والخطوط

| الاستخدام | اللون |
| --- | --- |
| زر اللعب الداكن والتقدّم | `#C2FC58` |
| التفاعل في الوضع الفاتح | `#6738DC` |
| البنفسجي | `#8C63FE` |
| النعناعي | `#58EBD5` |
| المكافأة | `#FFBE47` |
| الخلفية الداكنة | `#0D0E14` |
| خلفية الأيقونة | `#10111A` |
| الخلفية الفاتحة | `#F8F9FC` |
| النص على الليموني والفاتح | `#111318` |

استخدم Outfit بوزن 900 للاسم، وAlexandria للعربية في التطبيق. تبقى العناصر القابلة للنقر مقروءة في الوضعين وترافق اللون أيقونة أو تسمية. ترافق ملفات الخطوط تراخيصها.

## طريقة الإنشاء

وُلّد الرمز الشفاف باستخدام أداة ImageGen المدمجة، مع تفعيل الشفافية وبدون صور مرجعية. صُمّم الشعار الأفقي بدمج الرمز والكلمة بخط Outfit. أعيد توليد أحجام Android وiOS والويب عبر flutter_launcher_icons.

### وصف التوليد الأصلي

> Design the final icon mark of Playzo, a premium swipe-through mobile arcade app. A single iconic original custom uppercase P monogram that is also a chunky right-facing play button, a bold acid-lime (#C2FC58) forward-leaning P with a triangular transparent play cutout, a deep violet (#8252FF) thick offset underside that folds into a lightning bolt at the lower left, an electric mint edge, very slight shiny bevel like polished molded vinyl. Square composition, one large compact perfectly centered crisp silhouette, about 86% of canvas height, fully readable at 32px. Bold geometric, friendly and mischievous arcade energy. High-contrast lime front face, minimal clean surfaces, impeccable craft. Transparent outside and through play opening. Isolated single logo, no background, no surrounding tile, no shadows outside, no frame, no additional lettering or words, no trademark, no extra shapes. Only the P icon.

[الشعار الأفقي](Playzo.svg) يحتوي الرمز والخط لعرضه مستقلًا. [الأيقونة الشفافة](../../assets/art/mark.png) و[أيقونة المتجر](../../assets/art/app.png) في مجلد الأصول. لتجديد أيقونات المنصات بعد استبدال الأصل شغّل `dart run flutter_launcher_icons` في جذر المشروع.
