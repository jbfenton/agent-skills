# Builds and updates

Store submission, signing setup beyond what EAS manages, and CI pipelines are out of scope; recommend them as follow-ups.

## Build profiles

`eas.json` holds one profile per kind of build:

| Profile | For | Typical settings |
|---|---|---|
| `development` | Day-to-day work | `developmentClient: true`, internal distribution, simulator builds for iOS |
| `preview` | Testers | Internal distribution, release mode, the preview update channel |
| `production` | The stores | Store distribution, auto-incremented build numbers, the production update channel |

- Local builds: `npx expo run:ios` and `npx expo run:android` (development), or `eas build --local`, which builds on this machine but still needs an Expo account login.
- Cloud builds: `eas build --profile <name> --platform <ios|android|all>`. These send the project to Expo's servers; confirm with the user before the first one, and before any production build.

## Over-the-air updates

EAS Update replaces the JavaScript and assets in an installed app without a store release. It can't change native code.

- **Runtime version:** each build has one, and an update only reaches builds with the same runtime version. The `fingerprint` policy computes it from the native project, so a native change always gets a new runtime version and incompatible updates almost never ship; the `appVersion` policy ties it to the version number and relies on people bumping it. Use `fingerprint` unless the project already chose another policy.
- **Channels:** builds point at a channel (`preview`, `production`); updates are published to a branch mapped to a channel.
- **Before publishing an update,** check whether anything native changed since the build it targets (a new library, a config plugin, a permission). If it did, it needs a new build, not an update. The fingerprint tooling shows the difference (`@expo/fingerprint`, or `eas fingerprint:compare` in recent EAS CLI versions; check `--help`).
- Publishing a production update reaches real users at once: confirm with the user, and prefer a rollout percentage when the project uses them.

## Versioning

- The user-facing version (`version`) changes per release; build numbers (`ios.buildNumber`, `android.versionCode`) increase per build, ideally automatically through EAS (`autoIncrement`).
- Record in the reply which runtime version a build or update has, so the next update can be matched to it.
