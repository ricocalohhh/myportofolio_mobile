import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> isiKolom(WidgetTester tester, String label, String value) async {
  final field = find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Widget aplikasiUji({
  required ApiClient api,
  required Widget halaman,
  String? token,
}) {
  return MultiProvider(
    providers: [
      Provider<ApiClient>.value(value: api),
      ChangeNotifierProvider<AuthState>(
        create: (_) => AuthState(api, initialToken: token),
      ),
    ],
    child: MaterialApp(home: halaman),
  );
}

void main() {
  testWidgets('Tambah Pengalaman meminta login saat belum ada sesi', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tapVisible(tester, find.text('Tambah Pengalaman'));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ExperienceFormPage), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('MyPortfolio'), findsOneWidget);
  });

  testWidgets('Daftar pengalaman dapat dibaca tanpa token', (tester) async {
    var jumlahGet = 0;
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/experience/');
        expect(request.headers['Authorization'], isNull);
        jumlahGet++;
        return http.Response('[]', 200);
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(
      aplikasiUji(api: api, halaman: const ExperienceListScreen()),
    );
    await tester.pumpAndSettle();

    expect(jumlahGet, 1);
    expect(find.text('Belum ada pengalaman.'), findsOneWidget);
  });

  testWidgets('Form memvalidasi input, mengirim POST, lalu memuat daftar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final requests = <http.Request>[];
    final dataServer = <Map<String, dynamic>>[];

    final api = ApiClient(
      client: MockClient((request) async {
        requests.add(request);

        if (request.url.path != '/api/v1/experience/') {
          return http.Response('Endpoint tidak ditemukan', 404);
        }

        if (request.method == 'POST') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final tersimpan = <String, dynamic>{
            ...body,
            'id': '00000000-0000-4000-8000-000000000001',
            'star_count': 0,
            'is_starred': false,
            'starred_by_names': '',
          };
          dataServer.add(tersimpan);
          return http.Response(jsonEncode(tersimpan), 201);
        }

        if (request.method == 'GET') {
          return http.Response(jsonEncode(dataServer), 200);
        }

        return http.Response('Metode tidak didukung', 405);
      }),
    );
    addTearDown(api.close);

    await tester.pumpWidget(
      aplikasiUji(
        api: api,
        token: 'token-uji',
        halaman: const ExperienceFormPage(),
      ),
    );

    // Input tidak valid harus ditolak sebelum ada request ke server.
    await isiKolom(tester, 'Posisi', '   ');
    await isiKolom(tester, 'URL gambar (opsional)', 'bukan-url');
    await tapVisible(tester, find.text('Simpan'));

    expect(find.text('Posisi wajib diisi.'), findsOneWidget);
    expect(find.text('Deskripsi wajib diisi.'), findsOneWidget);
    expect(find.text('Tanggal mulai wajib diisi.'), findsOneWidget);
    expect(find.textContaining('Masukkan URL gambar'), findsOneWidget);
    expect(requests, isEmpty);

    // Lengkapi form. Tanggal selesai dan gambar boleh kosong.
    await isiKolom(tester, 'Posisi', 'Engineer Uji');
    await isiKolom(tester, 'Deskripsi', 'Merancang sistem kelistrikan');
    await isiKolom(tester, 'URL gambar (opsional)', '');
    await tapVisible(tester, find.text('Pilih tanggal').first);
    await tapVisible(tester, find.text('OK'));
    await tapVisible(tester, find.text('Simpan'));

    expect(find.text('Pengalaman tersimpan'), findsOneWidget);
    expect(requests.map((r) => r.method).toList(), ['POST']);

    final post = requests.single;
    expect(post.headers['Authorization'], 'Token token-uji');

    final body = jsonDecode(post.body) as Map<String, dynamic>;
    expect(body['title'], 'Engineer Uji');
    expect(body['description'], 'Merancang sistem kelistrikan');
    expect(body['category'], 'full-time');
    expect(DateTime.tryParse(body['started_at'] as String), isNotNull);
    expect(body['ended_at'], isNull);
    expect(body.containsKey('id'), isFalse);

    await tapVisible(tester, find.text('Lihat daftar'));

    expect(requests.map((r) => r.method).toList(), ['POST', 'GET']);
    expect(find.byType(ExperienceListScreen), findsOneWidget);
    expect(find.text('Engineer Uji'), findsOneWidget);
  });
}
