# PatternQuest (DSAConqueror)

A SwiftUI app with interactive DSA levels:
- Pattern Recognition
- Two Sum challenge
- Sliding Window visual demo

## Run locally (macOS)

### Prerequisites
- macOS
- Xcode 16+

### Steps
1. Open `DSAConqueror.xcodeproj` in Xcode.
2. Select the `DSAConqueror` scheme.
3. Choose an iOS Simulator device (for example, iPhone 16).
4. Press **Run**.

## Build from command line (macOS)

```bash
xcodebuild \
  -project DSAConqueror.xcodeproj \
  -scheme DSAConqueror \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## CI

GitHub Actions workflow: `.github/workflows/ios-build.yml`

It runs on push/PR to `main` and can also be triggered manually.
