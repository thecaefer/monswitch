BINARY_NAME  := monswitch
APP_NAME     := Monswitch
BUILD_DIR    := .build
APP_BUNDLE   := $(APP_NAME).app
INSTALL_DIR  := $(HOME)/Applications

SDK          := $(shell xcrun --sdk macosx --show-sdk-path)
SWIFTC       := $(shell xcrun --find swiftc)
SOURCES      := $(wildcard Sources/monswitch/*.swift)
TARGET       := x86_64-apple-macosx11.0

.PHONY: all build bundle install clean uninstall run

all: bundle

build: $(BUILD_DIR)/$(BINARY_NAME)

$(BUILD_DIR)/$(BINARY_NAME): $(SOURCES)
	@mkdir -p "$(BUILD_DIR)"
	@echo "→ Kompiliere $(BINARY_NAME)..."
	$(SWIFTC) $(SOURCES) \
	  -target $(TARGET) \
	  -sdk "$(SDK)" \
	  -framework AppKit \
	  -framework CoreGraphics \
	  -framework Foundation \
	  -O \
	  -o "$(BUILD_DIR)/$(BINARY_NAME)"
	@echo "✓ Binary fertig"

bundle: build
	@echo "→ Erstelle $(APP_BUNDLE)..."
	@rm -rf "$(APP_BUNDLE)"
	@mkdir -p "$(APP_BUNDLE)/Contents/MacOS"
	@mkdir -p "$(APP_BUNDLE)/Contents/Resources"
	@cp "$(BUILD_DIR)/$(BINARY_NAME)" "$(APP_BUNDLE)/Contents/MacOS/$(BINARY_NAME)"
	@cp "Resources/Info.plist" "$(APP_BUNDLE)/Contents/Info.plist"
	@echo "✓ $(APP_BUNDLE) fertig"

install: bundle
	@echo "→ Installiere nach $(INSTALL_DIR)/..."
	@mkdir -p "$(INSTALL_DIR)"
	@rm -rf "$(INSTALL_DIR)/$(APP_BUNDLE)"
	@cp -R "$(APP_BUNDLE)" "$(INSTALL_DIR)/$(APP_BUNDLE)"
	@echo "✓ Installiert: $(INSTALL_DIR)/$(APP_BUNDLE)"
	@echo "  Starten mit: open '$(INSTALL_DIR)/$(APP_BUNDLE)'"

run: build
	"$(BUILD_DIR)/$(BINARY_NAME)"

clean:
	@rm -rf "$(BUILD_DIR)" "$(APP_BUNDLE)"
	@echo "✓ Aufgeräumt"

uninstall:
	@launchctl unload "$(HOME)/Library/LaunchAgents/com.monswitch.app.plist" 2>/dev/null || true
	@rm -f "$(HOME)/Library/LaunchAgents/com.monswitch.app.plist"
	@rm -rf "$(INSTALL_DIR)/$(APP_BUNDLE)"
	@echo "✓ $(APP_NAME) deinstalliert"
