import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/reports/data/services/location_service.dart';
import 'package:mobile/features/reports/domain/report_messages.dart';
import 'package:mobile/features/reports/domain/report_rules.dart';
import 'package:mobile/features/reports/presentation/widgets/report_media_url.dart';

void main() {
  group('ReportRules', () {
    test('isInIndonesia', () {
      expect(ReportRules.isInIndonesia(-6.3, 107.3), isTrue);
      expect(ReportRules.isInIndonesia(40, 107), isFalse);
      expect(ReportRules.isInIndonesia(-11, 95), isTrue);
      expect(ReportRules.isInIndonesia(6, 141), isTrue);
      expect(ReportRules.isInIndonesia(7, 107), isFalse);
    });

    test('validateDescription', () {
      expect(
        ReportRules.validateDescription(''),
        ReportMessages.descriptionMin,
      );
      expect(
        ReportRules.validateDescription('123456789'),
        ReportMessages.descriptionMin,
      );
      expect(ReportRules.validateDescription('   abcdefghij   '), isNull);
      expect(
        ReportRules.validateDescription('a' * 501),
        ReportMessages.descriptionMax,
      );
    });

    test('isAllowedPhotoName', () {
      expect(ReportRules.isAllowedPhotoName('a.JPG'), isTrue);
      expect(ReportRules.isAllowedPhotoName('a.heic'), isFalse);
    });
  });

  group('LocationService.formatPlacemarkParts', () {
    test('menghapus Plus Code dan duplikasi segmen alamat', () {
      final formatted = LocationService.formatPlacemarkParts([
        'M8VQ+V2M, Pasirjengkol, Majalaya, Karawang, West Java 41371, Indonesia',
        'Pasirjengkol',
        'Majalaya',
        'Karawang',
        'West Java',
      ]);

      expect(
        formatted,
        'Pasirjengkol, Majalaya, Karawang, West Java 41371, Indonesia',
      );
    });

    test('tetap mempertahankan nama jalan resmi', () {
      final formatted = LocationService.formatPlacemarkParts([
        'Jl. Ahmad Yani No. 12',
        'Karawang Barat',
        'Karawang',
      ]);

      expect(formatted, 'Jl. Ahmad Yani No. 12, Karawang Barat, Karawang');
    });
  });

  group('resolveReportMediaUrl', () {
    test('membiarkan URL publik tetap utuh', () {
      expect(
        resolveReportMediaUrl('https://example.com/storage/a.jpg'),
        'https://example.com/storage/a.jpg',
      );
    });

    test('menyesuaikan host dan port lokal ke baseUrl', () {
      expect(
        resolveReportMediaUrl('http://localhost/storage/reports/1/foto.jpg'),
        'http://10.0.2.2:8000/storage/reports/1/foto.jpg',
      );
      expect(
        resolveReportMediaUrl('http://10.0.2.2/storage/reports/1/foto.jpg'),
        'http://10.0.2.2:8000/storage/reports/1/foto.jpg',
      );
      expect(
        resolveReportMediaUrl('http://192.168.1.25/storage/reports/1/foto.jpg'),
        'http://10.0.2.2:8000/storage/reports/1/foto.jpg',
      );
      expect(
        resolveReportMediaUrl('/storage/reports/1/foto.jpg'),
        'http://10.0.2.2:8000/storage/reports/1/foto.jpg',
      );
    });
  });
}
