# fclairamb's Umbrel community app store

An [Umbrel community app store](https://github.com/getumbrel/umbrel-community-app-store) that carries [SolidPing](https://github.com/fclairamb/solidping), an open source uptime monitor with status pages, incidents and on-call.

## Install

1. On your Umbrel, open the **App Store**.
2. Open the menu (top right), choose **Community App Stores**, and add `https://github.com/fclairamb/umbrel-app-store`.
3. Open the new store and install **SolidPing**.

Umbrel shows the first login (`admin@solidping.io` and a password generated for your device). SolidPing asks you to choose a new password right away.

## Apps

| App | Version | Port |
|---|---|---|
| [SolidPing](fclairamb-solidping/) | 0.66.0 | 4747 |

The app runs the published `ghcr.io/fclairamb/solidping` image (amd64, arm64), pinned by digest. Its data (SQLite database and uploads) lives in the app's `data` folder.

## Support

Questions and bugs: [SolidPing issues](https://github.com/fclairamb/solidping/issues).
