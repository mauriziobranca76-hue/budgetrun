import 'package:flutter_test/flutter_test.dart';
import 'package:budgetrun/update/updater.dart';

void main() {
  test('confronto versioni', () {
    expect(compareVersions('1.2.0', '1.1.0') > 0, isTrue);
    expect(compareVersions('v1.10.0', '1.9.9') > 0, isTrue);
    expect(compareVersions('1.2.0+4', '1.2.0'), 0);
    expect(compareVersions('1.1.9', '1.2.0') < 0, isTrue);
  });

  Map<String, dynamic> rel(String tag, {bool draft = false}) => {
    'tag_name': tag,
    'draft': draft,
    'body': 'note',
    'assets': [
      {
        'name': 'budgetrun-1.3.0.apk',
        'browser_download_url': 'https://x/a.apk',
        'size': 100,
      },
      {
        'name': 'budgetrun_1.3.0_amd64.deb',
        'browser_download_url': 'https://x/a.deb',
        'size': 50,
      },
    ],
  };

  test('sceglie il file giusto e ignora release vecchie o bozze', () {
    final apk = parseRelease(rel('v1.3.0'), current: '1.2.0', ext: '.apk')!;
    expect(apk.version, '1.3.0');
    expect(apk.url, 'https://x/a.apk');
    expect(
      parseRelease(rel('v1.3.0'), current: '1.2.0', ext: '.deb')!.assetName,
      endsWith('.deb'),
    );
    expect(parseRelease(rel('v1.2.0'), current: '1.2.0', ext: '.deb'), isNull);
    expect(
      parseRelease(rel('v1.3.0', draft: true), current: '1.2.0', ext: '.deb'),
      isNull,
    );
  });
}
