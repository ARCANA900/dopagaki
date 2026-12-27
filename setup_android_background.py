from pathlib import Path
import re

manifest = Path("android/app/src/main/AndroidManifest.xml")
text = manifest.read_text(encoding="utf-8")

if "xmlns:tools=" not in text:
    text = text.replace(
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android"',
        '<manifest xmlns:android="http://schemas.android.com/apk/res/android" xmlns:tools="http://schemas.android.com/tools"',
        1,
    )

for permission in [
    "android.permission.INTERNET",
    "android.permission.WAKE_LOCK",
    "android.permission.FOREGROUND_SERVICE",
    "android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK",
    "android.permission.RECORD_AUDIO",
]:
    if permission not in text:
        text = text.replace(
            "<application",
            f'    <uses-permission android:name="{permission}" />\n    <application',
            1,
        )

text = re.sub(
    r"""(<activity\b[^>]*android:name=")[^"]+(")""",
    r"\1.MainActivity\2",
    text,
    count=1,
)

service_block = """
        <service
            android:name="com.ryanheise.audioservice.AudioService"
            android:foregroundServiceType="mediaPlayback"
            android:exported="true"
            tools:ignore="Instantiatable">
            <intent-filter>
                <action android:name="android.media.browse.MediaBrowserService" />
            </intent-filter>
        </service>
        <receiver
            android:name="com.ryanheise.audioservice.MediaButtonReceiver"
            android:exported="true"
            tools:ignore="Instantiatable">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON" />
            </intent-filter>
        </receiver>
"""
if "com.ryanheise.audioservice.AudioService" not in text:
    text = text.replace("</application>", service_block + "\n    </application>", 1)

# Google Mobile Ads: Google の公式テスト用 Android App ID。
# 公開時は Google AdMob で発行した本番 App ID に置き換える。
ads_meta = """        <meta-data
            android:name="com.google.android.gms.ads.APPLICATION_ID"
            android:value="ca-app-pub-3940256099942544~3347511713" />
"""
if "com.google.android.gms.ads.APPLICATION_ID" not in text:
    text = text.replace("</application>", ads_meta + "    </application>", 1)
manifest.write_text(text, encoding="utf-8")

gradle_candidates = [
    Path("android/app/build.gradle"),
    Path("android/app/build.gradle.kts"),
]
namespace = None
for gradle in gradle_candidates:
    if gradle.exists():
        gradle_text = gradle.read_text(encoding="utf-8")
        match = re.search(r"""namespace\s*(?:=\s*)?["']([^"']+)["']""", gradle_text)
        if match:
            namespace = match.group(1)
            break
if not namespace:
    for gradle in gradle_candidates:
        if gradle.exists():
            gradle_text = gradle.read_text(encoding="utf-8")
            match = re.search(r"""applicationId\s*(?:=\s*)?["']([^"']+)["']""", gradle_text)
            if match:
                namespace = match.group(1)
                break
if not namespace:
    raise RuntimeError("Could not determine Android namespace/applicationId.")

package_path = Path("android/app/src/main/kotlin") / Path(*namespace.split("."))
package_path.mkdir(parents=True, exist_ok=True)
main_activity = package_path / "MainActivity.kt"
for old in Path("android/app/src/main/kotlin").rglob("MainActivity.kt"):
    if old.resolve() != main_activity.resolve():
        old.unlink()

kotlin = (
    "package " + namespace + "\n\n"
    "import com.ryanheise.audioservice.AudioServiceActivity\n"
    "import io.flutter.embedding.engine.FlutterEngine\n"
    "import io.flutter.plugin.common.MethodChannel\n\n"
    "class MainActivity : AudioServiceActivity() {\n"
    "    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {\n"
    "        super.configureFlutterEngine(flutterEngine)\n"
    "        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, \"dopagaki/background\")\n"
    "            .setMethodCallHandler { call, result ->\n"
    "                when (call.method) {\n"
    "                    \"moveTaskToBack\" -> result.success(moveTaskToBack(true))\n"
    "                    else -> result.notImplemented()\n"
    "                }\n"
    "            }\n"
    "    }\n"
    "}\n"
)
main_activity.write_text(kotlin, encoding="utf-8")
print("Configured MainActivity for namespace:", namespace)
