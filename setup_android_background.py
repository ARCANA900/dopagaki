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

kotlin = "\n".join([
    f"package {namespace}",
    "",
    "import android.util.Log",
    "import com.ryanheise.audioservice.AudioServiceActivity",
    "import io.flutter.embedding.engine.FlutterEngine",
    "import io.flutter.plugin.common.MethodChannel",
    "import io.flutter.plugins.GeneratedPluginRegistrant",
    "",
    "class MainActivity : AudioServiceActivity() {",
    "    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {",
    "        super.configureFlutterEngine(flutterEngine)",
    "        try {",
    "            GeneratedPluginRegistrant.registerWith(flutterEngine)",
    "        } catch (t: Throwable) {",
    "            Log.e(\"DOPAGAKI_PLUGIN\", \"GeneratedPluginRegistrant failed\", t)",
    "        }",
    "        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, \"dopagaki/background\")",
    "            .setMethodCallHandler { call, result ->",
    "                when (call.method) {",
    "                    \"moveTaskToBack\" -> result.success(moveTaskToBack(true))",
    "                    else -> result.notImplemented()",
    "                }",
    "            }",
    "    }",
    "}",
    "",
])
main_activity.write_text(kotlin, encoding="utf-8")
print("Configured MainActivity for namespace:", namespace)
