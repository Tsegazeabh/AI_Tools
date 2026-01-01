# Keystore Setup Instructions

## Quick Start

1. **Generate a keystore** (one-time setup):
   ```bash
   keytool -genkey -v -keystore app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. **Create key.properties**:
   ```bash
   cp key.properties.template key.properties
   ```

3. **Edit key.properties** with your keystore information:
   ```properties
   storePassword=YOUR_KEYSTORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=app/upload-keystore.jks
   ```

4. **Build release bundle**:
   ```bash
   flutter build appbundle --release
   ```

## Important Security Notes

- ⚠️ **NEVER commit `key.properties` or `*.jks` files to version control**
- ✅ These files are already in `.gitignore`
- 🔒 Store your keystore password securely (password manager recommended)
- 💾 **Backup your keystore file** - if you lose it, you cannot update your app on Google Play!

## Keystore File Location

The keystore file should be placed in one of these locations:
- `android/app/upload-keystore.jks` (recommended)
- Any secure location on your computer

If using a different location, use the full absolute path in `key.properties`.

## Troubleshooting

- **File not found**: Check the `storeFile` path in `key.properties`
- **Wrong password**: Verify passwords match what you used when creating the keystore
- **Alias not found**: Ensure `keyAlias` matches the alias used during keystore creation

For detailed instructions, see `GOOGLE_PLAY_SETUP.md` in the project root.


