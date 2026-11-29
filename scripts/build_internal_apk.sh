#!/usr/bin/env bash
# بناء APK داخلي (debug — موقّع محليًا بمفتاح التصحيح) للفلافيور dev.
# المفتاح القابل للنشر يُجلب وقت البناء من اتصال Supabase المسجل
# ولا يُطبع ولا يُخزَّن في أي ملف.
set -euo pipefail

REPO="$HOME/workspace/pgos-mobile"
TOOLCHAIN="$HOME/workspace/android-toolchain"
export JAVA_HOME="$TOOLCHAIN/jdk"
export ANDROID_HOME="$TOOLCHAIN/sdk"
# GRADLE_USER_HOME لازم يكون تحت $HOME الدائم — /root بيتمسح عند استبدال الـVM
# (درس build5: توزيعة Gradle المزروعة في /root اختفت فالـwrapper رجع ينزّل).
export GRADLE_USER_HOME="$HOME/.gradle"
export PATH="$HOME/flutter-sdk/bin:$JAVA_HOME/bin:$PATH"

# الوكيل المحلي المتسلسل لازم يكون شغال عشان Gradle ينزّل اعتمادياته
if ! (echo > /dev/tcp/127.0.0.1/8899) >/dev/null 2>&1; then
  nohup node "$HOME/workspace/tools/chain_proxy.mjs" > "$TOOLCHAIN/chain-proxy.log" 2>&1 &
  sleep 2
fi

KEY="$(python3 "$HOME/workspace/custom-connectors/custom.supabase/bin/supabase_api.py" api-keys qkwdyqocazwhojpyifbv | python3 -c "
import json, sys
keys = json.load(sys.stdin)
pub = [k for k in keys if k.get('type') == 'publishable']
print(pub[0]['api_key'] if pub else '')")"
[ -n "$KEY" ] || { echo 'BUILD FAIL: no publishable key'; exit 1; }

BUILT_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
cd "$REPO"
flutter build apk --debug \
  --dart-define=APP_FLAVOR=dev \
  --dart-define=SUPABASE_PUBLISHABLE_KEY="$KEY" \
  --dart-define=APP_VERSION=0.1.0 \
  --dart-define=APP_BUILT_AT="$BUILT_AT"
ls -la build/app/outputs/flutter-apk/app-debug.apk
echo "APK BUILD DONE ($BUILT_AT)"
