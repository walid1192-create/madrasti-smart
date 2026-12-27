from pathlib import Path
p = Path("android/app/src/main/AndroidManifest.xml")
s = p.read_text(encoding="utf-8")
query = '''    <queries>
        <intent>
            <action android:name="android.intent.action.TTS_SERVICE" />
        </intent>
    </queries>
'''
if "android.intent.action.TTS_SERVICE" not in s:
    s = s.replace("<application", query + "    <application", 1)
p.write_text(s, encoding="utf-8")
