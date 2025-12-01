# App Icon Source

## Required File

Place your high-resolution app icon here:

- **File**: `app_icon.png`
- **Size**: 1024x1024 minimum (2048x2048 recommended)
- **Format**: PNG with transparency
- **Aspect Ratio**: 1:1 (square)

## Design Guidelines

1. **Size**: Minimum 1024x1024, recommended 2048x2048
2. **Format**: PNG with alpha channel (transparency)
3. **Content**: Your app logo/icon
4. **Safe Zone**: Keep important content in center 80%
5. **Colors**: Use brand colors (#FB7030 primary)

## After Adding Icon

Run:
```bash
flutter pub run flutter_launcher_icons
```

This will generate all required icon sizes for Android, iOS, Web, Windows, macOS, and Linux.

