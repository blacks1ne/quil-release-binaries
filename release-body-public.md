Unofficial node and qclient builds of upstream's default branch at commit <bump-sha>, made because the official release listing changed without a new version. Upstream does not name the commit behind the official binaries, so these are not rebuilds of them: they are the branch's newest commit, at the listed version, when the change was seen.

### Downloads

| Platform | Files | Signed |
|---|---|---|
| Linux x86-64 | `node-<version>-linux-amd64`<br>`qclient-<version>-linux-amd64` | no |
| Linux ARM64 | `node-<version>-linux-arm64`<br>`qclient-<version>-linux-arm64` | no |
| macOS ARM64 | `node-<version>-darwin-arm64`<br>`qclient-<version>-darwin-arm64` | no, and not notarized |

ARM64 and macOS files are added when their builds end. If one is missing:
- **Linux ARM64:** the [build run](<run-url>) says why.
- **macOS:** a failed build is retried until the next release.

### Verify before use

Each file has a matching `.sha256` file:
- **Linux:** `sha256sum -c <asset>.sha256`
- **macOS:** `shasum -a 256 -c <asset>.sha256`, then clear the quarantine flag with `xattr -d com.apple.quarantine <asset>`

### How these were built

Built on GitHub-hosted runners. Nothing is added to the source.
- **Linux x86-64:** `cargo build --locked --release` with <tools>, in the image `<image>`
- **Linux ARM64:** the same command, in an image built from the commit's `docker/Dockerfile.source` plus clang 18
- **macOS:** the project's `node/build.sh`

These builds are never marked latest.
