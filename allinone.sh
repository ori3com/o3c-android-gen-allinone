#!/bin/bash
set -e
echo "=== O3C Android Build AllinOne v2 ==="
cd /workspace

echo "=== 1. Install git ==="
apt-get install -y -qq git 2>/dev/null

echo "=== 2. Licenses ==="
mkdir -p /workspace/android-sdk/licenses
cat > /workspace/android-sdk/licenses/android-sdk-license << 'LICEOF'
8933bad161af4178b1185d1a37fbf41ea5269c55
d56f5187479451eabf01fb78af6dfcb131a6481e
24333f8a63b6825ea9c5514f83c2829b004d1fee
LICEOF

echo "=== 3. Install Android SDK ==="
yes | /workspace/android-sdk/cmdline-tools/latest/bin/sdkmanager --sdk_root=/workspace/android-sdk "platforms;android-34" "build-tools;34.0.0" "platform-tools" 2>&1 | tail -5

echo "=== 4. Clone repo ==="
cd /workspace
if [ ! -d o3c-opencluw ]; then
  git clone https://github.com/ori3com/o3c-opencluw.git 2>&1 | tail -3
fi

echo "=== 5. Generate keystore ==="
keytool -genkey -v -keystore /workspace/debug.keystore -alias debug -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=O3C,OU=Dev,O=O3C,L=Paris,ST=France,C=FR" 2>&1 | tail -3

echo "=== 6. Configure Gradle ==="
cd /workspace/o3c-opencluw
cat > local.properties << 'PROPEOF'
sdk.dir=/workspace/android-sdk
org.gradle.jvmargs=-Xmx2048m
PROPEOF

echo "=== 7. Build APK ==="
export ANDROID_HOME=/workspace/android-sdk
export ANDROID_SDK_ROOT=/workspace/android-sdk
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
chmod +x gradlew
./gradlew assembleDebug 2>&1 | tail -30

echo "=== 8. Copy APK ==="
mkdir -p /workspace/apk
find /workspace/o3c-opencluw -name "*.apk" -type f 2>/dev/null | head -5
cp /workspace/o3c-opencluw/app/build/outputs/apk/debug/app-debug.apk /workspace/apk/o3c-opencluw-debug.apk 2>/dev/null || true
ls -la /workspace/apk/

echo "=== 9. Start HTTP server ==="
cd /workspace/apk
nohup python3 -m http.server 8081 > /tmp/httpserver.log 2>&1 &
sleep 2
curl -sf http://localhost:8081/ 2>/dev/null | head -5 || echo "HTTP check failed"

echo "=== ALLINONE COMPLETE ==="
date -u