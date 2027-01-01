Unofficial node and qclient builds for <version>, published until the official release listings catch up.

### Downloads

| Platform | Files | Signed |
|---|---|---|
| Linux x86-64 | `node-<version>-linux-amd64`<br>`qclient-<version>-linux-amd64` | yes |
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

Built automatically on GitHub-hosted runners from the release branch's bump commit <bump-sha>. Nothing is added to the source.
- **Linux x86-64:** `cargo build --locked --release` with <tools>, in the image `<image>`
- **Linux ARM64:** the same command, in an image built from the commit's `docker/Dockerfile.source` plus clang 18
- **macOS:** the project's `node/build.sh`

A version starts as a prerelease. It is marked latest only once its Linux x86-64 files match a second, independent build and are signed.
