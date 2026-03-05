# Claude Usage Bar

A native macOS menu bar app that shows your Claude Code rate limit usage in real-time.

![macOS](https://img.shields.io/badge/macOS-14%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)

## Features

- **Menu bar indicators** — compact progress bars showing 5-hour and 7-day usage at a glance
- **Detailed popover** — click to see exact percentages, color-coded progress bars, and countdown timers until reset
- **Usage history chart** — tracks usage over time with selectable time ranges (1h, 6h, 1d, 7d, 30d)
- **Launch at Login** — optional auto-start via macOS Login Items
- **No Keychain prompts** — paste your token once, stored locally

## Screenshot

<!-- TODO: Add screenshot -->

## Setup

1. Clone and open in Xcode:
   ```
   git clone git@github.com:tommasoltrz/Claude-Usage-Bar.git
   open Claude-Usage-Bar/ClaudeUsageBar.xcodeproj
   ```

2. Build and run (Cmd+R)

3. On first launch, the app will ask for your Claude OAuth token. Run this in Terminal to copy it:
   ```
   security find-generic-password -s 'Claude Code-credentials' -w | python3 -c "import sys,json; print(json.load(sys.stdin)['claudeAiOauth']['accessToken'])" | pbcopy
   ```

4. Paste the token in the app and click "Save & Connect"

## Requirements

- macOS 14 (Sonoma) or later
- Claude Code CLI logged in (to obtain the OAuth token)

## How It Works

The app polls the Anthropic usage API (`/api/oauth/usage`) every 5 minutes using your OAuth token. The API returns current utilization percentages for the 5-hour and 7-day rate limit windows. The countdown timers are calculated locally from the `resets_at` timestamps in the API response.

## Building

The project uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) to generate the Xcode project from `project.yml`. If you need to regenerate:

```
brew install xcodegen
xcodegen generate
```
