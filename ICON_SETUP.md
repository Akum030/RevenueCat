# App Icon Instructions

## Quick Icon Setup

Since we cannot generate images programmatically, here's how to add a proper app icon:

### Option 1: Use a Free Icon Generator (Recommended)
1. Go to https://www.appicon.co/ or https://icon.kitchen/
2. Choose a design with:
   - Primary color: Blue (#2196F3)
   - Icon symbol: Trending up arrow or chart
   - App name: InvestPulse
3. Download the generated icon pack
4. Replace the default Flutter icons in:
   - `android/app/src/main/res/mipmap-*/ic_launcher.png`
   - `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

### Option 2: Use flutter_launcher_icons (Automated)
1. Create a 1024x1024px icon and save it as `assets/icon/app_icon.png`
2. Run: `flutter pub get`
3. Run: `flutter pub run flutter_launcher_icons`
4. Rebuild the app

### Current Icon
The app currently uses the default Flutter icon. Please replace it with a custom icon before release!

## Design Suggestions
- **Colors**: Blue gradient (light to dark)
- **Symbol**: Upward trending arrow or pie chart
- **Style**: Modern, minimal, professional
- **Text**: Optional "IP" or pulse wave symbol
