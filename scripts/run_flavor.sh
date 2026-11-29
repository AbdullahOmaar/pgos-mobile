#!/usr/bin/env bash
# إطلاق التطبيق بفلافيور مسمى (dev/prod) — بلا تمرير قيم يدوي:
# - العنوان: افتراض الفلافيور في lib/core/config/app_config.dart.
# - المفتاح القابل للنشر: يُجلب وقت التشغيل عبر supabase_api.py من
#   الاتصال المسجل (لا يُطبع ولا يُحفظ في الكود أو التاريخ أبدًا).
# الاستخدام: scripts/run_flavor.sh <dev|prod> [وسائط flutter run إضافية...]
set -euo pipefail

FLAVOR="${1:?usage: run_flavor.sh <dev|prod> [flutter run args...]}"
shift

case "$FLAVOR" in
  dev)  REF="qkwdyqocazwhojpyifbv" ;;
  prod) REF="akmcnqthsloivdyqdcfn" ;;
  *) echo "unknown flavor: $FLAVOR (expected dev|prod)" >&2; exit 2 ;;
esac

SUPABASE_API="${SUPABASE_API:-$HOME/workspace/custom-connectors/custom.supabase/bin/supabase_api.py}"

KEY="$(python3 "$SUPABASE_API" api-keys "$REF" | python3 -c "
import json, sys
keys = json.load(sys.stdin)
print([k['api_key'] for k in keys if k.get('type') == 'publishable'][0])
")"

exec flutter run \
  --dart-define="APP_FLAVOR=$FLAVOR" \
  --dart-define="SUPABASE_ANON_KEY=$KEY" \
  "$@"
