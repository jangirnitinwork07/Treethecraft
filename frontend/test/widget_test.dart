import 'package:flutter_test/flutter_test.dart';
import 'package:treethecraft/core/utils/formatters.dart';
import 'package:treethecraft/core/utils/validators.dart';
import 'package:treethecraft/data/models/painting.dart';
import 'package:treethecraft/providers/gallery_provider.dart';

void main() {
  test('formats prices in Indian rupees', () {
    expect(formatInr(25000), '₹25,000');
    expect(formatInr(125000), '₹1,25,000');
  });

  test('validates Indian phone numbers and PIN codes', () {
    expect(Validators.phone('+91 98765 43210'), isNull);
    expect(Validators.phone('12345'), isNotNull);
    expect(Validators.pincode('302001'), isNull);
    expect(Validators.pincode('012345'), isNotNull);
  });

  test('parses a painting and applies gallery filters', () {
    final p = Painting.fromJson({
      'id': 'abc',
      'title': 'Monsoon Fields',
      'category': 'watercolor',
      'dimensions': '12 x 16 inches',
      'price': 8500,
      'image_url': '/uploads/paintings/x.jpg',
      'description': '',
      'status': 'sold',
    });
    expect(p.isSold, isTrue);
    expect(GalleryFilter.watercolor.matches(p), isTrue);
    expect(GalleryFilter.available.matches(p), isFalse);
    expect(GalleryFilter.sold.matches(p), isTrue);
  });
}
