# RustCraft Release Process

## Overview

This document describes how to build and release RustCraft for all platforms (Linux, macOS, Windows).

## Version Management

Releases are tagged with semantic versioning: `v0.1.0`, `v0.2.0`, etc.

To create a release:

```bash
git tag -a v0.1.0 -m "Release version 0.1.0"
git push origin v0.1.0
```

## Automated Release (GitHub Actions)

When you push a tag (e.g., `git push origin v0.1.0`), GitHub Actions automatically:

1. **Builds** the project on:
   - Ubuntu (Linux x86_64)
   - macOS (x86_64)
   - Windows (x86_64)

2. **Creates packages** in the following formats:
   - **Linux**: `.tar.gz` archive
   - **macOS**: `.dmg` disk image + `.zip` archive
   - **Windows**: `.zip` archive + `.exe` installer (if NSIS is available)

3. **Uploads artifacts** to:
   - GitHub Actions artifacts (for PR builds)
   - GitHub Releases (for tagged releases)

## Manual Release Build

### Prerequisites

#### Linux/macOS
```bash
# Install Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

#### Windows
- Install Rust from https://rustup.rs/
- (Optional) Install NSIS from https://nsis.sourceforge.io/ for installer support

### Build Steps

#### Using the Package Script (Recommended)

The project includes convenient packaging scripts:

**Linux/macOS:**
```bash
cd MCPE-SourceCode
./scripts/package.sh          # Auto-detect OS
./scripts/package.sh linux    # Explicit Linux
./scripts/package.sh macos    # Explicit macOS
./scripts/package.sh windows  # Cross-compile to Windows (if toolchain installed)
```

**Windows (PowerShell):**
```powershell
cd MCPE-SourceCode
.\scripts\package.ps1 windows  # Windows package
.\scripts\package.ps1 macos    # macOS package (ZIP only)
.\scripts\package.ps1 linux    # Linux package (ZIP only)
```

#### Manual Build

```bash
cd MCPE-SourceCode/rust-port

# Debug build (faster compile, slower runtime)
cargo build

# Release build (optimized)
cargo build --release

# Run tests
cargo test --lib

# With audio support (Linux)
cargo build --release --features audio
```

## Package Formats

### Linux
- **Format**: `rustcraft-linux-x86_64.tar.gz`
- **Size**: ~5-8 MB
- **Installation**:
  ```bash
  tar -xzf rustcraft-linux-x86_64.tar.gz
  cd rustcraft-linux-x86_64
  ./rustcraft
  ```

### macOS
- **Formats**: 
  - `rustcraft-macos-x86_64.dmg` (preferred, requires hdiutil)
  - `rustcraft-macos-x86_64.zip` (fallback)
- **Size**: ~5-8 MB
- **Installation**:
  ```bash
  # From DMG
  open rustcraft-macos-x86_64.dmg
  # Or from ZIP
  unzip rustcraft-macos-x86_64.zip
  cd rustcraft-macos
  ./rustcraft
  ```

### Windows
- **Formats**:
  - `rustcraft-windows-x86_64.zip` (always)
  - `rustcraft-windows-x86_64-installer.exe` (if NSIS available)
- **Size**: ~5-8 MB
- **Installation**:
  - Run the `.exe` installer for guided installation
  - Or extract `.zip` and run `rustcraft.exe`

## CI/CD Pipeline

The GitHub Actions workflow (`.github/workflows/ci.yml`) does the following:

### On Every Push (PR/Branch)
1. Builds on all three platforms
2. Runs test suite
3. Uploads artifacts to GitHub Actions

### On Tag Push (Release)
1. All of the above, plus:
2. Creates GitHub Release
3. Uploads packages as release assets

### Special: Audio Build
- Builds Linux version with optional audio support
- Requires system audio libraries (`libasound2-dev` on Ubuntu)

## Release Checklist

- [ ] Update version in `Cargo.toml`
- [ ] Update `CHANGELOG.md` if exists
- [ ] Verify tests pass locally: `cargo test --lib`
- [ ] Verify build on all platforms (via CI artifacts)
- [ ] Create git tag: `git tag -a v0.X.Y -m "Release v0.X.Y"`
- [ ] Push tag: `git push origin v0.X.Y`
- [ ] Wait for CI to complete (~10-15 minutes)
- [ ] Verify GitHub Release was created with all artifacts
- [ ] Test installed packages on each platform if possible

## Troubleshooting

### macOS DMG Creation Fails
- Fallback `.zip` is automatically created
- Requires `hdiutil` (native on macOS)

### Windows Installer Not Created
- Requires NSIS from https://nsis.sourceforge.io/
- `.zip` is always created as fallback
- Installer creation is optional

### Linux Build Fails
- Verify Rust is installed: `rustc --version`
- Check for missing dependencies: `cargo check`

### Audio Build Fails (Linux)
- Install system audio dev libraries:
  ```bash
  sudo apt-get install -y pkg-config libasound2-dev
  ```

## Cross-Compilation

For cross-platform builds from a single machine:

```bash
# Add target toolchain (Linux example for Windows target)
rustup target add x86_64-pc-windows-gnu

# Build for specific target
cargo build --release --target x86_64-pc-windows-gnu
```

Refer to [Rust Platform Support](https://doc.rust-lang.org/nightly/rustc/platform-support.html) for available targets.

## Release Notes Template

```markdown
## RustCraft v0.X.Y

### Highlights
- Brief feature description

### Changes
- Changelog items
- Bug fixes
- Performance improvements

### Downloads
- See below for platform-specific downloads

### Known Issues
- Any known limitations

### Contributors
- List of contributors
```

## Distribution

### GitHub Releases
- Primary distribution method
- Automatically updated on tag push
- Includes source code and binaries

### Alternative Distributions (Future)
- Package managers (Homebrew, AUR, snap, etc.)
- CDN/direct download
- Steam or itch.io
