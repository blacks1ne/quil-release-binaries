# Quilibrium node and qclient builds

Unofficial `node` and `qclient` binaries for each new Quilibrium release, published until the official release listings catch up. Latest: https://github.com/blacks1ne/quil-release-binaries/releases/latest

## How they are built

A GitHub Actions workflow checks the default branch of [QuilibriumNetwork/monorepo](https://github.com/QuilibriumNetwork/monorepo) every 15 minutes (GitHub runs scheduled workflows on a best-effort basis, so a build may start later) and also runs when a new bump lands. When a commit changes the version (`subpatch` or `VERSION_STRING`), it builds `node` and `qclient` for linux-amd64, linux-arm64 and darwin-arm64 from that exact commit (linux-amd64 with `cargo build --locked --release` in a container image pinned by digest, the project's build image plus clang 18, linux-arm64 with the same command in an image built in the run from the commit's `docker/Dockerfile.source` plus clang 18, macOS with the project's own `node/build.sh`), checks each binary's `--version`, and publishes a prerelease. The release is marked latest only once its linux-amd64 binaries match a second, independent build and are signed. The linux-arm64 files are added when their build ends; if it fails, the release goes without them and the run fails, saying so. The macOS files come from a second workflow, which adds them when their build ends and retries a failed one until the next release, so a release never waits for them. Both Linux builds need glibc 2.35 (Ubuntu 22.04) or newer. Nothing is added to the source. Each release names its bump commit and its linux-amd64 rustc and clang versions, and links its workflow run; `released.txt` lists every published version.

The workflow also reads the official release listing and keeps each listed file's SHA3-256 digest in `public.txt`. When the digests change without a new version (the official binaries were rebuilt in place), it builds the default branch's newest commit if that commit is at the listed version and not yet released, and publishes it as `v<version>-<commit>` with the official digests in its notes. Upstream does not name the commit behind the official binaries, so these builds are not rebuilds of them. If the newest commit is at another version, nothing is built and the run fails once, as a notice.

## Verify before use

Each asset has a `.sha256` file:

- Linux: `sha256sum -c <asset>.sha256`
- macOS: `shasum -a 256 -c <asset>.sha256`

Only the linux-amd64 binaries are signed; the macOS binaries are not notarized. After verifying one, clear its quarantine flag with `xattr -d com.apple.quarantine <asset>`.

## Run a node that updates from these releases

qclient can install the node from these releases and keep it updated,
trusting only this repository's release key. It needs root (sudo) and
cron, on Linux x86_64 with glibc 2.35 (Ubuntu 22.04) or newer. Only the
linux-amd64 builds here are signed, so this does not work on macOS or
Linux arm64. The official qclient 2.1.0.25 already has the options used
below.

1. Install the official qclient, if you have none:

   ```
   curl -fsSL https://raw.githubusercontent.com/QuilibriumNetwork/monorepo/HEAD/install-qclient.sh | sudo bash
   ```

2. Store this release source and turn auto-update on:

   ```
   sudo qclient node auto-update enable \
     --release-source https://github.com/blacks1ne/quil-release-binaries/releases/latest/download \
     --release-key 7a7a8b5a60fb4652f89fa4871409f2f0a5d87aa99f38957c4efaf3aa1e1fd0c88f8d65dc0585c5fd838ff636d4801104ae9e37b89e016d4a80
   ```

3. Install qclient and the node from here, then start the node:

   ```
   sudo qclient update
   sudo qclient node install
   sudo qclient node service enable
   sudo qclient node service start
   ```

   On a host that already runs a node installed by qclient, replace the
   last three lines with `sudo qclient node update --restart`.

What it does: every 10 minutes root's cron runs `qclient node update
--restart` against this source. A release installs only when its
`.dgst` names its own file, the file matches it, and its `.dgst.sig.1`
verifies under that key; anything else is refused and nothing is
installed.
An update restarts a running node; a stopped node stays stopped and runs
the new release at its next start. qclient itself updates only when you
run `sudo qclient update`. If a command says another install or update is
running, the cron job holds the lock: run it again a minute later.

- `sudo qclient node auto-update status` shows whether the job is on and
  which source it uses.
- `sudo qclient node auto-update disable` turns it off and keeps the
  source.

### Back to the official releases

Do this only once the official release listing has reached the version
you run, or your node goes back to an older release:

```
sudo qclient node auto-update disable
sudo qclient node update --release-source official --allow-downgrade --restart
sudo qclient update --release-source official --allow-downgrade
sudo qclient node auto-update enable --release-source official
```

The last command removes the stored source and turns auto-update on
again, now from the official releases. qclient refuses it while a release
from here is still linked, as the node would not start it afterwards.

## Support

These builds are not affiliated with or endorsed by Quilibrium. Report build problems in this repository's issues; node and protocol issues belong in the monorepo.
