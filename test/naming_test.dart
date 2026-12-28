import 'package:image_enum_list_generator/src/naming.dart';
import 'package:test/test.dart';

void main() {
  group('toCamelCase', () {
    const cases = {
      'logo': 'logo',
      'home_icon': 'homeIcon',
      'home-icon': 'homeIcon',
      'home icon (1)': 'homeIcon1',
      'HomeIcon': 'homeIcon',
      'LOGO': 'logo',
      'HTTPServer': 'httpServer',
      'icon_24px': 'icon24px',
      'photo2x': 'photo2x',
      '---': '',
    };
    for (final MapEntry(key: input, value: expected) in cases.entries) {
      test('"$input" becomes "$expected"', () {
        expect(toCamelCase(input), expected);
      });
    }
  });

  group('assignNames', () {
    test('makes invalid identifiers valid', () {
      expect(assignNames(['404.png', 'class.png', 'values.png', '日本.png']), {
        '404.png': 'image404',
        'class.png': 'classImage',
        'values.png': 'valuesImage',
        '日本.png': 'image',
      });
    });

    test('does not reuse the name of the enum', () {
      expect(assignNames(['logo.png'], typeName: 'logo'), {
        'logo.png': 'logoImage',
      });
    });

    test('adds the folder when files share a name', () {
      expect(assignNames(['icon.png', 'home/icon.png', 'user/icon.png']), {
        'icon.png': 'icon',
        'home/icon.png': 'homeIcon',
        'user/icon.png': 'userIcon',
      });
    });

    test('adds the extension when files in a folder share a name', () {
      expect(assignNames(['logo.png', 'logo.svg']), {
        'logo.png': 'logoPng',
        'logo.svg': 'logoSvg',
      });
    });

    test('adds a number when nothing else tells files apart', () {
      expect(assignNames(['a-b.png', 'a_b.png']), {
        'a-b.png': 'aBPng',
        'a_b.png': 'aBPng2',
      });
    });

    test('never takes the name of another file', () {
      final names = assignNames([
        'home/icon.png',
        'homeIcon.png',
        'user/icon.png',
      ]);
      expect(names['homeIcon.png'], 'homeIcon');
      expect(names.values.toSet(), hasLength(3));
    });
  });
}
