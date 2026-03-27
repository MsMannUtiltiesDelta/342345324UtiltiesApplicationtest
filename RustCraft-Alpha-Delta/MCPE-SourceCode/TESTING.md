# RustCraft Testing & Bug Tracking

## Interactive Playthrough Guide

### System Requirements for Display

To run the interactive playthrough, you need:
- **Display Server**: X11 (Linux), Wayland (Linux), or native window system (macOS/Windows)
- **Graphics Driver**: Modern OpenGL support (2.1+)
- **Input Devices**: Keyboard + Mouse

### Starting Interactive Mode

```bash
cd rust-port
cargo run --release

# Or use the built binary directly
./target/release/rustcraft
```

### Headless Mode

If no display is available, the application automatically runs in headless mode:
- Runs for 5 seconds
- Executes game logic without rendering
- Useful for CI/CD validation

```bash
DISPLAY= cargo run  # Explicitly disable display
```

## Testing Checklist

### Startup & Initialization
- [ ] Application starts without errors
- [ ] OpenGL context initializes successfully
- [ ] Window opens with correct title "RustCraft"
- [ ] Initial terrain loads
- [ ] No console errors or warnings

### World Generation
- [ ] Terrain generates correctly around spawn point
- [ ] Chunks load and render
- [ ] No missing terrain
- [ ] Trees and vegetation spawn
- [ ] Water renders properly
- [ ] Different biomes visible at distance

### Player Movement
- [ ] WASD keys move player forward/back/left/right
- [ ] Space key makes player jump
- [ ] Gravity works (player falls)
- [ ] Player stops at ground level
- [ ] Collision detection with blocks works
- [ ] Player can walk up slopes (single block height)

### Camera & View
- [ ] Mouse movement rotates camera
- [ ] Mouse captures when window focused
- [ ] Mouse releases when pressing Escape
- [ ] View distance is reasonable (no extreme lag)
- [ ] Chunk culling works (blocks not rendered)

### Menu System
- [ ] Escape key opens pause menu
- [ ] Pause menu displays
- [ ] Options screen accessible
- [ ] Close menu with Escape
- [ ] Resume game from menu
- [ ] Quality/performance settings present

### Block Interaction
- [ ] Left click breaks blocks
- [ ] Right click places blocks
- [ ] Inventory reflects changes
- [ ] Sound effects play (if audio enabled)
- [ ] Particles emit when breaking blocks

### Inventory & Crafting
- [ ] Inventory HUD displays item counts
- [ ] Item selection changes
- [ ] Crafting grid works
- [ ] Recipes are available
- [ ] Crafted items appear in inventory

### Performance
- [ ] FPS stays above 30 (on reasonable hardware)
- [ ] No obvious stuttering
- [ ] Memory usage stays reasonable
- [ ] No memory leaks over extended play
- [ ] Smooth chunk loading

### Platform-Specific

#### Linux
- [ ] Runs on Ubuntu 20.04 LTS+
- [ ] X11 and Wayland work
- [ ] Audio works with ALSA
- [ ] Cursor handles properly

#### macOS
- [ ] Runs on macOS 10.13+
- [ ] High-DPI displays supported
- [ ] Mouse wheel scrolling works
- [ ] Cmd key bindings respected

#### Windows
- [ ] Runs on Windows 10/11
- [ ] Direct3D/OpenGL interop works
- [ ] Controller input recognized
- [ ] Installation from .exe works

## Known Issues & Fixes

### Issue: Window doesn't respond to input
**Cause**: Mouse grab state issue
**Fix**: Press Escape to release mouse, then click window
**Tracked**: N/A (expected behavior when grabbing mouse)

### Issue: Terrain doesn't render
**Cause**: OpenGL context not initialized
**Status**: Monitor for headless detection issues
**Workaround**: Verify graphics drivers are up to date

### Issue: Audio causes crash (Linux)
**Cause**: ALSA not installed
**Fix**: `sudo apt-get install libasound2`
**Status**: Mitigated by optional audio feature

### Issue: Game runs slow on older GPUs
**Cause**: Chunk rendering unoptimized
**Potential Fix**: Implement GPU frustum culling
**Status**: Known limitation, acceptable performance on modern hardware

### Issue: Memory leak during extended play
**Status**: Not observed in testing, monitor for this
**Action**: Profile with valgrind/heaptrack if discovered

## Bug Report Template

Use this template for filing bugs:

```markdown
### Title
[Short description of the issue]

### System
- OS: [Linux/macOS/Windows]
- CPU: [Model]
- GPU: [Model]
- Rust Version: [rustc --version]

### Steps to Reproduce
1. Start the game
2. [Next step]
3. [Final step]

### Expected Behavior
[What should happen]

### Actual Behavior
[What actually happened]

### Logs/Screenshots
[Attach console output or screenshots]

### Severity
[ ] Critical (Game crash/unplayable)
[ ] High (Major feature broken)
[ ] Medium (Feature partially broken)
[ ] Low (Cosmetic/minor issue)
```

## Automated Testing

### Running Tests
```bash
cd rust-port

# Run all tests
cargo test --lib

# Run with output
cargo test --lib -- --nocapture

# Run single test
cargo test test_name --lib

# Run with logging
RUST_LOG=debug cargo test --lib -- --nocapture
```

### Test Coverage
Current tests include:
- [ ] Math utilities
- [ ] World generation algorithms
- [ ] NBT parsing/serialization
- [ ] Entity system
- [ ] Chunk codec

### Adding New Tests

Example test structure:
```rust
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_something() {
        let result = some_function();
        assert_eq!(result, expected_value);
    }
}
```

## Performance Profiling

### Using Cargo Bench (when available)
```bash
cargo bench
```

### Manual Profiling
```bash
# Linux - with perf
perf record -g ./target/release/rustcraft
perf report

# macOS - with Instruments
cargo instruments
```

## Regression Testing

Always verify before release:

```bash
# Full test suite
cargo test --lib -- --nocapture

# Debug build
cargo build && timeout 10 ./target/debug/rustcraft || true

# Release build
cargo build --release && timeout 10 ./target/release/rustcraft || true

# Package all platforms
./scripts/package.sh linux
./scripts/package.sh macos  # (on macOS)
./scripts/package.sh windows  # (on Windows)
```

## Valgrind Memory Check (Linux)

```bash
# Install valgrind
sudo apt-get install valgrind

# Run with memory checking
valgrind --leak-check=full --show-leak-kinds=all ./target/debug/rustcraft
```

## Future Testing Infrastructure

- [ ] Continuous integration with automated gameplay testing
- [ ] Headless performance benchmarks
- [ ] Graphics compatibility matrix
- [ ] Cross-platform integration tests
- [ ] Network multiplayer tests (when implemented)
