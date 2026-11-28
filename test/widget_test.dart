import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';

void main() {
  testWidgets('Halaman menampilkan profil dan lima menu', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('2506539990'), findsOneWidget);
    expect(find.text('Enrico Oscar Harits Caloh'), findsOneWidget);
    expect(find.text('PBP A'), findsOneWidget);

    expect(find.text('Lihat Proyek'), findsOneWidget);
    expect(find.text('Tambah Proyek'), findsOneWidget);
    expect(find.text('Tambah Pengalaman'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
    expect(find.text('Lihat Pengalaman'), findsOneWidget);
  });

  testWidgets('Tambah Proyek meminta login saat belum ada sesi', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    final card = find.text('Tambah Proyek');
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('MyPortfolio'), findsOneWidget);
  });

  testWidgets('Logout memberi tahu jika belum ada sesi', (tester) async {
    await tester.pumpWidget(const MyApp());

    final card = find.text('Logout');
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pump();
    expect(find.text('Kamu belum login.'), findsOneWidget);
  });
}
