import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/network_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/create_report_input.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/report_category.dart';

class ReportRemoteDataSource {
  ReportRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<ReportCategory>> fetchCategories() async {
    return _guard(() async {
      final response = await client.get('categories');
      final data = response['data'];
      if (data is! List) {
        throw const FormatException('Format daftar kategori tidak valid.');
      }
      return data
          .whereType<Map>()
          .map(
            (item) => ReportCategory.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    });
  }

  Future<PagedReports> fetchReports({String? status, int page = 1}) async {
    return _guard(() async {
      var path = 'reports?page=$page';
      if (status != null && status.isNotEmpty) {
        path = 'reports?status=$status&page=$page';
      }
      final response = await client.get(path);
      return PagedReports.fromJson(response);
    });
  }

  Future<Report> fetchReport(String id) async {
    return _guard(() async {
      final response = await client.get('reports/$id');
      final data = response['data'];
      if (data is Map) {
        return Report.fromJson(Map<String, dynamic>.from(data));
      }
      throw const FormatException('Format detail laporan tidak valid.');
    });
  }

  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) async {
    return _guard(() async {
      final fields = <String, String>{
        'category_id': input.categoryId,
        'description': input.description,
        'latitude': input.latitude.toStringAsFixed(7),
        'longitude': input.longitude.toStringAsFixed(7),
        if (input.address != null && input.address!.trim().isNotEmpty)
          'address': input.address!.trim(),
      };
      final files = input.photoPaths
          .map((path) => MapEntry<String, String>('photos[]', path))
          .toList();
      final response = await client.postMultipart(
        'reports',
        fields: fields,
        files: files,
        onProgress: onProgress,
      );
      final data = response['data'];
      if (data is Map) {
        return Report.fromJson(Map<String, dynamic>.from(data));
      }
      throw const FormatException('Format laporan tidak valid.');
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }
  }
}
