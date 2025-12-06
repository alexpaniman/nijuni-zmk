BOARDS := nice_nano_v2 seeeduino_xiao_ble
CMD := podman
IMAGE := zmkfirmware/zmk-build-arm:stable
WORKSPACE := $(PWD)

# Define all shield/board combinations
SHIELDS_NICE_NANO := corne_peripheral_left corne_peripheral_right corne_central_left corne_central_dongle settings_reset
SHIELDS_XIAO := corne_central_dongle settings_reset

.PHONY: all clean clean-all init help
.PHONY: nice-nano-all xiao-all settings-reset-all
.PHONY: list-targets

# Build everything (matches GitHub Actions output)
all: nice-nano-all xiao-all

# Build all nice!nano variants
nice-nano-all: $(addprefix build-nice-nano-,$(SHIELDS_NICE_NANO))

# Build all Seeeduino XIAO variants
xiao-all: $(addprefix build-xiao-,$(SHIELDS_XIAO))

# Build all settings_reset variants
settings-reset-all: build-nice-nano-settings_reset build-xiao-settings_reset

init:
	@if [ ! -d ".west" ]; then \
		echo "→ Initializing west workspace..."; \
		$(CMD) run --rm \
			-v $(WORKSPACE):/workspace:z \
			-w /workspace \
			$(IMAGE) \
			sh -c "west init -l config && west update && west zephyr-export"; \
		echo "✓ Workspace initialized"; \
	fi

# Generic build rule for nice!nano
build-nice-nano-%: init
	@mkdir -p firmware build
	@echo "→ Building $* for nice_nano_v2..."
	$(CMD) run --rm \
		-v $(WORKSPACE):/workspace:z \
		-w /workspace \
		$(IMAGE) \
		sh -c "cd zmk/app && \
		west zephyr-export && \
		west build --pristine -d /workspace/build/$(subst _,-,$*)-nice-nano -b nice_nano_v2 -- \
			-DSHIELD=$* \
			-DZMK_CONFIG=/workspace/config && \
		cp /workspace/build/$(subst _,-,$*)-nice-nano/zephyr/zmk.uf2 /workspace/firmware/$*-nice_nano_v2-zmk.uf2"
	@echo "✓ Built: firmware/$*-nice_nano_v2-zmk.uf2"

# Generic build rule for Seeeduino XIAO
build-xiao-%: init
	@mkdir -p firmware build
	@echo "→ Building $* for seeeduino_xiao_ble..."
	$(CMD) run --rm \
		-v $(WORKSPACE):/workspace:z \
		-w /workspace \
		$(IMAGE) \
		sh -c "cd zmk/app && \
		west zephyr-export && \
		west build --pristine -d /workspace/build/$(subst _,-,$*)-xiao -b seeeduino_xiao_ble -- \
			-DSHIELD=$* \
			-DZMK_CONFIG=/workspace/config && \
		cp /workspace/build/$(subst _,-,$*)-xiao/zephyr/zmk.uf2 /workspace/firmware/$*-seeeduino_xiao_ble-zmk.uf2"
	@echo "✓ Built: firmware/$*-seeeduino_xiao_ble-zmk.uf2"

# Individual targets for easier access
.PHONY: peripheral-left peripheral-right central-left central-dongle central-dongle-xiao settings-reset

peripheral-left: build-nice-nano-corne_peripheral_left
peripheral-right: build-nice-nano-corne_peripheral_right
central-left: build-nice-nano-corne_central_left
central-dongle: build-nice-nano-corne_central_dongle
central-dongle-xiao: build-xiao-corne_central_dongle
settings-reset: build-nice-nano-settings_reset build-xiao-settings_reset

clean:
	rm -rf build firmware

clean-all:
	rm -rf build firmware .west modules tools zephyr bootloader zmk

list-targets:
	@echo "Available firmware builds:"
	@echo ""
	@echo "nice_nano_v2:"
	@for shield in $(SHIELDS_NICE_NANO); do \
		echo "  - $$shield-nice_nano_v2-zmk.uf2"; \
	done
	@echo ""
	@echo "seeeduino_xiao_ble:"
	@for shield in $(SHIELDS_XIAO); do \
		echo "  - $$shield-seeeduino_xiao_ble-zmk.uf2"; \
	done

help:
	@echo "ZMK Build System - Replicates GitHub Actions"
	@echo ""
	@echo "Main targets:"
	@echo "  make all                - Build all variants (7 files, matches GitHub Actions)"
	@echo "  make nice-nano-all      - Build all nice!nano variants (5 files)"
	@echo "  make xiao-all           - Build all Seeeduino XIAO variants (2 files)"
	@echo "  make settings-reset-all - Build settings_reset for both boards"
	@echo ""
	@echo "Individual shield targets:"
	@echo "  make peripheral-left    - corne_peripheral_left-nice_nano_v2-zmk.uf2"
	@echo "  make peripheral-right   - corne_peripheral_right-nice_nano_v2-zmk.uf2"
	@echo "  make central-left       - corne_central_left-nice_nano_v2-zmk.uf2"
	@echo "  make central-dongle     - corne_central_dongle-nice_nano_v2-zmk.uf2"
	@echo "  make central-dongle-xiao - corne_central_dongle-seeeduino_xiao_ble-zmk.uf2"
	@echo "  make settings-reset     - settings_reset for both boards"
	@echo ""
	@echo "Individual shield/board combinations:"
	@echo "  make build-nice-nano-corne_peripheral_left"
	@echo "  make build-nice-nano-corne_peripheral_right"
	@echo "  make build-nice-nano-corne_central_left"
	@echo "  make build-nice-nano-corne_central_dongle"
	@echo "  make build-nice-nano-settings_reset"
	@echo "  make build-xiao-corne_central_dongle"
	@echo "  make build-xiao-settings_reset"
	@echo ""
	@echo "Maintenance:"
	@echo "  make clean       - Remove build artifacts"
	@echo "  make clean-all   - Remove everything including west cache"
	@echo "  make list-targets - List all firmware files that will be built"
	@echo ""
	@echo "Expected output (7 files):"
	@echo "  firmware/"
	@echo "    ├── corne_peripheral_left-nice_nano_v2-zmk.uf2"
	@echo "    ├── corne_peripheral_right-nice_nano_v2-zmk.uf2"
	@echo "    ├── corne_central_left-nice_nano_v2-zmk.uf2"
	@echo "    ├── corne_central_dongle-nice_nano_v2-zmk.uf2"
	@echo "    ├── corne_central_dongle-seeeduino_xiao_ble-zmk.uf2"
	@echo "    ├── settings_reset-nice_nano_v2-zmk.uf2"
	@echo "    └── settings_reset-seeeduino_xiao_ble-zmk.uf2"
