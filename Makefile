# speed. The app is generated with XcodeGen and built with xcodebuild.

CONFIG := Debug
XCODEBUILD := xcodebuild -project speed.xcodeproj -scheme speed -derivedDataPath build/DerivedData \
	-destination 'platform=macOS,arch=arm64' -quiet
APP := build/DerivedData/Build/Products/$(CONFIG)/speed.app

# Sign local builds with the team identity, so the login item survives rebuilds. IDENTITY=- for ad-hoc.
IDENTITY ?= Developer ID Application

.PHONY: all generate build test run clean

all: test build

# Generate speed.xcodeproj from project.yml (not in git).
generate:
	xcodegen generate --quiet

build: generate
	$(XCODEBUILD) -configuration $(CONFIG) CODE_SIGNING_ALLOWED=NO build
	scripts/sign-app.sh "$(APP)" "$(IDENTITY)"

test: generate
	$(XCODEBUILD) -configuration Debug CODE_SIGNING_ALLOWED=NO test

# Build and launch. Quit a running instance first: `open` would only re-activate it.
run: build
	@killall speed 2>/dev/null && sleep 1 || true
	open "$(APP)"

clean:
	rm -rf speed.xcodeproj build
