import 'package:flutter_test/flutter_test.dart';
import 'package:practice_tracker/features/profile/data/photo_validation.dart';

void main() {
  group('photoContentType', () {
    test('is taken from the extension, in any letter case', () {
      expect(photoContentType('me.jpg'), 'image/jpeg');
      expect(photoContentType('me.JPEG'), 'image/jpeg');
      expect(photoContentType('me.png'), 'image/png');
      expect(photoContentType('photo.final.WebP'), 'image/webp');
    });

    test('is null for other files', () {
      expect(photoContentType('document.pdf'), isNull);
      expect(photoContentType('animation.gif'), isNull);
      expect(photoContentType('noextension'), isNull);
    });

    test('prefers an allowed browser type over the extension', () {
      expect(photoContentType('me.jpg', mimeType: 'image/png'), 'image/png');
      expect(
        photoContentType('me.png', mimeType: 'application/pdf'),
        'image/png',
      );
    });
  });

  group('validatePhoto', () {
    test('accepts an allowed image of a normal size', () {
      expect(validatePhoto(fileName: 'me.png', sizeBytes: 200 * 1024), isNull);
    });

    test('rejects an unsupported format', () {
      expect(
        validatePhoto(fileName: 'file.pdf', sizeBytes: 1000),
        contains('формат'),
      );
    });

    test('rejects an empty file', () {
      expect(
        validatePhoto(fileName: 'me.png', sizeBytes: 0),
        contains('порожній'),
      );
    });

    test('rejects a file larger than 5 MB', () {
      expect(
        validatePhoto(fileName: 'me.jpg', sizeBytes: maxPhotoBytes + 1),
        contains('5 МБ'),
      );
      expect(
        validatePhoto(fileName: 'me.jpg', sizeBytes: maxPhotoBytes),
        isNull,
      );
    });
  });
}
