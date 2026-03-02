# From Xcode to TestFlight — Quick Reference

## 1. Prerequisites
- Install **Xcode** from the Mac App Store
- Register at [developer.apple.com](https://developer.apple.com) ($99/year for App Store distribution)
- Sign into Xcode → **Settings → Accounts** with your Apple ID

## 2. Find Your Team ID
- [developer.apple.com/account](https://developer.apple.com/account) → **Membership Details** → Team ID (10-char string)

## 3. Project Setup
- Set `DEVELOPMENT_TEAM` in your Xcode project build settings (both Debug and Release)
- Set `CODE_SIGN_STYLE = Automatic`
- Add `ITSAppUsesNonExemptEncryption = NO` in Info.plist (if no custom encryption) to skip the compliance step on every build
- Provide a 1024x1024 PNG app icon in the asset catalog

## 4. Register on App Store Connect
1. [developer.apple.com](https://developer.apple.com) → Certificates, IDs & Profiles → **Identifiers** → register your Bundle ID
2. [appstoreconnect.apple.com](https://appstoreconnect.apple.com) → **My Apps → +** → New App → select platform, name, bundle ID, SKU

## 5. Archive & Upload
```bash
# Archive
xcodebuild -project MyApp.xcodeproj -scheme MyApp \
  -configuration Release \
  -archivePath build/MyApp.xcarchive archive \
  -allowProvisioningUpdates

# ExportOptions.plist
cat > build/ExportOptions.plist <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>app-store-connect</string>
  <key>teamID</key><string>YOUR_TEAM_ID</string>
  <key>signingStyle</key><string>automatic</string>
  <key>destination</key><string>upload</string>
</dict>
</plist>
EOF

# Upload
xcodebuild -exportArchive \
  -archivePath build/MyApp.xcarchive \
  -exportOptionsPlist build/ExportOptions.plist \
  -exportPath build/export \
  -allowProvisioningUpdates
```

## 6. TestFlight Distribution
1. Wait for Apple to process the build (5–15 min, email notification)
2. **Internal testers**: TestFlight → Internal Testing → create group → add testers (must be App Store Connect team members with access to the app)
3. **External testers**: TestFlight → External Testing → create group → add build (triggers Beta App Review) → invite by email or enable **Public Link**

## Common Gotchas
- **Missing Compliance**: add `ITSAppUsesNonExemptEncryption = NO` to Info.plist
- **Missing app icon**: must be exactly 1024x1024 PNG in the asset catalog
- **Testers not showing**: check Users and Access → ensure they have access to the app (not limited to other apps only)
- **Bump build number** (`CURRENT_PROJECT_VERSION`) for each upload — App Store Connect rejects duplicate build numbers
