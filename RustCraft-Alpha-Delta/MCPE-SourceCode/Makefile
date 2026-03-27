.PHONY: help build release test clean fmt lint check run run-release version
.PHONY: package-linux package-macos package-windows package-all
.PHONY: ci-build audio-build

RP_DIR := rust-port
CARGO := cargo

# Colors for output
RED := \033[0;31m
GREEN := \033[0;32m
YELLOW := \033[1;33m
NC := \033[0m # No Color

help:
	@echo "$(GREEN)RustCraft Build System$(NC)"
	@echo ""
	@echo "$(YELLOW)Building:$(NC)"
	@echo "  make build          Build in debug mode"
	@echo "  make release        Build in release mode"
	@echo "  make ci-build       Build for CI/CD (release + tests)"
	@echo ""
	@echo "$(YELLOW)Testing:$(NC)"
	@echo "  make test           Run library tests"
	@echo "  make test-verbose   Run tests with output"
	@echo ""
	@echo "$(YELLOW)Code Quality:$(NC)"
	@echo "  make fmt            Format code (cargo fmt)"
	@echo "  make lint           Lint code (cargo clippy)"
	@echo "  make check          Check without compiling full binary"
	@echo ""
	@echo "$(YELLOW)Running:$(NC)"
	@echo "  make run            Run debug build"
	@echo "  make run-release    Run release build"
	@echo ""
	@echo "$(YELLOW)Packaging:$(NC)"
	@echo "  make package-linux   Create Linux package (.tar.gz)"
	@echo "  make package-macos   Create macOS package (.dmg + .zip)"
	@echo "  make package-windows Create Windows package (.zip + .exe)"
	@echo "  make package-all     Create all packages"
	@echo ""
	@echo "$(YELLOW)Maintenance:$(NC)"
	@echo "  make version        Show Rust version"
	@echo "  make clean          Remove build artifacts"
	@echo "  make audio-build    Build with audio support (Linux)"

version:
	rustc --version
	$(CARGO) --version

build:
	@echo "$(GREEN)Building (debug)...$(NC)"
	cd $(RP_DIR) && $(CARGO) build

release:
	@echo "$(GREEN)Building (release)...$(NC)"
	cd $(RP_DIR) && $(CARGO) build --release

check:
	@echo "$(GREEN)Checking code...$(NC)"
	cd $(RP_DIR) && $(CARGO) check

run: build
	@echo "$(GREEN)Running (debug)...$(NC)"
	cd $(RP_DIR) && $(CARGO) run

run-release: release
	@echo "$(GREEN)Running (release)...$(NC)"
	cd $(RP_DIR) && $(CARGO) run --release

test:
	@echo "$(GREEN)Running tests...$(NC)"
	cd $(RP_DIR) && $(CARGO) test --lib

test-verbose:
	@echo "$(GREEN)Running tests (verbose)...$(NC)"
	cd $(RP_DIR) && $(CARGO) test --lib -- --nocapture

fmt:
	@echo "$(GREEN)Formatting code...$(NC)"
	cd $(RP_DIR) && $(CARGO) fmt

lint:
	@echo "$(GREEN)Running clippy...$(NC)"
	cd $(RP_DIR) && $(CARGO) clippy -- -D warnings

audio-build:
	@echo "$(GREEN)Building with audio support...$(NC)"
	cd $(RP_DIR) && $(CARGO) build --release --features audio

ci-build: check test release
	@echo "$(GREEN)CI build complete!$(NC)"

package-linux: release
	@echo "$(GREEN)Creating Linux package...$(NC)"
	./scripts/package.sh linux

package-macos: release
	@echo "$(GREEN)Creating macOS package...$(NC)"
	./scripts/package.sh macos

package-windows: release
	@echo "$(GREEN)Creating Windows package...$(NC)"
	./scripts/package.sh windows

package-all: release
	@echo "$(GREEN)Creating all packages...$(NC)"
	./scripts/package.sh linux
ifeq ($(shell uname -s),Darwin)
	./scripts/package.sh macos
endif
ifeq ($(shell uname -s),Linux)
	@echo "$(YELLOW)Skipping macOS/Windows packages (run on macOS/Windows to create)$(NC)"
endif

clean:
	@echo "$(GREEN)Cleaning build artifacts...$(NC)"
	cd $(RP_DIR) && $(CARGO) clean
	rm -rf dist/
	@echo "$(RED)Build artifacts removed.$(NC)"

# Development helpers
watch:
	@echo "$(GREEN)Watching for changes...$(NC)"
	cd $(RP_DIR) && $(CARGO) watch -x build

doc:
	@echo "$(GREEN)Building documentation...$(NC)"
	cd $(RP_DIR) && $(CARGO) doc --open

# CI targets
.PHONY: ci-check ci-test ci-build-all
ci-check:
	cd $(RP_DIR) && $(CARGO) check
	cd $(RP_DIR) && $(CARGO) clippy --all-targets -- -D warnings

ci-test:
	cd $(RP_DIR) && $(CARGO) test --lib
	cd $(RP_DIR) && $(CARGO) test --lib -- --nocapture

ci-build-all: ci-check ci-test release
	@echo "$(GREEN)CI build all complete!$(NC)"
