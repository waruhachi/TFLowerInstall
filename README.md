# TFLowerInstall

TFLowerInstall lets TestFlight install builds that need a newer iOS version than the one on your device. It's meant for decrypting apps, since many won't run on an older iOS.

## Setup

1. Install the package for your jailbreak from [Releases](https://github.com/waruhachi/TFLowerInstall/releases): `iphoneos-arm` for rootful, `iphoneos-arm64` for rootless, `iphoneos-arm64e` for RootHide.
2. Open Settings > TFLowerInstall and turn on Enabled and Force Install.
3. Reopen TestFlight and install the build.

iOS Version can stay blank, which accepts any build. If you enter a version, iOS only installs builds that need that version or lower.

Changes are saved right away, without a respring.

## Supported versions

iOS 14 and later. TestFlight itself has to run on your device, and current versions of it need iOS 16.

## Building

```sh
export THEOS=~/theos
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
```

Leave out `THEOS_PACKAGE_SCHEME` for rootful, or set it to `roothide`. Theos doesn't support spaces in the project's path.

## Credits

Forked from [testflight-lower-install](https://github.com/34306/testflight-lower-install) by [34306](https://github.com/34306), which is based on AppStoreTroller by mineek and Nathan.
