# o3c-android-gen-allinone

Script allinone pour build un APK Android depuis n'importe quel codebase.  
Orchestre par la skill Hermes `o3c-create-app-android-from-codebase`.

## Architecture

```
[Benoit] -- "release cette app" --> [Cindy / Hermes Agent]
                                       |
                                       |-- Ecrit blueprint GSD
                                       |-- Soumet blueprint a o3c-dev-gsd-free-env
                                       |   (OpenCode free tier, deepseek-v4-flash)
                                       |       |
                                       |       |-- allinone.sh: JDK + SDK + clone + build
                                       |       |-- APK -> /workspace/apk/
                                       |       |-- HTTP server -> port 8081
                                       |
                                       |-- Recupere APK depuis le pod
                                       |-- Push sur Google Play Store (browser)
                                       |-- Email notification a Benoit
```

## Usage

```bash
# Sur le pod o3c-dev-gsd-free-env:
bash /workspace/allinone.sh

# L'APK est servi sur http://localhost:8081/o3c-opencluw-debug.apk
```

## Files

- `allinone.sh` - Script de build complet (JDK, SDK, clone, gradle, serve HTTP)
- `blueprint.md` - Blueprint GSD pour le dev-env

## Prerequisites

- JDK 17
- Android SDK (automatique via sdkmanager)
- Git
- 10GB+ disque libre