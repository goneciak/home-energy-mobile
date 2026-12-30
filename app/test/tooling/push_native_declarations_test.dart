import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

/// Native declarations push notifications depend on. None of them is visible
/// to a widget test, and the iOS ones cannot be built outside macOS.
void main() {
  // `flutter test` runs from app/; a Windows checkout may have CRLF.
  String read(String path) =>
      File(path).readAsStringSync().replaceAll('\r\n', '\n');

  group('gihome:// links', () {
    test("Android: Flutter's own deep linking is off, so only the app's "
        'channel handles the link', () {
      final activity = XmlDocument.parse(
        read('android/app/src/main/AndroidManifest.xml'),
      ).rootElement.findAllElements('activity').single;
      final flag = activity
          .findElements('meta-data')
          .where(
            (e) =>
                e.getAttribute('android:name') == 'flutter_deeplinking_enabled',
          );
      expect(flag, hasLength(1));
      expect(flag.single.getAttribute('android:value'), 'false');
    });

    test("iOS: Flutter's own deep linking is off and no URL scheme is "
        'registered, because nothing native handles one', () {
      final plist = read('ios/Runner/Info.plist');
      expect(
        plist,
        matches(RegExp(r'<key>FlutterDeepLinkingEnabled</key>\s*<false/>')),
      );
      expect(plist, isNot(contains('CFBundleURLTypes')));
    });
  });

  test('Android: the status bar icon is a white vector, not the launcher '
      'icon', () {
    final manifest = read('android/app/src/main/AndroidManifest.xml');
    expect(
      manifest,
      matches(
        RegExp(
          r'default_notification_icon"\s+'
          'android:resource="@drawable/ic_stat_gi"',
        ),
      ),
    );
    final icon = XmlDocument.parse(
      read('android/app/src/main/res/drawable/ic_stat_gi.xml'),
    ).rootElement;
    expect(icon.name.local, 'vector');
    final colors = icon.descendantElements
        .map((e) => e.getAttribute('android:fillColor'))
        .nonNulls
        .toSet();
    expect(colors, {'#FFFFFFFF'});
  });

  group('iOS project', () {
    test('has the push and time-sensitive entitlements', () {
      final entitlements = read('ios/Runner/Runner.entitlements');
      expect(entitlements, contains('<key>aps-environment</key>'));
      expect(
        entitlements,
        matches(
          RegExp(
            r'<key>com\.apple\.developer\.usernotifications\.time-sensitive'
            r'</key>\s*<true/>',
          ),
        ),
      );
    });

    test(
      'copies GoogleService-Info.plist into the app only when it exists',
      () {
        final project = read('ios/Runner.xcodeproj/project.pbxproj');
        final phase = RegExp(
          r'([0-9A-F]{24}) /\* Copy GoogleService-Info\.plist \*/ = \{\n'
          r'\s*isa = PBXShellScriptBuildPhase;[\s\S]*?shellScript = (.*);\n',
        ).firstMatch(project);
        expect(phase, isNotNull);
        final script = phase![2]!;
        expect(script, contains('Runner/GoogleService-Info.plist'));
        expect(script, contains('if [ -f '));
        expect(script, contains('UNLOCALIZED_RESOURCES_FOLDER_PATH'));
        // Listed in the Runner target, after its resources are in place.
        final phases = RegExp(
          r'/\* Runner \*/ = \{\n\s*isa = PBXNativeTarget;[\s\S]*?'
          r'buildPhases = \(([\s\S]*?)\);',
        ).firstMatch(project)![1]!;
        expect(phases, contains(phase[1]));
        expect(
          phases.indexOf(phase[1]!),
          greaterThan(phases.indexOf('/* Resources */')),
        );
        // No hard reference: a missing (gitignored) file must not fail a build.
        expect(
          project,
          isNot(contains('GoogleService-Info.plist in Resources')),
        );
      },
    );
  });

  test('the tester APK check allows the permissions push adds', () {
    final script = read('../tools/verify_tester_apk.ps1');
    final allowed = RegExp(r'\$allowed = @\(([\s\S]*?)\)')
        .firstMatch(script)![1]!;
    for (final permission in [
      'POST_NOTIFICATIONS',
      'WAKE_LOCK',
      'com.google.android.c2dm.permission.RECEIVE',
    ]) {
      expect(allowed, contains("'$permission'"), reason: permission);
    }
  });
}
