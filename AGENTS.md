# Crypto Notes

Smart wearable (HarmonyOS watch) journal that shows the Crypto Architecture Kit end to end: a note typed on the compose page is encrypted with AES-128-CBC (PKCS7) under a fresh random IV, its ciphertext gets a SHA-256 hash and an HMAC-SHA256, and the journal page decrypts an entry on tap and shows whether the HMAC still verifies. Notes and keys live in memory only (static fields of `StorageService`), so everything is gone when the app process ends. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]`; `syscap.json` adds `SystemCapability.Utils.Lang` |
| Language | ArkTS with ArkUI, Stage model, `Navigation` with a router map (`route_map.json`); `ArcList` lists |
| SDK | HarmonyOS 6.0.0(20), compatible (`build-profile.json5`; no `targetSdkVersion` set) |
| Kits | Crypto Architecture Kit (`createRandom`, `createSymKeyGenerator('AES128')`, `createCipher('AES128\|CBC\|PKCS7')`, `createMd('SHA256')`, `createMac('SHA256')` with an `HMAC\|SHA256` key), ArkTS (`buffer` for UTF-8) |
| Permissions | None |
| Bundle | `com.hmosdemos.wearable.crypto_notes`, version 1.1.0 |
| Tested on | Huawei Watch 5 |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | `@Entry` home with note count and buttons to Compose and Journal (`pushPathByName`) |
| `entry/src/main/ets/pages/ComposePage.ets` | `NavDestination`: text input, encrypt and store, shows saved notes; `ComposePageBuilder` |
| `entry/src/main/ets/pages/JournalPage.ets` | `NavDestination`: list, tap to decrypt and verify, delete; `JournalPageBuilder` |
| `entry/src/main/ets/util/CryptoService.ets` | Random bytes, IV spec, encrypt/decrypt, SHA-256, HMAC compute and verify |
| `entry/src/main/ets/util/StorageService.ets` | In-memory note list, session AES and HMAC keys (generated once per process), `noteCount` in `AppStorage` |
| `entry/src/main/ets/model/NoteEntry.ets` | Note record: id, preview, ciphertext, IV, hash, HMAC, timestamp |
| `entry/src/main/resources/base/profile/route_map.json` | `ComposePage`, `JournalPage` routes |
| `entry/src/test/`, `entry/src/ohosTest/` | DevEco template tests only |

## Crypto notes for changes

- Each note stores its own IV; never reuse one IV for two encryptions with the same key.
- The HMAC is computed over the ciphertext bytes only; the IV and the `preview` field are not covered.
- `preview` holds the first 18 characters of the plaintext unencrypted, for the list view.
- Persisting notes would need the keys to survive restarts too (for example in HUKS); today a restart makes old ciphertext undecryptable by design.

## Build and run

1. Open the repository root in DevEco Studio 6.0 or later (API 20).
2. Signing: `signingConfigs` in `build-profile.json5` is empty. Use File > Project Structure > Signing Configs > Automatically generate signature.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default`.
4. Run on a watch or the wearable emulator: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- User-visible strings and colors live in `resources/base/element/` (and `dark/` for colors); keep new UI text there.
- The first line of `README.md` is the catalog index note; keep it first.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`) or real keys.
- License: MIT, `Copyright (c) 2025 Explore-In-HMOS`.
