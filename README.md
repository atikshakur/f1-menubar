# F1MenuBar

macOS 13+ menu bar app that shows:
- next F1 session name
- local start time
- countdown until session start (or live status)

Data source: OpenF1 `sessions` endpoint.

## Run

1. Open `Package.swift` in Xcode.
2. Select the `F1MenuBar` scheme.
3. Run the app.

The app appears in the menu bar with no Dock icon.

## Behavior

- Countdown refresh: every 60s
- API refresh: every 15m
- Manual refresh: available in menu
- Offline fallback: uses cached sessions from `UserDefaults`

## Tests

Run:

```bash
swift test
```
