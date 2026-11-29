import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/app/theme/warga_colors.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/auth/domain/entities/auth_user.dart';
import 'package:mobile/features/profile/presentation/pages/profile_page.dart';

class ProfileTestApiClient extends ApiClient {
  ProfileTestApiClient() : super(TokenStorage());

  String? requestedPath;
  Map<String, dynamic>? requestedBody;

  @override
  Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    requestedPath = path;
    requestedBody = body;
    return {
      'success': true,
      'data': {
        'id': 'user-1',
        'email': body['email'],
        'profile': {
          'full_name': body['full_name'],
          'phone': body['phone'],
          'role': 'warga',
        },
      },
    };
  }
}

const testUser = AuthUser(
  id: 'user-1',
  email: 'warga@example.com',
  fullName: 'Nama Lama',
  phone: '081234567890',
  role: 'warga',
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('saves edited profile through API and refreshes displayed data', (
    tester,
  ) async {
    final apiClient = ProfileTestApiClient();
    AuthUser? persistedUser;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfilePage(
            user: testUser,
            apiClient: apiClient,
            onProfileUpdated: (user) => persistedUser = user,
            onLogout: () async {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Nama Baru');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'baru@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '081234567891');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(apiClient.requestedPath, 'profile');
    expect(apiClient.requestedBody, {
      'full_name': 'Nama Baru',
      'email': 'baru@example.com',
      'phone': '081234567891',
    });
    expect(persistedUser?.fullName, 'Nama Baru');
    expect(persistedUser?.email, 'baru@example.com');
    expect(find.text('Nama Baru'), findsWidgets);
    expect(find.text('baru@example.com'), findsOneWidget);
    expect(find.text('081234567891'), findsOneWidget);
  });

  testWidgets('shows admin role in red', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfilePage(
            user: const AuthUser(
              id: 'user-1',
              email: 'warga@example.com',
              fullName: 'Nama Lama',
              phone: '081234567890',
              role: 'admin',
            ),
            apiClient: ProfileTestApiClient(),
            onProfileUpdated: (_) {},
            onLogout: () async {},
          ),
        ),
      ),
    );

    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('Warga'), findsNothing);
    final badge = tester.widget<Container>(
      find.byKey(const ValueKey('profile-role-badge')),
    );
    final decoration = badge.decoration! as BoxDecoration;
    expect(decoration.color, WargaColors.statusRejectedBg);
    final label = tester.widget<Text>(find.text('Admin'));
    expect(label.style!.color, WargaColors.statusRejectedFg);
  });
}
