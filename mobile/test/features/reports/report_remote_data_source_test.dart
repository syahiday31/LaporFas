import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/errors/api_exception.dart';
import 'package:mobile/core/errors/network_exception.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/reports/data/datasources/report_remote_data_source.dart';

class FakeApiClient extends ApiClient {
  FakeApiClient() : super(TokenStorage());

  String? lastGetPath;
  Object? getError;
  Object? categoriesData = [
    {'id': 'cat-1', 'name': 'Jalan Rusak', 'description': 'Test'},
  ];

  @override
  Future<Map<String, dynamic>> get(String path) async {
    lastGetPath = path;
    if (getError is SocketException) throw getError!;
    if (getError is ApiException) throw getError!;
    if (path == 'categories') {
      return {'data': categoriesData};
    }
    return {
      'data': [],
      'meta': {'current_page': 2, 'last_page': 3, 'per_page': 20, 'total': 50},
    };
  }

  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    return {};
  }

  @override
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    required List<MapEntry<String, String>> files,
    void Function(int sent, int total)? onProgress,
  }) async {
    return {};
  }
}

void main() {
  test('fetchReports builds status and page path', () async {
    final api = FakeApiClient();
    final dataSource = ReportRemoteDataSource(api);
    await dataSource.fetchReports(status: 'selesai', page: 2);
    expect(api.lastGetPath, 'reports?status=selesai&page=2');
  });

  test('fetchCategories parses categories', () async {
    final dataSource = ReportRemoteDataSource(FakeApiClient());
    final categories = await dataSource.fetchCategories();
    expect(categories.single.name, 'Jalan Rusak');
  });

  test('fetchCategories rejects an invalid response shape', () async {
    final api = FakeApiClient()..categoriesData = null;
    final dataSource = ReportRemoteDataSource(api);
    await expectLater(dataSource.fetchCategories(), throwsFormatException);
  });

  test('SocketException becomes NetworkException', () async {
    final api = FakeApiClient()..getError = const SocketException('offline');
    final dataSource = ReportRemoteDataSource(api);
    await expectLater(
      dataSource.fetchReport('1'),
      throwsA(isA<NetworkException>()),
    );
  });

  test('ApiException remains ApiException', () async {
    final api = FakeApiClient()
      ..getError = const ApiException(
        message: 'Tidak ditemukan',
        statusCode: 404,
      );
    final dataSource = ReportRemoteDataSource(api);
    await expectLater(
      dataSource.fetchReport('1'),
      throwsA(
        isA<ApiException>().having((error) => error.statusCode, 'status', 404),
      ),
    );
  });
}
