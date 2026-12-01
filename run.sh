#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
if [[ -z "${JAVA_HOME:-}" && -x /usr/libexec/java_home ]]; then
    export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
fi

module="${1:-woof}"
if [[ "$#" -gt 1 ]]; then
    printf 'Использование: bash run.sh [woof|superheroes|thirty-days]\n' >&2
    exit 2
fi
case "$module" in
    woof|superheroes|thirty-days) ;;
    *) printf 'Использование: bash run.sh [woof|superheroes|thirty-days]\n' >&2; exit 2 ;;
esac

export ANDROID_HOME="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
adb="$ANDROID_HOME/platform-tools/adb"
if [[ ! -x "$adb" ]]; then
    printf 'ADB не найден. Укажите путь к SDK в ANDROID_HOME.\n' >&2
    exit 1
fi
if [[ "$("$adb" -e get-state 2>/dev/null || true)" != device ]]; then
    printf 'Запустите один эмулятор через Android Studio → Device Manager.\n' >&2
    exit 1
fi

cd "$module"
./gradlew :app:assembleDebug
"$adb" -e install -r app/build/outputs/apk/debug/app-debug.apk
"$adb" -e shell am start -W -n "com.example.${module//-/}/.MainActivity"
