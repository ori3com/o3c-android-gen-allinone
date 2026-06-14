# Blueprint GSD : Build APK o3c-opencluw (o3clu)
#
# Ce blueprint est destine a o3c-dev-gsd-free-env (OpenCode free tier)
# Objectif : installer JDK+SDK Android, cloner le repo, build l'APK, le servir en HTTP

## Intent
Construire l'APK Android de l'application mobile o3c-opencluw (package: cloud.ori3com.o3clu) a partir du code source sur GitHub, en utilisant le pod K8s o3c-dev-gsd-free-env comme environnement de build.

## Source
- Repo: https://github.com/ori3com/o3c-opencluw.git
- Branch: main
- Tag: (dernier commit rebrande)

## Build target
- Type: APK debug signe (keystore genere localement)
- Output: /workspace/apk/o3c-opencluw-debug.apk
- Serve via HTTP: python3 -m http.server 8080 depuis /workspace/apk/

## Etapes

### Etape 1: Installer les prerequis
```bash
apt-get update -qq
apt-get install -y -qq openjdk-17-jdk wget unzip python3
```

### Etape 2: Telecharger Android SDK commandline tools
```bash
mkdir -p /workspace/android-sdk
cd /workspace/android-sdk
wget -q https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
unzip -q commandlinetools-linux-11076708_latest.zip
mkdir -p cmdline-tools/latest
mv cmdline-tools/* cmdline-tools/latest/ 2>/dev/null || true
# Fix: move to proper location
rm -rf latest
mkdir -p latest
cd cmdline-tools
# The zip extracts to cmdline-tools/, need to rename to latest/
```

### Etape 3: Accepter licenses et installer SDK
```bash
export ANDROID_SDK_ROOT=/workspace/android-sdk
export PATH=$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$PATH
yes | sdkmanager --sdk_root=$ANDROID_SDK_ROOT "platforms;android-34" "build-tools;34.0.0" "platform-tools"
```

### Etape 4: Cloner le repo
```bash
cd /workspace
git clone https://github.com/ori3com/o3c-opencluw.git
cd o3c-opencluw
```

### Etape 5: Generer un keystore de debug
```bash
keytool -genkey -v -keystore /workspace/debug.keystore -alias debug -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android -dname "CN=O3C, OU=O3C, O=O3C, L=Paris, ST=France, C=FR"
```

### Etape 6: Configurer les variables Gradle
```bash
echo "android.jks=/workspace/debug.keystore" >> /workspace/o3c-opencluw/local.properties
echo "android.jks.password=android" >> /workspace/o3c-opencluw/local.properties
```

### Etape 7: Build APK
```bash
cd /workspace/o3c-opencluw
export ANDROID_HOME=/workspace/android-sdk
export ANDROID_SDK_ROOT=/workspace/android-sdk
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
chmod +x gradlew
./gradlew assembleDebug
```

### Etape 8: Copier l'APK et le servir
```bash
mkdir -p /workspace/apk
cp /workspace/o3c-opencluw/app/build/outputs/apk/debug/app-debug.apk /workspace/apk/o3c-opencluw-debug.apk
# Lancer le serveur HTTP sur le port 8080
cd /workspace/apk
python3 -m http.server 8080 &
echo "APK ready at http://localhost:8080/o3c-opencluw-debug.apk"
```

## Verification
- Health endpoint: http://localhost:8080/ (liste les fichiers)
- APK accessible: http://localhost:8080/o3c-opencluw-debug.apk
- Taille approx: 10-30MB

## Notes
- Le keystore de debug est genere localement, valable 10000 jours
- L'APK est signe debug (peut etre publie sur Play Store en tant que release de test interne)
- Pour une release production, remplacer par un keystore de release
- Le serveur HTTP ecoute sur 8080, accessible via le service K8s