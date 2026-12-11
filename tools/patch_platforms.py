"""شغّله بعد flutter create لإضافة كل الصلاحيات تلقائياً لأندرويد وآيفون."""
import re, pathlib

# ---------- Android manifest ----------
m = pathlib.Path('android/app/src/main/AndroidManifest.xml')
x = m.read_text(encoding='utf-8')
perms = """
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.VIBRATE"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
"""
receivers = """
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
            </intent-filter>
        </receiver>
"""
if 'ACCESS_FINE_LOCATION' not in x:
    x = x.replace('<application', perms + '    <application', 1)
    x = x.replace('</application>', receivers + '    </application>', 1)
x = re.sub(r'android:label="[^"]*"', 'android:label="زاد التقوى"', x, count=1)
m.write_text(x, encoding='utf-8')

# ---------- Android gradle: desugaring (مطلوب لإشعارات flutter_local_notifications) ----------
for name in ('android/app/build.gradle.kts', 'android/app/build.gradle'):
    g = pathlib.Path(name)
    if not g.exists():
        continue
    s = g.read_text(encoding='utf-8')
    if 'coreLibraryDesugaring' in s:
        break
    if name.endswith('.kts'):
        s = s.replace('compileOptions {', 'compileOptions {\n        isCoreLibraryDesugaringEnabled = true', 1)
        s += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
    else:
        s = s.replace('compileOptions {', 'compileOptions {\n        coreLibraryDesugaringEnabled true', 1)
        s += "\ndependencies {\n    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'\n}\n"
    g.write_text(s, encoding='utf-8')
    break

# ---------- iOS Info.plist ----------
p = pathlib.Path('ios/Runner/Info.plist')
if p.exists():
    t = p.read_text(encoding='utf-8')
    if 'NSLocationWhenInUseUsageDescription' not in t:
        add = """	<key>NSLocationWhenInUseUsageDescription</key>
	<string>نحتاج موقعك لحساب مواقيت الصلاة واتجاه القبلة وإظهار أقرب المساجد.</string>
	<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
	<string>نحتاج موقعك لحساب مواقيت الصلاة بدقة.</string>
	<key>UIBackgroundModes</key>
	<array>
		<string>audio</string>
	</array>
"""
        t = t[: t.rfind('</dict>')] + add + t[t.rfind('</dict>'):]
        p.write_text(t, encoding='utf-8')
print('patched')
