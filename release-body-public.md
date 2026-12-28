Unofficial node and qclient builds of upstream's default branch at commit <bump-sha>, made because the official release listing changed without a new version. Upstream does not name the commit behind the official binaries, so these are not rebuilds of them: they are the branch's newest commit, at the listed version, when the change was seen. Built on GitHub-hosted runners (<run-url>): linux-amd64 binaries with `cargo build --locked --release` in the container image `<image>`, linux-arm64 with the same command in an image built from the commit's `docker/Dockerfile.source` plus clang 18, macOS binaries with the project's `node/build.sh`; nothing is added to the source. These builds are never marked latest.

linux-amd64 build tools: <tools>.

Assets: `node-<version>-linux-amd64` and `qclient-<version>-linux-amd64`, each with a `.sha256` file. Verify before use: `sha256sum -c <asset>.sha256` on Linux, `shasum -a 256 -c <asset>.sha256` on macOS.

`node-<version>-linux-arm64` and `qclient-<version>-linux-arm64` are added when their build ends, unsigned, with a `.sha256` file each; if they are missing, the run linked above says why.

`node-<version>-darwin-arm64` and `qclient-<version>-darwin-arm64` are built by a separate workflow and added when their build ends, with a `.sha256` file each; a failed macOS build is retried until the next release.

The macOS binaries are not signed or notarized; after verifying one, clear its quarantine flag with `xattr -d com.apple.quarantine <asset>`.
