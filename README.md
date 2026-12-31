> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).
>
> **Catalog:** See this project with related samples on the [catalog website](https://explore-in-hmos.github.io/projects/crypto-notes/), or [browse all samples](https://explore-in-hmos.github.io/). New here? Read the [introduction article](https://medium.com/huawei-developers/600-open-source-samples-for-building-harmonyos-apps-24bbb370caf6).

# Crypto Notes
**Crypto Notes** is a lightweight HarmonyOS wearable app that demonstrates secure note journaling with encryption, decryption, and integrity verification using the HarmonyOS Crypto Framework. Users can create notes, save them in encrypted form, and open the journal to decrypt and verify each entry.

This project showcases secure state management, per-note IV handling, HMAC integrity checks, and wearable-first navigation on HarmonyOS devices.

# Preview
<div>
  <img src="screenshots/output1.png" width="24%">
  <img src="screenshots/output2.png" width="24%">
  <img src="screenshots/output3.png" width="24%">
</div>

# Use Cases
- **Secure Notes**: Users can write personal notes and save them in encrypted form.
- **Encryption + Integrity**: Uses AES encryption and HMAC-SHA256 verification for note protection.
- **Compose and Journal Flow**: Home page navigation to create notes and review encrypted history.
- **On-Demand Decryption**: Tapping a journal item decrypts content and shows integrity status.
- **Resource-Driven UI**: Colors and user-visible strings are moved into resource files for maintainability.

# Technology
## Stack
- **Languages**: ArkTS, ArkUI
- **Frameworks**: HarmonyOS SDK 5.0.2(14)
- **Tools**: DevEco Studio Version 5.1.0.828
- **Libraries**:
    - `@kit.ArkUI`
    - `@kit.ArkTS`
    - `@kit.CryptoArchitectureKit`

## Required Permissions
- No permissions required.

# Directory Structure
```
Crypto Notes
|--- entry/src/main/ets/
| |--- util/
| | |--- CryptoService.ets
| | |--- StorageService.ets
| |
| |--- model/
| | |--- NoteEntry.ets
| |
| |--- pages/
| | |--- Index.ets
| | |--- ComposePage.ets
| | |--- JournalPage.ets
| |
|--- entry/src/main/resources/
| |--- base/element/
| | |--- string.json
| | |--- color.json
| |
| |--- dark/element/
| | |--- color.json
|
|--- screenshots/
```

# Constraints and Restrictions
## Supported Device
* Huawei Watch 5

# License
**Crypto Notes** is distributed under the terms of the MIT License.  
See the [LICENSE](./LICENSE) for more information.
