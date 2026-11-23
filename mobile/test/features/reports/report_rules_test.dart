import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/reports/domain/report_messages.dart';
import 'package:mobile/features/reports/domain/report_rules.dart';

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
}
