import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile/app/app.dart';
import 'package:mobile/core/errors/network_exception.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/auth/domain/entities/auth_user.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/providers/auth_controller.dart';
import 'package:mobile/features/reports/data/services/image_service.dart';
import 'package:mobile/features/reports/data/services/location_service.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_draft.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/repositories/report_draft_repository.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/presentation/pages/warga_shell_page.dart';
import 'package:mobile/features/reports/reports_dependencies.dart';

class FlowReportRepository implements ReportRepository {
  Object? submitError;
  List<Report> reports = [];
  Report? created;

  @override
  Future<List<ReportCategory>> getCategories() async => const [
    ReportCategory(id: '1', name: 'Jalan Berlubang'),
    ReportCategory(id: '2', name: 'Lampu Jalan Mati'),
  ];

  @override
  Future<PagedReports> getReports({ReportStatus? status, int page = 1}) async {
    final filtered = status == null
        ? reports
        : reports.where((report) => report.status == status).toList();
    return PagedReports(
      items: filtered,
      currentPage: page,
      lastPage: 1,
      total: filtered.length,
    );
  }

  @override
  Future<Report> getReportDetail(String id) async =>
      reports.firstWhere((report) => report.id == id);

  @override
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) async {
    if (submitError != null) throw submitError!;
    created = Report(
      id: 'created',
      description: input.description,
      address: input.address,
      latitude: input.latitude,
      longitude: input.longitude,
      status: ReportStatus.menungguVerifikasi,
      category: const ReportCategory(id: '1', name: 'Jalan Berlubang'),
      createdAt: DateTime(2026, 11, 23),
      updatedAt: DateTime(2026, 11, 23),
      photosCount: input.photoPaths.length,
      statusHistory: [
        StatusHistoryEntry(
          id: 'h',
          oldStatus: null,
          newStatus: ReportStatus.menungguVerifikasi,
          createdAt: DateTime(2026, 11, 23),
        ),
      ],
    );
    return created!;
  }
}

class FlowDraftRepository implements ReportDraftRepository {
  ReportDraft? draft;
  bool clearCalled = false;
  bool saveCalled = false;
  ReportDraft? saved;

  @override
  Future<ReportDraft?> load() async => draft;
  @override
  Future<void> save(ReportDraft draft) async {
    saveCalled = true;
    saved = draft;
  }

  @override
  Future<void> clear({bool deletePhotoFiles = true}) async {
    clearCalled = true;
  }
}

class FlowImageService extends ImageService {}

class FlowLocationService implements LocationService {
  @override
  Future<LocationPermissionState> checkPermission() async =>
      LocationPermissionState.granted;
  @override
  Future<LocationPermissionState> requestPermission() async =>
      LocationPermissionState.granted;
  @override
  Future<LocationFix?> getCurrentPosition() async =>
      const LocationFix(latitude: -6.31, longitude: 107.31);
  @override
  Future<String?> reverseGeocode(double lat, double lng) async => 'Alamat';
  @override
  Future<void> openAppSettings() async {}
  @override
  Future<void> openLocationSettings() async {}
}

class FakeAuthRepository implements AuthRepository {
  AuthUser? user;
  @override
  Future<AuthUser> login({
    required String identifier,
    required String password,
  }) async => user!;
  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmation,
  }) async => user!;
  @override
  Future<AuthUser> googleLogin({
    required String idToken,
    String? phone,
    bool termsAccepted = false,
    bool privacyAccepted = false,
  }) async {
    return user!;
  }

  @override
  Future<void> forgotPassword(String email) async {}
  @override
  Future<AuthUser> restoreSession() async => user!;
  @override
  Future<void> logout() async {}
  @override
  Future<void> clearSession() async {}
  @override
  Future<bool> hasToken() async => false;
}

Report flowReport({ReportStatus status = ReportStatus.menungguVerifikasi}) {
  return Report(
    id: 'existing',
    description: 'Lubang jalan',
    address: 'Jl. Ahmad Yani',
    latitude: -6.31,
    longitude: 107.31,
    status: status,
    category: const ReportCategory(id: '1', name: 'Jalan Berlubang'),
    createdAt: DateTime(2026, 11, 20),
    updatedAt: DateTime(2026, 11, 23),
    photosCount: 1,
  );
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID');
  });

  testWidgets('alur daftar, filter, detail, dan profil', (tester) async {
    final reports = FlowReportRepository()
      ..reports = [flowReport(), flowReport(status: ReportStatus.selesai)];
    final drafts = FlowDraftRepository();
    final deps = ReportsDependencies.visibleForTesting(
      reports: reports,
      drafts: drafts,
      location: FlowLocationService(),
      images: FlowImageService(),
    );
    final auth = AuthController(FakeAuthRepository());
    auth.currentUser = const AuthUser(
      id: 'u1',
      email: 'warga@example.com',
      fullName: 'Warga',
      phone: '08777',
      role: 'warga',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: WargaShellPage(
          deps: deps,
          authController: auth,
          user: auth.currentUser!,
          apiClient: ApiClient(TokenStorage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Laporan Saya'), findsWidgets);
    expect(find.text('Jalan Berlubang'), findsWidgets);

    await tester.tap(find.text('Selesai').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jalan Berlubang').last);
    await tester.pumpAndSettle();
    expect(find.text('Detail Laporan'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil').first);
    await tester.pumpAndSettle();
    expect(find.text('Nama Lengkap'), findsOneWidget);
    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Nama Pengguna'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('draft lengkap kirim sukses dan lihat detail', (tester) async {
    final reports = FlowReportRepository();
    final drafts = FlowDraftRepository()
      ..draft = ReportDraft(
        categoryId: '1',
        categoryName: 'Jalan Berlubang',
        photoPaths: ['/tmp/a.jpg'],
        latitude: -6.31,
        longitude: 107.31,
        address: 'Jl. Ahmad Yani',
        description: 'Lubang jalan berbahaya',
        updatedAt: DateTime(2026, 11, 23),
      );
    final deps = ReportsDependencies.visibleForTesting(
      reports: reports,
      drafts: drafts,
      location: FlowLocationService(),
      images: FlowImageService(),
    );
    final auth = AuthController(FakeAuthRepository());
    auth.currentUser = const AuthUser(
      id: 'u1',
      email: 'warga@example.com',
      fullName: 'Warga',
      phone: '08777',
      role: 'warga',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: WargaShellPage(
          deps: deps,
          authController: auth,
          user: auth.currentUser!,
          apiClient: ApiClient(TokenStorage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Laporan').first);
    await tester.pumpAndSettle();
    expect(find.text('Ceritakan kerusakannya'), findsOneWidget);
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Periksa Laporanmu'), findsOneWidget);
    await tester.tap(find.text('Kirim Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan Terkirim!'), findsOneWidget);
    await tester.tap(find.text('Lihat Detail Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Laporan'), findsOneWidget);
    expect(find.text('Menunggu Verifikasi'), findsWidgets);
  });

  testWidgets('tanpa internet dan batal', (tester) async {
    final reports = FlowReportRepository()
      ..submitError = const NetworkException();
    final drafts = FlowDraftRepository()
      ..draft = ReportDraft(
        categoryId: '1',
        categoryName: 'Jalan Berlubang',
        photoPaths: ['/tmp/a.jpg'],
        latitude: -6.31,
        longitude: 107.31,
        address: 'Jl. Ahmad Yani',
        description: 'Lubang jalan berbahaya',
        updatedAt: DateTime(2026, 11, 23),
      );
    final deps = ReportsDependencies.visibleForTesting(
      reports: reports,
      drafts: drafts,
      location: FlowLocationService(),
      images: FlowImageService(),
    );
    final auth = AuthController(FakeAuthRepository());
    auth.currentUser = const AuthUser(
      id: 'u1',
      email: 'warga@example.com',
      fullName: 'Warga',
      phone: '08777',
      role: 'warga',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: WargaShellPage(
          deps: deps,
          authController: auth,
          user: auth.currentUser!,
          apiClient: ApiClient(TokenStorage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Laporan').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim Laporan'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Tidak ada koneksi internet. Isianmu tersimpan di perangkat dan tidak akan hilang',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan Saya'), findsWidgets);
    expect(drafts.saveCalled, isTrue);
  });

  testWidgets('batal dengan isian menghapus draft', (tester) async {
    final reports = FlowReportRepository();
    final drafts = FlowDraftRepository();
    final deps = ReportsDependencies.visibleForTesting(
      reports: reports,
      drafts: drafts,
      location: FlowLocationService(),
      images: FlowImageService(),
    );
    final auth = AuthController(FakeAuthRepository());
    auth.currentUser = const AuthUser(
      id: 'u1',
      email: 'warga@example.com',
      fullName: 'Warga',
      phone: '08777',
      role: 'warga',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: WargaShellPage(
          deps: deps,
          authController: auth,
          user: auth.currentUser!,
          apiClient: ApiClient(TokenStorage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Laporan').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jalan Berlubang'));
    await tester.pump();
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Batalkan laporan?'), findsOneWidget);
    await tester.tap(find.text('Batalkan'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan Saya'), findsWidgets);
    expect(drafts.clearCalled, isTrue);
  });

  testWidgets('LaporFasApp role routing', (tester) async {
    final authRepo = FakeAuthRepository();
    final auth = AuthController(authRepo);
    final api = ApiClient(TokenStorage());

    auth.currentUser = null;
    await tester.pumpWidget(LaporFasApp(controller: auth, apiClient: api));
    await tester.pumpAndSettle();
    expect(find.textContaining('Masuk').evaluate().isNotEmpty, isTrue);

    auth.currentUser = const AuthUser(
      id: 'u1',
      email: 'warga@example.com',
      fullName: 'Warga',
      phone: '08777',
      role: 'warga',
    );
    auth.notifyListeners();
    await tester.pump();
    await tester.pump();

    auth.currentUser = const AuthUser(
      id: 'u2',
      email: 'admin@example.com',
      fullName: 'Admin',
      phone: '08777',
      role: 'admin',
    );
    auth.notifyListeners();
    await tester.pump();
    expect(find.textContaining('Selamat Datang'), findsOneWidget);
  });
}
