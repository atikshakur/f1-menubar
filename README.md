# F1 Menubar

F1 Menubar is a macOS menu bar app that shows the next Formula 1 session at a glance.

It displays:
- Grand Prix name
- Session name (`FP1`, `FP2`, `FP3`, `SQ`, `Sprint`, `Qualifying`, `Race`)
- Time remaining until the session starts (or live status)
- Session local date/time in your local timezone

## Requirements

- macOS 13 or later
- Internet connection (for schedule updates)

## Install

1. Open `F1 Menubar.dmg`.
2. Drag `F1 Menubar.app` to `Applications`.
3. Open `Applications` and launch `F1 Menubar`.

The app runs as a menu bar app (no Dock icon).

## First Launch Notes

- If macOS blocks the app, open it via right-click -> `Open` and confirm.
- On first run, the app enables **Start at Login** automatically (if supported by your signed install).

## How to Use

1. Look at the menu bar text to see the next session info instantly.
2. Click the menu bar item to open the menu.
3. Use:
   - `Start at Login` to enable/disable launch at login
   - `Quit` to close the app

## Data Refresh

- Countdown updates every minute.
- Session schedule refreshes automatically every 15 minutes.
- If the network is unavailable, the app keeps the last cached schedule until refresh succeeds.

## Troubleshooting

- Menu bar text shows `Loading...` for too long:
  - Check internet connection.
  - Quit and reopen the app.
- `Start at Login` needs approval:
  - Open macOS `System Settings -> General -> Login Items` and allow F1 Menubar.
