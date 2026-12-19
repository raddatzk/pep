# Releasing speed

A release builds `speed.app` as a signed, notarized, stapled arm64 bundle, publishes it as a GitHub
release with a disk image (`speed-VERSION.dmg`, for downloading by hand), a zip (`speed-VERSION.zip`,
for Sparkle and Homebrew) and Sparkle's update feed (`appcast.xml`), and updates the cask in
[raddatzk/homebrew-tap](https://github.com/raddatzk/homebrew-tap):

```bash
brew install --cask raddatzk/tap/speed
```

The pipeline is tapboard's. speed has no entitlements and needs no provisioning profile. An installed
copy reads the feed of the latest release on "Check for Updates…" and installs only updates signed
with speed's EdDSA key.

## Scripts

| Script | What it does |
| --- | --- |
| [`build-app.sh`](../scripts/build-app.sh) | XcodeGen → `xcodebuild` Release (arm64) → `build/speed.app`, version from the tag, build number from the commit count → sign |
| [`sign-app.sh`](../scripts/sign-app.sh) | Signs inside-out with the hardened runtime: Sparkle's helpers, the framework, the app; also used by `make build` |
| [`make-dmg.sh`](../scripts/make-dmg.sh) | The disk image window (app, arrow, Applications link), laid out by dmgbuild in a pinned venv in `build/dmgbuild` |
| [`release-dmg.sh`](../scripts/release-dmg.sh) | `make-dmg.sh` with Developer ID, then notarize, staple and check with Gatekeeper |
| [`release-app.sh`](../scripts/release-app.sh) | The whole release for a tag: build, notarize, staple, zip, disk image, signed appcast, cask. `--dry-run` skips the tag checks. Refuses to build a release without the Sparkle public key |
| [`ci-signing.sh`](../scripts/ci-signing.sh) | CI only: identity in a temporary keychain, notary API key and Sparkle key as files (`setup`), removed again (`cleanup`) |

Local smoke test without an Apple account:

```bash
IDENTITY=- scripts/build-app.sh
```

```bash
scripts/make-dmg.sh build/speed.app build/speed-test.dmg
```

## One-time setup

1. **Repository** `raddatzk/speed` on GitHub, public (the cask downloads from its releases).
2. **Notarization key:** App Store Connect → Users and Access → Integrations → Team Keys → "+", name
   `speed notarization`, role *Developer*. The `.p8` can be downloaded only once; note Key ID and
   Issuer ID.
3. **Sparkle key**, speed's own, in the login keychain under the account `speed`:

   ```bash
   IDENTITY=- scripts/build-app.sh   # fetches Sparkle's tools into build/SourcePackages
   build/SourcePackages/artifacts/sparkle/Sparkle/bin/generate_keys --account speed
   ```

   Put the printed public key into `project.yml` as `SPARKLE_PUBLIC_KEY` and commit it. Export the
   private key for CI with `generate_keys --account speed -x sparkle-private-key.txt`, store it as the
   secret below and in a password manager, then delete the file. **Without it no installed copy accepts
   an update again.**
4. **GitHub environment `release`** with these secrets, its deployment refs restricted to `v*` tags
   (and `main` for dry runs):

| Secret | Value |
| --- | --- |
| `DEVELOPER_ID_P12_BASE64` | The Developer ID Application identity (certificate and private key) as `.p12`, base64 |
| `DEVELOPER_ID_P12_PASSWORD` | The password set when exporting it |
| `NOTARY_API_KEY_BASE64` | The `.p8`, base64 |
| `NOTARY_API_KEY_ID` | Its Key ID |
| `NOTARY_API_ISSUER_ID` | The Issuer ID |
| `SPARKLE_PRIVATE_KEY` | The contents of the exported `sparkle-private-key.txt` |
| `TAP_TOKEN` | A fine-grained PAT with *Contents: read and write* on `raddatzk/homebrew-tap` |

```bash
gh api -X PUT repos/raddatzk/speed/environments/release -F 'deployment_branch_policy[protected_branches]=false' -F 'deployment_branch_policy[custom_branch_policies]=true'
gh api -X POST repos/raddatzk/speed/environments/release/deployment-branch-policies -f name='v*' -f type=tag
gh api -X POST repos/raddatzk/speed/environments/release/deployment-branch-policies -f name=main -f type=branch
base64 -i identity.p12 | gh secret set DEVELOPER_ID_P12_BASE64 --env release --repo raddatzk/speed
gh secret set DEVELOPER_ID_P12_PASSWORD --env release --repo raddatzk/speed
base64 -i AuthKey_XXXXXXXXXX.p8 | gh secret set NOTARY_API_KEY_BASE64 --env release --repo raddatzk/speed
gh secret set NOTARY_API_KEY_ID --env release --repo raddatzk/speed
gh secret set NOTARY_API_ISSUER_ID --env release --repo raddatzk/speed
gh secret set SPARKLE_PRIVATE_KEY --env release --repo raddatzk/speed < sparkle-private-key.txt
gh secret set TAP_TOKEN --env release --repo raddatzk/speed
```

## Cutting a release

First a dry run: Actions → Release → *Run workflow*. It builds, signs and notarizes with the real
secrets and keeps the disk image, the zip and the feed as an artifact, without publishing. Then tag (the tag's
message becomes the release notes):

```bash
git tag -a v0.1.0 -m "First release"
```

```bash
git push origin v0.1.0
```

To release from a Mac instead, store the notary key once as the keychain profile `speed-notary`
(`xcrun notarytool store-credentials speed-notary --key … --key-id … --issuer …`) and run
`scripts/release-app.sh v0.1.0 ../homebrew-tap`; it prints the publish commands.
