// Website screenshots of TolongLah (the App's own widgets, fake data, no network).
// This file lives in the website repo. capture.ps1 copies it into a clean export of TolongLah-Flutter
// (git archive, the App repo itself is never touched) and runs:
//   $env:WEB_SCREENS='1'; flutter test test/website_screens_test.dart
// Output: apk/screens/website/<screen>-<lang>.png, 780 × 1688 (390 × 844 at 2×), light theme.
//
// Rules from docs/DESIGN-BRIEF-tolonglah.md: no real people, no photos of people, no star ratings or
// review counts (every pro is "new", the workbench shows 0 and —).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Session, User;
import 'package:tolonglah/app/settings.dart';
import 'package:tolonglah/app/theme.dart';
import 'package:tolonglah/core/auth.dart';
import 'package:tolonglah/data/account.dart';
import 'package:tolonglah/data/api.dart';
import 'package:tolonglah/data/avatar.dart';
import 'package:tolonglah/data/catalog.dart';
import 'package:tolonglah/data/content.dart';
import 'package:tolonglah/data/locations.dart';
import 'package:tolonglah/data/names.dart';
import 'package:tolonglah/features/catalog/catalog_page.dart';
import 'package:tolonglah/features/chat/chat_providers.dart';
import 'package:tolonglah/features/chat/chat_room_page.dart';
import 'package:tolonglah/features/home/home_page.dart';
import 'package:tolonglah/features/home/home_providers.dart';
import 'package:tolonglah/features/notifications/notifications_page.dart';
import 'package:tolonglah/features/seller/seller_page.dart';
import 'package:tolonglah/features/video/video_page.dart' show sellerServicesProvider;
import 'package:tolonglah/features/workbench/service_areas.dart';
import 'package:tolonglah/features/workbench/wb_shop.dart';
import 'package:tolonglah/features/workbench/workbench_shell.dart';
import 'package:tolonglah/l10n/app_localizations.dart';
import 'package:tolonglah/shared/widgets/widgets.dart';

final _on = Platform.environment['WEB_SCREENS'] == '1';

const buyerId = '11111111-1111-4111-8111-111111111111';
const sellerId = '22222222-2222-4222-8222-222222222222';
const area = 'LOC|MY|SGR|SGR-PJ|SGR-PJ-PETALING-JAYA';
const district = 'LOC|MY|SGR|SGR-PJ';
const aircondGeneral = 'svc-13t2tu3';
const aircondChemical = 'svc-1e9m413';
const aircondGas = 'svc-14ds7ad';
const shop = 'Sejuk Aircond PJ';

/// Text that changes with the language (what a user in that language would type).
const _text = <String, Map<String, String>>{
  'en': {
    'search': 'aircond',
    'svcGeneral': 'Aircond general service',
    'svcChemical': 'Aircond chemical wash',
    'svcGas': 'Aircond gas top-up',
    'svcInstall': 'Aircond installation',
    'svcRepair': 'Aircond repair & leak check',
    'intro': 'Aircond servicing, chemical wash and gas top-up for homes and shops around Petaling Jaya. Wall-mounted and cassette units.',
    'm1': 'Hi, can you service 2 wall units in Petaling Jaya this Saturday?',
    'm2': 'Yes, Saturday 10am is free. General service is RM 80 per unit.',
    'm3': 'OK. One unit is leaking water a bit, can you check it too?',
    'm4': 'Sure, I will check the drain pipe at the same time. You can book through the shop page.',
    'address': 'No. 18, Jalan SS 2/24, Petaling Jaya',
    'note': '2 wall units, master bedroom one is leaking.',
    'buyer1': 'Mei Ling',
    'buyer2': 'Aiman',
    'buyer3': 'Kumar',
  },
  'ms': {
    'search': 'aircond',
    'svcGeneral': 'Servis am aircond',
    'svcChemical': 'Cucian kimia aircond',
    'svcGas': 'Tambah gas aircond',
    'svcInstall': 'Pasang aircond',
    'svcRepair': 'Baiki aircond & bocor air',
    'intro': 'Servis aircond, cucian kimia dan tambah gas untuk rumah dan kedai sekitar Petaling Jaya. Unit dinding dan kaset.',
    'm1': 'Salam, boleh servis 2 unit aircond dinding di Petaling Jaya hari Sabtu ini?',
    'm2': 'Boleh, Sabtu pukul 10 pagi kosong. Servis am RM 80 seunit.',
    'm3': 'OK. Satu unit ada bocor air sikit, boleh tengok sekali?',
    'm4': 'Boleh, saya periksa paip salir sekali. Boleh tempah melalui halaman kedai.',
    'address': 'No. 18, Jalan SS 2/24, Petaling Jaya',
    'note': '2 unit dinding, yang di bilik utama bocor air.',
    'buyer1': 'Mei Ling',
    'buyer2': 'Aiman',
    'buyer3': 'Kumar',
  },
  'zh': {
    'search': '冷气',
    'svcGeneral': '冷气一般清洗',
    'svcChemical': '冷气化学清洗',
    'svcGas': '冷气加冷气（gas）',
    'svcInstall': '冷气安装',
    'svcRepair': '冷气维修、漏水检查',
    'intro': '八打灵再也一带住家和店面的冷气清洗、化学清洗、加冷气。壁挂式和嵌入式都可以。',
    'm1': '你好，这个星期六可以来八打灵再也洗 2 台壁挂冷气吗？',
    'm2': '可以，星期六早上 10 点有空。一般清洗一台 RM 80。',
    'm3': '好的。有一台有点漏水，可以顺便看看吗？',
    'm4': '没问题，我会顺便检查排水管。可以在店铺页直接下单。',
    'address': 'No. 18, Jalan SS 2/24, Petaling Jaya',
    'note': '2 台壁挂冷气，主人房那台漏水。',
    'buyer1': 'Mei Ling',
    'buyer2': 'Aiman',
    'buyer3': 'Kumar',
  },
};

Future<void> _fonts() async {
  for (final (family, files) in [
    ('Inter', ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold', 'Black'].map((w) => 'assets/fonts/Inter-$w.ttf')),
    ('NotoSansSC', ['assets/fonts/NotoSansSC-Regular.otf', 'assets/fonts/NotoSansSC-Bold.otf']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await loader.load();
  }
}

Session _session(String id) => Session(
      accessToken: 'test',
      tokenType: 'bearer',
      user: User(id: id, appMetadata: const {}, userMetadata: const {}, aud: 'authenticated', createdAt: '2026-12-01T00:00:00Z'),
    );

final _shot = GlobalKey();
const _statusBar = 28.0;

/// A plain Android status bar (time, signal, battery) so the screen sits naturally in the phone frame.
class _StatusBar extends StatelessWidget {
  const _StatusBar();
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget bar(double h) => Container(width: 3, height: h, margin: const EdgeInsets.only(left: 2), color: c.text);
    return Material(
      color: c.bg,
      child: Container(
      height: _statusBar,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(children: [
        Text('9:41', style: TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600, color: c.text)),
        const Spacer(),
        Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [bar(4), bar(6), bar(8), bar(10)]),
        const SizedBox(width: 8),
        Container(
          width: 22, height: 11,
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(border: Border.all(color: c.text, width: 1.2), borderRadius: BorderRadius.circular(3)),
          child: FractionallySizedBox(widthFactor: .8, alignment: Alignment.centerLeft, child: ColoredBox(color: c.text)),
        ),
      ]),
    ));
  }
}

// Read once from the export's assets: an async asset load can finish after pumpAndSettle.
late final Locations _locations;
late final Catalog _catalog;

Future<void> _pump(WidgetTester tester, String lang, Widget home, List<Override> overrides, {bool settle = true}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(780, 1688); // 390 × 844
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({ServiceAreaNotifier.key: area, 'chat.quick.null.conv-1': true});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      locationsProvider.overrideWith((ref) async => _locations),
      catalogProvider.overrideWith((ref) async => _catalog),
      notificationsProvider.overrideWith((ref) async => const []),
      supportUnreadProvider.overrideWith((ref) async => 0),
      announcementProvider.overrideWith((ref) async => null),
      ...overrides,
    ],
    child: RepaintBoundary(
      key: _shot,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(lang),
        theme: buildTheme(Brightness.light),
        supportedLocales: L.supportedLocales,
        localizationsDelegates: const [...L.localizationsDelegates, ...GlobalMaterialLocalizations.delegates],
        // The status bar takes the top of the screen; the pages see it as the system padding.
        builder: (context, child) => Column(children: [
          const _StatusBar(),
          Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: child!)),
        ]),
        home: home,
      ),
    ),
  ));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

Future<void> _save(WidgetTester tester, String name) async {
  expect(tester.takeException(), isNull);
  await tester.runAsync(() async {
    final boundary = _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('apk/screens/website/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

DateTime _at(int days, int hour, [int minute = 0]) {
  final n = DateTime.now().add(Duration(days: days));
  return DateTime(n.year, n.month, n.day, hour, minute);
}

void main() {
  setUpAll(() async {
    if (!_on) return;
    await _fonts();
    _locations = Locations.parse(File('assets/data/locations.json').readAsStringSync());
    _catalog = Catalog.parse(File('assets/data/catalog.json').readAsStringSync());
  });

  for (final lang in ['en', 'ms', 'zh']) {
    final t = _text[lang]!;

    // Every pro is new: no ratings, no review counts.
    final pros = [
      ProCard(id: sellerId, name: shop, categoryId: aircondGeneral, areaCode: area, minPriceCents: 8000, categories: const [aircondGeneral, aircondChemical, aircondGas]),
      ProCard(id: 'p2', name: 'Kemas Plumbing & Elektrik', categoryId: 'svc-1x8yegv', areaCode: 'LOC|MY|SGR|SGR-PJ|SGR-PJ-SUBANG-JAYA', minPriceCents: 6000, categories: const ['svc-1x8yegv']),
      ProCard(id: 'p3', name: 'Bersih Home Cleaning', categoryId: 'svc-y0gy4m', areaCode: 'LOC|MY|SGR|SGR-PJ|SGR-PJ-DAMANSARA', minPriceCents: 12000, categories: const ['svc-y0gy4m']),
      ProCard(id: 'p4', name: 'Puchong PC & Phone Care', categoryId: 'svc-127tgzt', areaCode: 'LOC|MY|SGR|SGR-PJ|SGR-PJ-PUCHONG', minPriceCents: 5000, categories: const ['svc-127tgzt']),
    ];
    final aircondPros = [
      pros[0],
      ProCard(id: 'p5', name: 'Dingin Cool Services', categoryId: aircondGeneral, areaCode: 'LOC|MY|SGR|SGR-PJ|SGR-PJ-SHAH-ALAM', minPriceCents: 7000, categories: const [aircondGeneral]),
      ProCard(id: 'p6', name: 'AirPro Home Solutions', categoryId: aircondGeneral, areaCode: 'LOC|MY|SGR|SGR-PJ|SGR-PJ-SUBANG-JAYA', minPriceCents: 9000, categories: const [aircondGeneral]),
      ProCard(id: 'p7', name: 'Kipas & Aircond Damansara', categoryId: aircondGeneral, areaCode: 'LOC|MY|SGR|SGR-PJ|SGR-PJ-DAMANSARA', minPriceCents: 8500, categories: const [aircondGeneral]),
    ];
    final services = <Json>[
      {'id': 'sv-1', 'title': t['svcGeneral'], 'category_id': aircondGeneral, 'price_cents': 8000, 'currency': 'MYR'},
      {'id': 'sv-2', 'title': t['svcChemical'], 'category_id': aircondChemical, 'price_cents': 15000, 'currency': 'MYR'},
      {'id': 'sv-3', 'title': t['svcGas'], 'category_id': aircondGas, 'price_cents': null, 'currency': 'MYR'},
      {'id': 'sv-4', 'title': t['svcInstall'], 'category_id': 'svc-f6g5cx', 'price_cents': 25000, 'currency': 'MYR'},
      {'id': 'sv-5', 'title': t['svcRepair'], 'category_id': 'svc-s9ddr5', 'price_cents': null, 'currency': 'MYR'},
    ];
    final shopInfo = SellerInfo(
      id: sellerId,
      name: shop,
      verified: true,
      store: {'store_name': shop, 'introduction': t['intro'], 'service_area_ids': [district]},
    );
    final shopOverrides = <Override>[
      sellerInfoProvider(sellerId).overrideWith((ref) async => shopInfo),
      sellerServicesProvider(sellerId).overrideWith((ref) async => services),
      sellerAreasProvider(sellerId).overrideWith((ref) async => const [district]),
      sellerPublicStateProvider(sellerId).overrideWith((ref) async => 'active'),
      publicProfileProvider(sellerId).overrideWith((ref) async => {'is_verified_seller': true}),
      savedProvider.overrideWith(_NoSaved.new),
    ];
    final signedInBuyer = <Override>[
      sessionProvider.overrideWithValue(_session(buyerId)),
      userIdProvider.overrideWithValue(buyerId),
      buyerOrdersProvider.overrideWith((ref) async => const []),
      conversationsProvider.overrideWith((ref) async => const []),
    ];

    testWidgets('home $lang', skip: !_on, (tester) async {
      await _pump(
        tester,
        lang,
        Scaffold(body: const HomePage(), bottomNavigationBar: AppBottomNav(index: 0, onTap: (_) {})),
        [homeProsProvider.overrideWith((ref) async => pros)],
      );
      await _save(tester, 'home-$lang');
    });

    testWidgets('search results $lang', skip: !_on, (tester) async {
      await _pump(tester, lang, CatalogPage(query: t['search']), [
        homeProsProvider.overrideWith((ref) async => pros),
        prosProvider((area: area, category: aircondGeneral)).overrideWith((ref) async => aircondPros),
      ], settle: false); // the search field's cursor keeps blinking
      // Tap the first matching service: the sheet lists the verified pros for it in the chosen area.
      await tester.tap(find.byType(ListRow).first);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await _save(tester, 'search-$lang');
    });

    testWidgets('shop page $lang', skip: !_on, (tester) async {
      await _pump(tester, lang, const SellerPage(id: sellerId), shopOverrides);
      await _save(tester, 'shop-$lang');
    });

    testWidgets('chat with the safety reminder $lang', skip: !_on, (tester) async {
      String iso(int h, int m) => _at(0, h, m).toUtc().toIso8601String();
      await _pump(tester, lang, const ChatRoomPage(id: 'conv-1'), [
        ...shopOverrides,
        safetyNoticeProvider.overrideWithValue(const AsyncData(null)),
        conversationsProvider.overrideWith((ref) async => [
              {'conversation_id': 'conv-1', 'other_id': sellerId, 'other_name': shop, 'other_is_seller': true, 'my_role': 'buyer', 'unread': 0},
            ]),
        // The room's owner is the signed-in Supabase user (none in tests), so null marks my own messages.
        chatMessagesProvider.overrideWithValue((_) async => [
              {'id': 'm1', 'kind': 'text', 'body': t['m1'], 'sender_id': null, 'created_at': iso(9, 12)},
              {'id': 'm2', 'kind': 'text', 'body': t['m2'], 'sender_id': sellerId, 'created_at': iso(9, 20)},
              {'id': 'm3', 'kind': 'text', 'body': t['m3'], 'sender_id': null, 'created_at': iso(9, 22)},
              {'id': 'm4', 'kind': 'text', 'body': t['m4'], 'sender_id': sellerId, 'created_at': iso(9, 25)},
            ]),
      ]);
      // Open the safety reminder so its text shows.
      final l = L.of(tester.element(find.byType(Scaffold).first));
      await tester.tap(find.text(l.chatSafety));
      await tester.pumpAndSettle();
      await _save(tester, 'chat-$lang');
      // Leave the page so its 6-second refresh timer is cancelled.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('booking $lang', skip: !_on, (tester) async {
      await _pump(tester, lang, const SellerPage(id: sellerId), [...shopOverrides, ...signedInBuyer]);
      final l = L.of(tester.element(find.byType(Scaffold).first));
      await _tap(tester, find.widgetWithText(PrimaryButton, l.book).first);
      final fields = find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField));
      await tester.enterText(fields.at(0), t['address']!);
      await tester.enterText(fields.at(1), t['note']!);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await _save(tester, 'booking-$lang');
    });

    testWidgets('seller workbench $lang', skip: !_on, (tester) async {
      final t0 = _at(0, 15);
      final orders = <Json>[
        {'id': 'o1', 'status': 'requested', 'service_title': t['svcGeneral'], 'buyer_name': t['buyer1'], 'scheduled_at': _at(2, 10).toIso8601String()},
        {'id': 'o2', 'status': 'requested', 'service_title': t['svcChemical'], 'buyer_name': t['buyer2'], 'scheduled_at': _at(3, 14).toIso8601String()},
        {'id': 'o3', 'status': 'accepted', 'service_title': t['svcGeneral'], 'buyer_name': t['buyer3'], 'scheduled_at': t0.toIso8601String()},
      ];
      await _pump(tester, lang, const WorkbenchPage(), [
        ...shopOverrides,
        sessionProvider.overrideWithValue(_session(sellerId)),
        userIdProvider.overrideWithValue(sellerId),
        sellerStateProvider.overrideWith((ref) async => SellerState(
              application: const {'status': 'approved'},
              membership: {
                'status': 'trial',
                'starts_at': _at(-6, 0).toIso8601String(),
                'ends_at': _at(24, 23, 59).toIso8601String(),
              },
            )),
        sellerOrdersProvider.overrideWith((ref) async => orders),
        myProfileProvider.overrideWith((ref) async => {'display_name': shop, 'service_areas': [district]}),
        myStoreRowProvider.overrideWith((ref) async => {'store_name': shop}),
        myStoreProvider.overrideWith((ref) async => {'store_name': shop, 'introduction': t['intro']}),
        myServicesProvider.overrideWith((ref) async => services),
        myPortfolioProvider('video').overrideWith((ref) async => const []),
        myPortfolioProvider('post').overrideWith((ref) async => const []),
        // A new seller: nothing completed yet, no reviews.
        workbenchProvider.overrideWith((ref) async => {'metrics': {'amount_cents': 0, 'confirmed_count': 0}, 'reviews': const []}),
      ]);
      await _save(tester, 'workbench-$lang');
    });
  }
}

class _NoSaved extends SavedNotifier {
  @override
  Future<Set<String>> build() async => {};
}
