# Quick Start: Google Play Store Publishing

## 5-Minute Setup

### 1. Generate Keystore (One-time)

**Windows:**
```cmd
cd android
generate_keystore.bat
```

**Linux/Mac:**
```bash
cd android
chmod +x generate_keystore.sh
./generate_keystore.sh
```

**Or manually:**
```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### 2. Configure key.properties

```bash
# Copy template
cp android/key.properties.template android/key.properties

# Edit android/key.properties and fill in:
# storePassword=YOUR_PASSWORD
# keyPassword=YOUR_PASSWORD
# keyAlias=upload
# storeFile=app/upload-keystore.jks
```

### 3. Build Release Bundle

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### 4. Upload to Google Play Console

1. Go to [Google Play Console](https://play.google.com/console)
2. Create app → Fill in details
3. Production → Create new release → Upload `.aab` file
4. Complete required sections (Privacy Policy, Content Rating, etc.)
5. Submit for review

## Important Files

- ✅ `android/key.properties` - Your keystore config (DO NOT COMMIT)
- ✅ `android/app/upload-keystore.jks` - Your keystore file (DO NOT COMMIT)
- ✅ `android/app/build.gradle.kts` - Already configured for signing
- ✅ `android/app/proguard-rules.pro` - Code obfuscation rules

## Security Checklist

- [ ] Keystore backed up in secure location
- [ ] Passwords stored in password manager
- [ ] `key.properties` NOT committed to git
- [ ] Keystore file NOT committed to git

## Version Management

Update `pubspec.yaml` before each release:
```yaml
version: 1.0.1+2  # Increment both numbers
```

For detailed instructions, see `GOOGLE_PLAY_SETUP.md`


