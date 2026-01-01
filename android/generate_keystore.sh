#!/bin/bash

# Script to generate a keystore for Android app signing
# Usage: ./generate_keystore.sh

echo "=========================================="
echo "Android Keystore Generator"
echo "=========================================="
echo ""
echo "This script will help you create a keystore for signing your Android app."
echo "IMPORTANT: Keep the keystore file and passwords safe!"
echo ""

# Default values
KEYSTORE_NAME="upload-keystore.jks"
KEYSTORE_PATH="app/$KEYSTORE_NAME"
KEY_ALIAS="upload"
VALIDITY_DAYS=10000

echo "Default configuration:"
echo "  Keystore file: $KEYSTORE_PATH"
echo "  Key alias: $KEY_ALIAS"
echo "  Validity: $VALIDITY_DAYS days"
echo ""

read -p "Do you want to use default values? (y/n): " use_default

if [ "$use_default" != "y" ]; then
    read -p "Enter keystore filename (default: $KEYSTORE_NAME): " custom_name
    if [ ! -z "$custom_name" ]; then
        KEYSTORE_NAME="$custom_name"
        KEYSTORE_PATH="app/$KEYSTORE_NAME"
    fi
    
    read -p "Enter key alias (default: $KEY_ALIAS): " custom_alias
    if [ ! -z "$custom_alias" ]; then
        KEY_ALIAS="$custom_alias"
    fi
fi

echo ""
echo "Generating keystore..."
echo "You will be prompted to enter:"
echo "  - Keystore password (create a strong password)"
echo "  - Key password (can be same as keystore password)"
echo "  - Your name and organizational information"
echo ""

keytool -genkey -v \
    -keystore "$KEYSTORE_PATH" \
    -keyalg RSA \
    -keysize 2048 \
    -validity $VALIDITY_DAYS \
    -alias "$KEY_ALIAS"

if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo "✅ Keystore created successfully!"
    echo "=========================================="
    echo ""
    echo "Next steps:"
    echo "1. Copy key.properties.template to key.properties:"
    echo "   cp key.properties.template key.properties"
    echo ""
    echo "2. Edit key.properties and fill in:"
    echo "   storeFile=$KEYSTORE_PATH"
    echo "   keyAlias=$KEY_ALIAS"
    echo "   storePassword=YOUR_KEYSTORE_PASSWORD"
    echo "   keyPassword=YOUR_KEY_PASSWORD"
    echo ""
    echo "3. Build your release bundle:"
    echo "   flutter build appbundle --release"
    echo ""
    echo "⚠️  IMPORTANT: Backup your keystore file and passwords!"
    echo "   Location: $(pwd)/$KEYSTORE_PATH"
else
    echo ""
    echo "❌ Failed to create keystore. Please check the error messages above."
    exit 1
fi


