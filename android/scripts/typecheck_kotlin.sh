#!/usr/bin/env bash
# Type-checks the app's own Kotlin without Gradle or the Android SDK.
# Needs: kotlinc (JetBrains release zip), Robolectric's android-all jar for
# API 36 (Maven Central: org.robolectric:android-all:16-robolectric-13921718)
# and the Flutter embedding jar matching bin/internal/engine.version.
# Usage: KOTLINC=/path/kotlinc ANDROID_ALL=/path/android-all.jar \
#        EMBED=/path/flutter_embedding_release.jar android/scripts/typecheck_kotlin.sh
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
stubs="$(mktemp -d)"
mkdir -p "$stubs/androidx/lifecycle"
# FlutterActivity implements androidx.lifecycle.LifecycleOwner; AndroidX is
# not on Maven Central, so a two-line stub stands in for type checking.
echo 'package androidx.lifecycle; public abstract class Lifecycle {}' > "$stubs/androidx/lifecycle/Lifecycle.java"
echo 'package androidx.lifecycle; public interface LifecycleOwner { Lifecycle getLifecycle(); }' > "$stubs/androidx/lifecycle/LifecycleOwner.java"
out="$(mktemp -d)"
"$KOTLINC" -cp "$ANDROID_ALL:$EMBED" -jvm-target 17 -d "$out" \
  "$here"/app/src/main/kotlin/com/kidscartoon/hub/kids_cartoon_hub/*.kt \
  "$stubs"/androidx/lifecycle/*.java
echo "Kotlin type check passed."
