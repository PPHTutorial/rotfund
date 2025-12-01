# Splash Screen Assets

## Required File

Place your high-resolution splash screen logo here:

- **File**: `splash_logo.png`
- **Size**: 1024x1024 minimum (2048x2048 recommended)
- **Format**: PNG with transparency
- **Aspect Ratio**: 1:1 (square) or can be rectangular

## Design Guidelines

1. **Size**: Minimum 1024x1024, recommended 2048x2048
2. **Format**: PNG with alpha channel (transparency)
3. **Content**: Your app logo (can be same as icon or different)
4. **Positioning**: Will be centered on splash screen
5. **Background**: Configured in pubspec.yaml (#FB7030)

## After Adding Splash Logo

Run:
```bash
flutter pub run flutter_native_splash:create
```

This will generate high-resolution splash screens for all platforms.

