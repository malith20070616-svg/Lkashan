# Wallpaper Shop — Build & Download Android APK

This project includes both:
1. **Installable Web App (PWA)** — root files (`index.html`, `app.js`, `index.css`, `manifest.webmanifest`, `sw.js`). Open in Chrome on Android and tap **Install App** (or *Add to Home screen*).
2. **Native Flutter Android App** (`flutter_app/`) — ready to build into a downloadable `.apk` automatically on GitHub Actions via `.github/workflows/build-apk.yml`.

## How to Build & Download the APK

1. Push this repository to GitHub (on the `main` branch).
2. Open the **Actions** tab on GitHub.
3. Select **Build Flutter Release APK** (runs automatically on push, or click **Run workflow**).
4. Once the build finishes, scroll to **Artifacts** and download **`wallpaper-shop-release-apk`**.
5. Unzip it to get `app-release.apk` and install it on your Android phone.
