# ملاحظاتي
حزمة مصدر Flutter أولية، وليست APK جاهزاً للتثبيت.

- تم استلام ملف `google-services.json` والتحقق من تطابقه مع المشروع `my-notes-bf2bc` والحزمة `com.mynotes.app`، وهو موجود في `android/app/google-services.json`.
- Firebase project: `my-notes-bf2bc`.
- Android package: `com.mynotes.app`.
- التطبيق يدعم تسجيل البريد وكلمة المرور وGoogle، وإنشاء الملاحظات وتعديلها وحذفها والبحث فيها مع مزامنة Firestore.
- لتشغيله تحتاج Flutter SDK: نفّذ `flutter pub get` ثم `flutter run`.
- تسجيل Google على Android يتطلب إضافة SHA-1/SHA-256 من مفتاح توقيع التطبيق إلى إعدادات Firebase.
- iPhone يحتاج تسجيل تطبيق iOS منفصل وإضافة `GoogleService-Info.plist` عبر FlutterFire/Xcode. لا يمكن استخدام ملف Android على iPhone.
- التذكيرات والإشعارات السحابية لم تكتمل في هذه النسخة. تتطلب وظيفة سحابية وإعداد APNs على iOS.
- بناء iOS وتوقيعه يتطلب macOS وXcode وحساب Apple Developer للنشر.
