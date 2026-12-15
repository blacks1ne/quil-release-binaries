Unofficial node and qclient builds for <version>, published until the official release listings catch up. Built automatically from the release branch's bump commit <bump-sha> on GitHub-hosted runners (<run-url>): Linux binaries with `cargo build --locked --release` in the container image `<image>`, macOS binaries with the project's `node/build.sh`; nothing is added to the source. A version is published as a prerelease and marked latest only once its Linux binaries match a second, independent build and are signed.

Linux build tools: <tools>.

Assets: `node-<version>-linux-amd64`, `node-<version>-darwin-arm64`, `qclient-<version>-linux-amd64` and `qclient-<version>-darwin-arm64`, each with a `.sha256` file. Verify before use: `sha256sum -c <asset>.sha256` on Linux, `shasum -a 256 -c <asset>.sha256` on macOS.

The macOS binaries are not signed or notarized; after verifying one, clear its quarantine flag with `xattr -d com.apple.quarantine <asset>`.
