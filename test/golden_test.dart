// Visual QA harness: renders the real screens to PNG goldens so the layout can
// be reviewed without a device. Run with:
//   flutter test test/golden_test.dart --update-goldens
import 'dart:io';

import 'package:arayeshyar/app_theme.dart';
import 'package:arayeshyar/data/models.dart';
import 'package:arayeshyar/data/store.dart';
import 'package:arayeshyar/jalali_utils.dart';
import 'package:arayeshyar/ui/appointment_form_page.dart';
import 'package:arayeshyar/ui/customer_profile_page.dart';
import 'package:arayeshyar/ui/customers_page.dart';
import 'package:arayeshyar/ui/finance_page.dart';
import 'package:arayeshyar/ui/gallery_page.dart';
import 'package:arayeshyar/ui/icons.dart';
import 'package:arayeshyar/ui/login_page.dart';
import 'package:arayeshyar/ui/manage_page.dart';
import 'package:arayeshyar/ui/onboarding_page.dart';
import 'package:arayeshyar/ui/reminders_page.dart';
import 'package:arayeshyar/ui/services_page.dart';
import 'package:arayeshyar/ui/settings_page.dart';
import 'package:arayeshyar/ui/shell.dart';
import 'package:arayeshyar/ui/splash_page.dart';
import 'package:arayeshyar/ui/glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePaths extends PathProviderPlatform {
  _FakePaths(this.base);
  final String base;

  @override
  Future<String?> getApplicationDocumentsPath() async => base;
  @override
  Future<String?> getTemporaryPath() async => base;
  @override
  Future<String?> getApplicationSupportPath() async => base;
}

Finder appIcon(AppIconData data) =>
    find.byWidgetPredicate((w) => w is AppIcon && w.icon == data);

Widget wrap(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (c, w) => Directionality(textDirection: TextDirection.rtl, child: w!),
      home: child,
    );

void seed() {
  final s = AppStore.i;
  s.email = 'sara@example.com';
  s.salon = Salon(
    name: 'سالن آیینه',
    owner: 'سارا امیری',
    phone: '۰۹۱۲ ۱۱۱ ۲۲۳۳',
    address: 'تهران، ونک',
  );
  s.services = [
    Service(id: 'sv1', name: 'رنگ و مش', category: 'رنگ', price: 1850000, duration: 60, note: 'رنگ متناسب با پایه مو'),
    Service(id: 'sv2', name: 'کوتاهی مو', category: 'کوتاهی', price: 480000, duration: 45, note: 'کوتاهی و فرمرحی'),
    Service(id: 'sv3', name: 'براشینگ', category: 'مو', price: 320000, duration: 30, note: 'حالت‌دهی با برس'),
    Service(id: 'sv4', name: 'مانیکور', category: 'ناخن', price: 420000, duration: 45, note: 'فرمرحی و رسیدگی'),
    Service(id: 'sv5', name: 'مراقبت مو', category: 'مراقبت', price: 780000, duration: 45, note: 'آبرسانی و ترمیم'),
    Service(id: 'sv6', name: 'میکاپ', category: 'میکاپ', price: 590000, duration: 60, note: 'میکاپ مجلسی'),
  ];
  s.customers = [
    Customer(id: 'c1', name: 'نگار احمدی', phone: '0912 746 1835', tag: 'وفادار', balance: 350000, note: 'پیشانی رنگ حساسیت انجام شود.'),
    Customer(id: 'c2', name: 'مریم رضایی', phone: '0935 641 9280', tag: 'وفادار'),
    Customer(id: 'c3', name: 'لیلا کریمی', phone: '0912 486 4357', tag: 'دارای بدهی', balance: 250000),
    Customer(id: 'c4', name: 'الهام موسوی', phone: '0919 732 4560', tag: 'فعال'),
    Customer(id: 'c5', name: 'پریسا حسینی', phone: '0912 358 7245', tag: 'غیرفعال'),
  ];
  final today = DateTime.now();
  final k = dayKey(today);
  s.appts = [
    Appt(id: 'a1', customerId: 'c4', customerName: 'الهام موسوی', serviceId: 'sv3', serviceName: 'براشینگ', day: k, start: 540, duration: 30, price: 320000, status: ApptStatus.done),
    Appt(id: 'a2', customerId: 'c1', customerName: 'نگار احمدی', serviceId: 'sv1', serviceName: 'رنگ و مش', day: k, start: 630, duration: 60, price: 1850000, status: ApptStatus.reserved, note: 'رنگ سر: نمونه قبلی در پرونده است.'),
    Appt(id: 'a3', customerId: 'c2', customerName: 'مریم رضایی', serviceId: 'sv2', serviceName: 'کوتاهی مو', day: k, start: 720, duration: 45, price: 480000, status: ApptStatus.reserved),
    Appt(id: 'a4', customerId: 'c3', customerName: 'لیلا کریمی', serviceId: 'sv5', serviceName: 'مراقبت مو', day: k, start: 840, duration: 45, price: 780000, status: ApptStatus.pending),
    Appt(id: 'a5', customerId: 'c5', customerName: 'پریسا حسینی', serviceId: 'sv4', serviceName: 'مانیکور', day: k, start: 960, duration: 45, price: 420000, status: ApptStatus.canceled),
  ];
  s.txns = [
    Txn(id: 't1', title: 'فروش شامپو بدون سولفات', amount: 520000, day: k, income: true, category: 'فروش محصول'),
    Txn(id: 't2', title: 'خرید مواد مصرفی', amount: 620000, day: k, income: false, category: 'خرید مواد'),
    Txn(id: 't3', title: 'دریافت بیعانه', amount: 400000, day: k, income: true, category: 'فروش محصول'),
  ];
  s.stock = [
    StockItem(id: 'st1', name: 'اکسیدان ۶٪', qty: 1, minQty: 3, unit: 'بطری'),
    StockItem(id: 'st2', name: 'ماسک ترمیم مو', qty: 2, minQty: 4, unit: 'عدد'),
  ];
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = Directory.systemTemp.createTempSync('arayeshyar_test');
    PathProviderPlatform.instance = _FakePaths(dir.path);
    SharedPreferences.setMockInitialValues({});
    final loader = FontLoader('Vazirmatn');
    for (final w in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(rootBundle.load('assets/fonts/Vazirmatn-$w.ttf'));
    }
    await loader.load();

    // Material icons font so icons render in the screenshots (test-only).
    final iconFont = File(
        'C:/Users/NewTech/develop/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
    if (iconFont.existsSync()) {
      final iconLoader = FontLoader('MaterialIcons');
      iconLoader.addFont(Future.value(ByteData.sublistView(iconFont.readAsBytesSync())));
      await iconLoader.load();
    }
    seed();
  });

  Future<void> shot(WidgetTester tester, Widget page, String name,
      {Future<void> Function()? after}) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(page));
    await tester.pump(const Duration(milliseconds: 350));
    if (after != null) await after();
    await tester.pump(const Duration(milliseconds: 350));
    // let asset images (logo) finish decoding before the snapshot
    await tester.runAsync(() async {
      await precacheImage(
          const AssetImage(AppLogo.asset), tester.element(find.byType(MaterialApp)));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  }

  testWidgets('login', (t) => shot(t, const LoginPage(), '01_login'));
  testWidgets('onboarding', (t) => shot(t, const OnboardingPage(), '02_onboarding'));
  testWidgets('home', (t) => shot(t, const Shell(), '03_home'));
  testWidgets('appointments', (t) async {
    await shot(t, const Shell(), '04_appointments', after: () async {
      await t.tap(appIcon(Hi.calendar).last);
      await t.pump(const Duration(milliseconds: 400));
    });
  });
  testWidgets('appointments week', (t) async {
    await shot(t, const Shell(), '05_week', after: () async {
      await t.tap(appIcon(Hi.calendar).last);
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.text('هفتگی'));
      await t.pump(const Duration(milliseconds: 400));
    });
  });
  testWidgets('appointments month', (t) async {
    await shot(t, const Shell(), '06_month', after: () async {
      await t.tap(appIcon(Hi.calendar).last);
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.text('ماهانه'));
      await t.pump(const Duration(milliseconds: 400));
    });
  });
  testWidgets('customers', (t) async {
    await shot(t, const Shell(), '07_customers', after: () async {
      await t.tap(appIcon(Hi.users).last);
      await t.pump(const Duration(milliseconds: 400));
    });
  });
  testWidgets('manage', (t) async {
    await shot(t, const Shell(), '08_manage', after: () async {
      await t.tap(appIcon(Hi.grid).last);
      await t.pump(const Duration(milliseconds: 400));
    });
  });
  testWidgets('appointment form', (t) => shot(t, const AppointmentFormPage(), '09_appt_form'));
  testWidgets('conflict', (t) => shot(
      t,
      ConflictPage(
        date: DateTime.now(),
        start: 645,
        duration: 60,
        conflicts: [AppStore.i.appts[1]],
      ),
      '10_conflict'));
  testWidgets('customer profile', (t) => shot(t, const CustomerProfilePage(customerId: 'c1'), '11_customer_profile'));
  testWidgets('services', (t) => shot(t, const ServicesPage(), '12_services'));
  testWidgets('service form', (t) => shot(t, const ServiceFormPage(service: null), '13_service_form'));
  testWidgets('finance', (t) => shot(t, const FinancePage(), '14_finance'));
  testWidgets('gallery', (t) => shot(t, const GalleryPage(), '15_gallery'));
  testWidgets('reminders', (t) => shot(t, const RemindersPage(), '16_reminders'));
  testWidgets('settings', (t) => shot(t, const SettingsPage(), '17_settings'));
  testWidgets('about', (t) => shot(t, const AboutPage(), '18_about'));
  testWidgets('splash', (t) async {
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(wrap(const SplashPage()));
    await t.pump(const Duration(milliseconds: 1500));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/00_splash.png'));
    await t.pump(const Duration(seconds: 5));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(Shell), findsOneWidget);
  });
  testWidgets('quick add sheet', (t) async {
    await shot(t, const Shell(), '21_quick_add', after: () async {
      await t.tap(appIcon(Hi.add).last);
      await t.pump(const Duration(milliseconds: 500));
    });
  });
  testWidgets('time picker sheet', (t) async {
    await shot(t, const AppointmentFormPage(), '22_time_picker', after: () async {
      await t.tap(find.text('ساعت شروع'));
      await t.pump(const Duration(milliseconds: 500));
    });
  });
  testWidgets('customer picker sheet', (t) async {
    await shot(t, const AppointmentFormPage(), '23_customer_picker', after: () async {
      await t.tap(find.text('مشتری'));
      await t.pump(const Duration(milliseconds: 500));
    });
  });
  testWidgets('date picker sheet', (t) async {
    await shot(t, const AppointmentFormPage(), '24_date_picker', after: () async {
      await t.tap(find.text('تاریخ شمسی'));
      await t.pump(const Duration(milliseconds: 500));
    });
  });
  testWidgets('customers page direct', (t) => shot(t, const CustomersPage(), '19_customers_direct'));
  testWidgets('manage page direct', (t) => shot(t, const ManagePage(), '20_manage_direct'));

  testWidgets('tutorial overlay', (t) async {
    AppStore.i.tutorialSeen = false;
    addTearDown(() => AppStore.i.tutorialSeen = true);
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(wrap(const Shell()));
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 120));
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 600));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/25_tutorial.png'));
    await t.tap(find.text('ادامه'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/26_tutorial_step2.png'));
    await t.tap(find.text('رد کردن'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('ادامه'), findsNothing);
  });

  testWidgets('alarm editor sheet', (t) async {
    final s = AppStore.i;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final a = Appt(
      id: 'tmp_alarm',
      customerId: 'c1',
      customerName: 'نگار احمدی',
      serviceId: 'sv1',
      serviceName: 'رنگ و مش',
      day: dayKey(tomorrow),
      start: 600,
      duration: 60,
      price: 1850000,
      reminderMin: 30,
    );
    s.appts.add(a);
    addTearDown(() => s.appts.removeWhere((e) => e.id == 'tmp_alarm'));
    await shot(t, const RemindersPage(), '27_alarm_editor', after: () async {
      await t.tap(find.byWidgetPredicate((w) => w is StatusPill && w.icon == Hi.edit).first);
      await t.pump(const Duration(milliseconds: 500));
    });
  });
}
