"""Melengkapi folder android/ hasil `flutter create` untuk SHINE.
Dijalankan otomatis oleh GitHub Actions, tidak perlu dijalankan manual."""
import pathlib
import re

root = pathlib.Path(__file__).resolve().parent.parent
manifest = root / 'android' / 'app' / 'src' / 'main' / 'AndroidManifest.xml'
xml = manifest.read_text(encoding='utf-8')

perms = [
    'android.permission.INTERNET',
    'android.permission.ACCESS_NETWORK_STATE',
    'android.permission.CAMERA',
    'android.permission.ACCESS_FINE_LOCATION',
    'android.permission.ACCESS_COARSE_LOCATION',
]
add = ''.join(
    f'    <uses-permission android:name="{p}"/>\n' for p in perms if p not in xml
)
if add:
    xml = re.sub(r'(<application)', add + r'\1', xml, count=1)

# nama aplikasi di layar HP
xml = re.sub(r'android:label="[^"]*"', 'android:label="SHINE"', xml, count=1)

# izinkan membuka WhatsApp / telepon / browser dari aplikasi (Android 11+)
queries = '''        <intent>
            <action android:name="android.intent.action.VIEW"/>
            <data android:scheme="https"/>
        </intent>
        <intent>
            <action android:name="android.intent.action.VIEW"/>
            <data android:scheme="whatsapp"/>
        </intent>
        <intent>
            <action android:name="android.intent.action.DIAL"/>
            <data android:scheme="tel"/>
        </intent>
        <intent>
            <action android:name="android.intent.action.SENDTO"/>
            <data android:scheme="mailto"/>
        </intent>
'''
if '<queries>' in xml:
    xml = xml.replace('<queries>', '<queries>\n' + queries, 1)
else:
    xml = xml.replace('</manifest>', '    <queries>\n' + queries + '    </queries>\n</manifest>', 1)

manifest.write_text(xml, encoding='utf-8')
print('AndroidManifest.xml OK')

# warna latar splash bawaan Android -> navy (sebelum Flutter tampil)
for name in ('drawable/launch_background.xml', 'drawable-v21/launch_background.xml'):
    f = root / 'android' / 'app' / 'src' / 'main' / 'res' / name
    if f.exists():
        t = f.read_text(encoding='utf-8')
        t = re.sub(r'<item android:drawable="[^"]*"\s*/>',
                   '<item><color android:color="#072C6B"/></item>', t, count=1)
        f.write_text(t, encoding='utf-8')
print('launch_background OK')

# Semua plugin Android dikompilasi dengan compileSdk 36 (syarat AndroidX terbaru)
kts = root / 'android' / 'build.gradle.kts'
groovy = root / 'android' / 'build.gradle'
if kts.exists():
    t = kts.read_text(encoding='utf-8')
    if 'SHINE_COMPILE_SDK' not in t:
        t = """// SHINE_COMPILE_SDK
subprojects {
    afterEvaluate {
        try {
            val ext = extensions.findByName("android")
            if (ext != null && plugins.hasPlugin("com.android.library")) {
                ext.javaClass.getMethod("compileSdkVersion", Int::class.javaPrimitiveType).invoke(ext, 36)
            }
        } catch (e: Exception) {
            println("compileSdk override dilewati untuk " + project.name)
        }
    }
}

""" + t
        kts.write_text(t, encoding='utf-8')
    print('build.gradle.kts OK')
elif groovy.exists():
    t = groovy.read_text(encoding='utf-8')
    if 'SHINE_COMPILE_SDK' not in t:
        t = """// SHINE_COMPILE_SDK
subprojects {
    afterEvaluate { p ->
        if (p.plugins.hasPlugin('com.android.library')) {
            p.android { compileSdkVersion 36 }
        }
    }
}

""" + t
        groovy.write_text(t, encoding='utf-8')
    print('build.gradle OK')
