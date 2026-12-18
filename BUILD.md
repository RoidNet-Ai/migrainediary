# Building this app on a small box

No CI: private repos in the org cannot run Actions, so the APK is built locally.

Toolchain used (workspace box, Linux, 2 GB RAM):

- Flutter 3.50.3 at `/tmp/flutter`
- JDK 17 at `/tmp/jdk17` (AGP 8 requires 17; the box ships Java 11)
- Android SDK at `/tmp/android-sdk`: platform 36, build-tools 36.0.0,
  platform-tools, **cmake;3.22.1** (the `jni` package pulls in a CMake build
  that needs Ninja, and without it Gradle fails at
  `:jni:configureCMakeRelWithDebInfo`)
- `android/gradle.properties` keeps the Gradle heap at 384 MB. The template's
  8 GB default makes the Dart frontend server get killed on a 2 GB box, which
  surfaces as the useless message `Target kernel_snapshot_program failed`.

Commands:

    export JAVA_HOME=/tmp/jdk17
    export PATH=/tmp/flutter/bin:/tmp/jdk17/bin:/tmp/android-sdk/cmake/3.22.1/bin:$PATH
    export ANDROID_HOME=/tmp/android-sdk ANDROID_SDK_ROOT=/tmp/android-sdk
    flutter build apk --release --target-platform android-arm64

If the kernel step fails after a killed run, delete `.dart_tool` and `build`
before rebuilding: a half-written `app.dill` or a missing
`.dart_tool/flutter_build/dart_plugin_registrant.dart` fails the step in
milliseconds with the same message.

The APK built this way is signed with the Android debug key so it can be
sideloaded for testing. A store build must be signed with Muhammad's own
keystore, which he uploads; nothing here generates or swaps a signing key.
