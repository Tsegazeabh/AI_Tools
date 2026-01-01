# Google Play Console Setup Guide

This guide will help you configure your Flutter app for signing and publishing to Google Play Console.

## Prerequisites

- Java JDK 17 or higher installed
- Flutter SDK installed and configured
- Google Play Console account (one-time $25 registration fee)
- Android Studio (optional, but recommended)

## Step 1: Generate a Keystore

You need to create a keystore file to sign your app. This keystore is critical - **keep it safe and backed up!**

### Option A: Using Command Line (Recommended)

1. Open a terminal/command prompt in your project root directory.

2. Run the following command (replace the values with your own):

```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Important values to remember:**
- **Keystore file**: `android/app/upload-keystore.jks`
- **Key alias**: `upload` (or your chosen alias)
- **Validity**: 10000 days (recommended for long-term use)
- **Password**: Create a strong password and save it securely

3. You'll be prompted to enter:
   - Keystore password (create a strong password)
   - Key password (can be same as keystore password)
   - Your name and organizational information
   - Confirm the information

### Option B: Using Android Studio

1. Open Android Studio
2. Go to **Build** → **Generate Signed Bundle / APK**
3. Select **Android App Bundle**
4. Click **Create new...** to create a new keystore
5. Fill in the keystore information
6. Save the keystore file in `android/app/` directory

## Step 2: Configure key.properties

1. Copy the template file:
   ```bash
   cp android/key.properties.template android/key.properties
   ```

2. Edit `android/key.properties` and fill in your keystore information:

```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=upload-keystore.jks
```

**Important Notes:**
- If your keystore file is in `android/app/`, use just the filename: `upload-keystore.jks`
- If your keystore is elsewhere, use the full path: `C:/path/to/your/keystore.jks`
- **NEVER commit `key.properties` to version control!** It's already in `.gitignore`

## Step 3: Verify Build Configuration

The `android/app/build.gradle.kts` file is already configured to:
- Read from `key.properties`
- Use release signing config for release builds
- Enable code shrinking and obfuscation for release builds
- Fall back to debug signing if keystore is not found

## Step 4: Build Release App Bundle

To build a release app bundle for Google Play:

```bash
flutter build appbundle --release
```

The output will be at: `build/app/outputs/bundle/release/app-release.aab`

## Step 5: Build Release APK (Optional)

If you need an APK instead of an App Bundle:

```bash
flutter build apk --release
```

The output will be at: `build/app/outputs/flutter-apk/app-release.apk`

**Note:** Google Play prefers App Bundles (.aab) as they are optimized for different device configurations.

## Step 6: Google Play Console Setup

### 6.1 Create App in Google Play Console

1. Go to [Google Play Console](https://play.google.com/console)
2. Click **Create app**
3. Fill in:
   - App name: "AI Tools" (or your preferred name)
   - Default language: English (or your preferred)
   - App or game: App
   - Free or paid: Free (or Paid)
   - Declarations: Accept terms

### 6.2 App Information

1. Go to **Store presence** → **Main store listing**
2. Fill in:
   - App name
   - Short description (80 characters max)
   - Full description (4000 characters max)
   - Screenshots (required)
   - Feature graphic (1024 x 500)
   - App icon (512 x 512)

### 6.3 Content Rating

1. Go to **Content rating**
2. Complete the questionnaire
3. Submit for rating

### 6.4 Privacy Policy

1. Go to **Policy** → **Privacy policy**
2. Add a URL to your privacy policy (required)
3. You can host it on GitHub Pages, your website, or use a privacy policy generator

### 6.5 App Access

1. Go to **App access**
2. If your app requires login, select appropriate options
3. For this app, select "Some features require sign-in"

### 6.6 Data Safety

1. Go to **Data safety**
2. Fill in information about:
   - Data collection
   - Data sharing
   - Security practices
   - Data deletion

### 6.7 Upload Release

1. Go to **Production** (or **Internal testing** / **Closed testing** for testing)
2. Click **Create new release**
3. Upload your `.aab` file (from Step 4)
4. Add release notes
5. Review and roll out

## Step 7: Version Management

Update version in `pubspec.yaml`:

```yaml
version: 1.0.0+1
```

Format: `version_name+build_number`
- `version_name`: User-visible version (e.g., 1.0.0)
- `build_number`: Version code for Google Play (must increment for each release)

**Important:** Each new release must have a higher `build_number` than the previous release.

## Security Best Practices

1. **Backup your keystore**: Store it in multiple secure locations
   - Use a password manager
   - Store in encrypted cloud storage
   - Keep physical backups in secure locations

2. **Never commit sensitive files**:
   - `key.properties` (already in `.gitignore`)
   - `*.jks` or `*.keystore` files (already in `.gitignore`)

3. **Use strong passwords**: 
   - Keystore password should be at least 16 characters
   - Use a mix of uppercase, lowercase, numbers, and symbols

4. **Document your keystore information**:
   - Store in a secure password manager
   - Include: file location, alias, passwords, validity period

## Troubleshooting

### Error: "key.properties not found"
- Make sure you've created `android/key.properties` from the template
- Verify the file path is correct

### Error: "Keystore file not found"
- Check the `storeFile` path in `key.properties`
- Use relative path from `android/` directory or absolute path

### Error: "Wrong password"
- Double-check your keystore password and key password
- Ensure there are no extra spaces in `key.properties`

### Error: "Alias not found"
- Verify the `keyAlias` in `key.properties` matches the alias used when creating the keystore

### Build fails with ProGuard errors
- Check `android/app/proguard-rules.pro` for any missing rules
- You can temporarily disable ProGuard by setting `isMinifyEnabled = false` in `build.gradle.kts`

## Testing Release Build

Before uploading to Google Play, test your release build:

```bash
# Build release APK for testing
flutter build apk --release

# Install on connected device
flutter install --release
```

Or manually install:
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

## Additional Resources

- [Flutter App Signing Documentation](https://docs.flutter.dev/deployment/android#signing-the-app)
- [Google Play Console Help](https://support.google.com/googleplay/android-developer)
- [Android App Bundle Guide](https://developer.android.com/guide/app-bundle)
- [ProGuard Documentation](https://www.guardsquare.com/manual/configuration/usage)

## Checklist Before Publishing

- [ ] Keystore created and backed up securely
- [ ] `key.properties` configured (not committed to git)
- [ ] App bundle built successfully (`flutter build appbundle --release`)
- [ ] Release build tested on device
- [ ] App information filled in Google Play Console
- [ ] Screenshots and graphics uploaded
- [ ] Privacy policy URL added
- [ ] Content rating completed
- [ ] Data safety information filled
- [ ] Version number incremented in `pubspec.yaml`
- [ ] Release notes prepared

## Support

If you encounter issues:
1. Check the troubleshooting section above
2. Review Flutter and Android documentation
3. Check Google Play Console help center
4. Verify all configuration files are correct


