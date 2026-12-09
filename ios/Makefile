SIM ?= platform=iOS Simulator,name=iPhone 16

.PHONY: gen build test clean

gen:
	xcodegen generate

build: gen
	xcodebuild build -project LogLens.xcodeproj -scheme LogLens \
		-destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO

test: gen
	xcodebuild test -project LogLens.xcodeproj -scheme LogLens -destination '$(SIM)'

clean:
	rm -rf LogLens.xcodeproj build DerivedData
