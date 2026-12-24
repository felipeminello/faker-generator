# Releasing

For maintainers: everything here needs credentials that are not in the
repository. Contributors do not need any of it to build, run or test the app.

## Releases

[.github/workflows/release.yml](../.github/workflows/release.yml) builds the desktop
apps and attaches them to a GitHub Release. Trigger it by pushing a tag, or
from *Actions → Release → Run workflow* with a version (the workflow then
creates the tag on the commit it built):

```bash
git tag v1.2.0 && git push origin v1.2.0
```

The version (`X.Y.Z`) becomes the `--build-name` of every build. The release
gets `FakeGenerator-macos.zip`, `FakeGenerator-windows.zip` and
`FakeGenerator-linux.zip`, with notes generated from the commits.

The landing page and the README do not link to those assets, but to a Cloudflare
R2 bucket with fixed URLs on our own domain: the workflow also uploads the three
zips to

```
<R2_PUBLIC_URL>/releases/v<version>/FakeGenerator-{macos,windows,linux}.zip
<R2_PUBLIC_URL>/releases/latest/FakeGenerator-{macos,windows,linux}.zip
<R2_PUBLIC_URL>/releases/latest.json   # {version, published_at, downloads: {macos, windows, linux}}
```

`latest/` and `latest.json` only move forward: releasing an older patch (1.4.1
after 1.5.0) uploads its versioned folder but leaves `latest` alone. Versioned
files are cached as immutable, `latest` for 5 minutes. The links appear in the
run summary and at the top of the GitHub Release notes; the landing page can
point at `latest/` (fixed URLs) or read `latest.json`.

The bucket (`fake-generator-downloads`), its public domain
(`https://downloads.minello.dev.br`, the `R2_PUBLIC_URL`) and the CORS rule
that lets the landing page read `latest.json` are managed by Terraform in the
site's `infra/` stack (`fake_generator_downloads.tf`). The only manual step is
the upload token:

1. On the R2 page itself (R2 → Overview → *API Tokens → Manage*, not the
   account-wide *Manage Account → API Tokens*), *Create Account API token*
   with *Object Read & Write*, applied to that bucket only. It shows the access
   key ID and secret access key once; the account ID is on the R2 overview
   page.

The macOS zip is signed with Developer ID and notarized, so it opens without a
Gatekeeper warning. A local `flutter build macos` is only good on the machine
that built it. To do the same locally:

```bash
flutter build macos --release
tool/notarize.sh   # signs with Developer ID, notarizes, writes build/macos/FakeGenerator-macos.zip
```

It uses the same `ASC_ISSUER_ID`, `ASC_KEY_ID` and `TEAM_ID` as
`tool/applestore_publish.sh`, and needs the *Developer ID Application*
certificate in the keychain (Xcode → Settings → Accounts → Manage Certificates
→ +).

The Release configuration signs with the team's *Apple Development* certificate
(which `applestore_publish.sh` relies on), and the CI runner does not have it.
The workflow therefore builds with an `XCODE_XCCONFIG_FILE` override that makes
the build ad-hoc signed; `notarize.sh` then re-signs it with Developer ID.

The workflow reads these repository variables (*Settings → Secrets and
variables → Actions → Variables*):

| Variable | Content |
| --- | --- |
| `R2_BUCKET` | Name of the R2 bucket |
| `R2_PUBLIC_URL` | Public URL of the bucket, e.g. `https://downloads.minello.dev.br` |

and these repository secrets (the `version` job fails right away if any R2
setting is missing, before the builds start):

| Secret | Content |
| --- | --- |
| `R2_ACCOUNT_ID` | Cloudflare account ID |
| `R2_ACCESS_KEY_ID` | Access key ID of the R2 API token |
| `R2_SECRET_ACCESS_KEY` | Secret access key of the R2 API token |
| `MACOS_CERTIFICATE_P12` | Developer ID Application certificate + private key, exported as `.p12`, in base64 |
| `MACOS_CERTIFICATE_PASSWORD` | Password of that `.p12` |
| `ASC_KEY_P8` | Contents of the App Store Connect API key (`AuthKey_<ID>.p8`) |
| `ASC_KEY_ID` | ID of that key |
| `ASC_ISSUER_ID` | Issuer ID (App Store Connect → Users and Access → Integrations) |
