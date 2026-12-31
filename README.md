# MOSTASH SERVER iOS wrapper

This is a native SwiftUI + WKWebView shell for the hosted MOSTASH server. It opens `https://mostashsrv-ky8ow4ai.manus.space/` (the server root), keeps normal website cookies/session data using WKWebsiteDataStore.default(), and includes back/reload controls.

## Build
- Open `MostashServer.xcodeproj` in Xcode on macOS.
- Select a physical iOS device or Any iOS Device (arm64).
- Build with signing disabled, or run the included GitHub Actions workflow (`Build unsigned MOSTASH SERVER IPA`).
- The workflow packages an unsigned IPA as an artifact.

Bundle ID: `com.mostash.server`
Minimum iOS: 15.0

An unsigned IPA cannot be installed on a standard iPhone as-is. Sign it with a method you control before installation. This wrapper does not bundle the server backend; it loads the hosted website.
