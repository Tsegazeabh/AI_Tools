# App Signing Checklist for Google Play Console

Use this checklist to ensure your app is properly configured for Google Play Console publishing.

## Pre-Build Checklist

- [ ] **Keystore Created**
  - [ ] Keystore file generated using `keytool` or helper script
  - [ ] Keystore file location documented
  - [ ] Keystore backed up in secure location(s)
  - [ ] Keystore password stored securely (password manager)

- [ ] **key.properties Configured**
  - [ ] `android/key.properties` file created from template
  - [ ] All fields filled in correctly:
    - [ ] `storePassword` - Keystore password
    - [ ] `keyPassword` - Key password
    - [ ] `keyAlias` - Key alias (usually "upload")
    - [ ] `storeFile` - Path to keystore file
  - [ ] File NOT committed to git (verify in `.gitignore`)

- [ ] **Version Information**
  - [ ] `pubspec.yaml` version updated
  - [ ] Version code incremented for new release
  - [ ] Version name follows semantic versioning

## Build Checklist

- [ ] **Release Build Successful**
  - [ ] `flutter build appbundle --release` completes without errors
  - [ ] App bundle created at: `build/app/outputs/bundle/release/app-release.aab`
  - [ ] App bundle size is reasonable (< 150MB recommended)

- [ ] **Signing Verification**
  - [ ] Build uses release signing config (check build output)
  - [ ] No "debug signing" warnings in build log
  - [ ] App bundle is properly signed

- [ ] **Testing**
  - [ ] Release APK tested on physical device
  - [ ] All features work correctly
  - [ ] No crashes or critical bugs
  - [ ] Performance is acceptable

## Google Play Console Checklist

- [ ] **App Information**
  - [ ] App name set
  - [ ] Short description (80 chars max)
  - [ ] Full description (4000 chars max)
  - [ ] App icon uploaded (512x512)
  - [ ] Feature graphic uploaded (1024x500)
  - [ ] Screenshots uploaded (minimum 2, recommended 8)

- [ ] **Required Sections**
  - [ ] Privacy Policy URL added
  - [ ] Content Rating completed
  - [ ] Data Safety information filled
  - [ ] App Access information provided
  - [ ] Target audience specified

- [ ] **Release**
  - [ ] App bundle uploaded
  - [ ] Release notes added
  - [ ] Version code matches `pubspec.yaml`
  - [ ] All required sections completed
  - [ ] App submitted for review

## Security Checklist

- [ ] Keystore file backed up (multiple locations)
- [ ] Keystore passwords stored securely
- [ ] `key.properties` NOT in version control
- [ ] Keystore file NOT in version control
- [ ] `.gitignore` includes keystore files
- [ ] Team members have access to keystore (if applicable)

## Post-Publishing Checklist

- [ ] App approved and published
- [ ] App appears in Play Store
- [ ] Download and install works
- [ ] User feedback monitored
- [ ] Crash reports reviewed
- [ ] Next version planned

## Common Issues & Solutions

### Issue: "Keystore file not found"
**Solution:** Check `storeFile` path in `key.properties`. Use relative path from `android/` or absolute path.

### Issue: "Wrong password"
**Solution:** Verify passwords in `key.properties` match keystore creation passwords.

### Issue: "Alias not found"
**Solution:** Ensure `keyAlias` in `key.properties` matches the alias used when creating keystore.

### Issue: Build uses debug signing
**Solution:** Verify `key.properties` exists and is properly formatted. Check build logs for errors.

### Issue: ProGuard errors
**Solution:** Review `proguard-rules.pro` and add missing rules for your dependencies.

## Version Management

Before each release:
1. Update `version` in `pubspec.yaml`
2. Increment `build_number` (the number after `+`)
3. Update `version_name` if needed (the number before `+`)

Example:
```yaml
version: 1.0.0+1  # First release
version: 1.0.1+2  # Bug fix release
version: 1.1.0+3  # Minor feature release
version: 2.0.0+4  # Major release
```

## Quick Commands

```bash
# Generate keystore
cd android && ./generate_keystore.sh  # Linux/Mac
cd android && generate_keystore.bat   # Windows

# Build release bundle
flutter build appbundle --release

# Build release APK (for testing)
flutter build apk --release

# Verify signing
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab
```

## Support Resources

- [Flutter Deployment Guide](https://docs.flutter.dev/deployment/android)
- [Google Play Console Help](https://support.google.com/googleplay/android-developer)
- [Android App Signing](https://developer.android.com/studio/publish/app-signing)


