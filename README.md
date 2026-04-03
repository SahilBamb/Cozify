# Cozify

**Cozify** is an iOS app that turns everyday rooms into warm, hygge-inspired spaces using AI. Capture a photo, choose a cozy style, run a two-step OpenAI pipeline for analysis and image transformation, then explore suggested items, compare before and after, shop, share, and keep a persistent history — all wrapped in a cozy visual language built with SwiftUI.

## Overview

Cozify is a **SwiftUI** app targeting **iOS 17+** with full **iPad** support. The interface uses **Georgia** for headings, the system rounded font for body text, and an **amber, clay, and honey** palette for a soft, inviting feel.

On first launch, a **three-page onboarding** flow introduces the app and collects an **OpenAI API key**. Users can also skip onboarding and add or update the key later from **Settings**. **Network reachability** (`NWPathMonitor`) prevents AI calls when the device is offline.

Transformation history and wishlist items are stored with **SwiftData**. The `TransformationRecord` model uses **external storage** for image binary data so large photos stay efficient on disk.

## Features

| Area | What it does |
|------|--------------|
| **Hygge-inspired UI** | Warm palette, serif headlines, gradients and backgrounds via `Components/Theme.swift` |
| **Two-step AI** | **GPT-4o Vision** analyzes the room and suggests cozy, purchasable items; **GPT Image Edit** (`gpt-image-1`) generates the cozified room image |
| **6 Cozy Styles** | Hygge, Wabi-Sabi, Boho, Rustic Cabin, Modern Warm, Romantic — each with tuned prompts |
| **Intensity Control** | Subtle → Cozy → Maximum intensity slider adjusting item count and creativity |
| **Budget Filter** | Optional budget cap that constrains AI suggestions to a price range |
| **Multi-Photo Capture** | Capture multiple angles of the same room for richer analysis |
| **Before/After Slider** | Interactive drag-to-compare slider on results |
| **Product Suggestions** | Category-filtered item cards with Amazon search links |
| **Amazon Integration** | PA-API product search, affiliate tag support, real product data |
| **Wishlist** | Save items across transformations, organized by room |
| **Community Gallery** | Browse and favorite transformations shared by other users |
| **Project Boards** | Organize transformations into multi-room project collections |
| **Share** | Branded before/after composite images rendered with UIKit |
| **AR Preview** | Place suggested items in your real room via ARKit |
| **SwiftData History** | Persistent transformation history with external image storage |
| **Apple Sign-In** | Optional account for cloud sync across devices |
| **Cloud Sync** | CloudKit-backed sync of history and wishlist |
| **Backend Proxy** | Optional server-side API key management and rate limiting |
| **Cozify Pro** | Subscription tier ($4.99/mo) for unlimited transformations via StoreKit 2 |
| **iPad Layout** | `NavigationSplitView` sidebar on iPad, standard flow on iPhone |
| **Analytics** | Privacy-first, opt-in analytics with TelemetryDeck-compatible provider |
| **Widgets** | Daily Cozy Tip home screen widget (small/medium) and lock screen widget |
| **Onboarding** | First-launch 3-page onboarding flow |
| **Settings** | API key, Amazon credentials, account, and preferences |
| **Network** | Reachability monitoring before AI calls |

## Screenshots

_Add screenshots here (e.g. onboarding, Home, Capture, Style Picker, Transforming, Results with slider and category chips, History, Wishlist, Gallery, iPad sidebar, Widget)._

## Setup

1. Open **`Cozify.xcodeproj`** in **Xcode 15+**.
2. Select your **development team** under **Signing & Capabilities**.
3. Build and run on a **simulator or device** running **iOS 17+**.
4. On first launch, complete **onboarding** and enter your **OpenAI API key** when prompted.
5. Alternatively, skip onboarding and add the key later via **Settings** (gear icon).

**Requirements:** Xcode 15+, iOS 17+, Swift 5.9+, and an **OpenAI API key** with access to the Vision and image endpoints the app uses.

> **Note:** Usage is billed by OpenAI according to their pricing for GPT-4o Vision and `gpt-image-1`. Ensure your account and limits are appropriate for your testing.

## Architecture

- **`CozifyApp.swift`** — App entry point and SwiftData `ModelContainer` for persistence models.
- **`ContentView.swift`** — Root navigation, onboarding gate, and iPad/iPhone layout detection.
- **`Views/`** — Screen-level SwiftUI views across all features.
- **`Components/`** — Shared UI: theme, pickers, buttons, item cards, before/after slider, share card generation.
- **`Models/`** — Data models (`CozyItem`, `CozyStyle`, `TransformationResult`, `AppState`, etc.) and SwiftData `@Model` types.
- **`Services/`** — Business logic services for AI, networking, subscriptions, analytics, auth, and more.

**Data flow:** Capture → Style selection → `AIService` (Vision analysis, then image edit) → results UI + SwiftData save → history, share, wishlist, gallery, and home "recent" surfaces.

### Project Structure

```
Cozify/
├── CozifyApp.swift                  # Entry point, SwiftData container
├── ContentView.swift                # Root nav with onboarding gate + iPad detection
├── Views/
│   ├── HomeView.swift               # Landing screen with hero, recent, how-it-works
│   ├── CaptureView.swift            # Camera/photo library picker
│   ├── StylePickerView.swift        # Style selection with intensity and budget
│   ├── TransformingView.swift       # Animated loading during AI pipeline
│   ├── ResultsView.swift            # Before/after + category filter + item list + share
│   ├── HistoryView.swift            # Past transformations
│   ├── WishlistView.swift           # Saved items across rooms
│   ├── GalleryView.swift            # Community gallery
│   ├── PaywallView.swift            # Cozify Pro subscription screen
│   ├── SplitContentView.swift       # iPad NavigationSplitView layout
│   ├── SettingsView.swift           # API key, account, preferences
│   └── OnboardingView.swift         # First-launch 3-page onboarding
├── Components/
│   ├── Theme.swift                  # CozyTheme colors, fonts, gradients, background
│   ├── ImagePicker.swift            # UIImagePickerController + PHPicker wrappers
│   ├── CozyButton.swift             # Styled button (primary/secondary/subtle)
│   ├── ItemCard.swift               # Expandable cozy item card
│   ├── BeforeAfterView.swift        # Drag-to-compare slider
│   └── ShareCardGenerator.swift     # UIKit-based share card renderer
├── Models/
│   ├── Models.swift                 # CozyItem, CozyStyle, TransformationResult, AppState
│   └── TransformationRecord.swift   # SwiftData @Model for persistence
├── Services/
│   ├── AIService.swift              # OpenAI GPT-4o + Image Edit pipeline
│   ├── ProxyService.swift           # Backend proxy for server-side API key management
│   ├── SubscriptionService.swift    # StoreKit 2 subscription (Cozify Pro)
│   ├── AnalyticsService.swift       # Privacy-first opt-in analytics
│   ├── AuthService.swift            # Apple Sign-In authentication
│   ├── CloudSyncService.swift       # CloudKit sync for history/wishlist
│   ├── AmazonService.swift          # Amazon PA-API product search
│   ├── FavoritesManager.swift       # Gallery favorites management
│   └── NetworkMonitor.swift         # NWPathMonitor reachability
├── Assets.xcassets/
└── Info.plist

CozifyWidget/
└── CozifyWidget.swift               # Home screen & lock screen widgets

CozifyTests/
├── ModelTests.swift                 # CozyItem encoding, category mapping
└── AIServiceParsingTests.swift      # VisionAnalysis, ChatCompletion parsing

AppStoreAssets/
└── AppStoreDescription.md           # Full App Store listing content
```

## AI Integration

Implemented in **`Services/AIService.swift`** (with optional proxy routing via **`ProxyService.swift`**):

1. **GPT-4o Vision** — Sends the room photo for multimodal analysis. The model returns structured **JSON** including:
   - `roomType`
   - `transformationDescription` (used to drive the image edit)
   - **5–8** suggested **purchasable** cozy items with metadata the app maps into `CozyItem` / categories.

2. **GPT Image Edit (`gpt-image-1`)** — Takes the **original photo** plus the **transformation description** and produces the **cozified** image shown in results, history, and share output.

3. **Amazon links** — Search URLs are **auto-generated** from item search queries. When PA-API credentials are configured, real product data (images, prices, ratings) is fetched via `AmazonService`.

4. **Backend Proxy** — When configured, `ProxyService` routes API calls through a server that manages API keys and rate limiting, authenticating via the Apple Sign-In credential.

## Subscription (Cozify Pro)

Implemented with **StoreKit 2** in `SubscriptionService.swift`:

- **Free tier**: 3 transformations per month
- **Pro tier**: $4.99/month — unlimited transformations, all premium styles, priority processing, widgets
- Transaction listening for real-time entitlement updates
- Restore purchases support

## Analytics

Privacy-friendly, opt-in analytics via `AnalyticsService.swift`:

- Protocol-based provider system (swap implementations freely)
- Default TelemetryDeck-compatible provider
- User IDs are SHA-256 hashed before transmission
- All tracking requires explicit user consent

## Widgets

**`CozifyWidget/CozifyWidget.swift`** provides:

- **Daily Cozy Tip** widget in small and medium sizes, refreshing once per day
- **Lock screen** circular widget showing the tip icon and title
- Warm amber/cream styling matching the app theme

## Testing

**`CozifyTests`** targets stable, testable layers without hitting the live API:

- **`ModelTests.swift`** — `CozyItem` **encoding/decoding**, category mapping, and related model behavior.
- **`AIServiceParsingTests.swift`** — Parsing of **Vision analysis** and **chat completion** payloads into `VisionAnalysis`, `ChatCompletion`, and related types.

Run tests from Xcode (**⌘U**) or `xcodebuild test` with the Cozify scheme.

## Development Phases

| Phase | Focus | Status |
|-------|-------|--------|
| **1** | Core loop — capture, AI pipeline, results, history, onboarding, settings, share, network | Complete |
| **2** | Style customization — 6 cozy styles, intensity control, budget filter, regeneration | Complete |
| **3** | Shopping & commerce — Amazon PA-API, affiliate tags, wishlist, real product data | Complete |
| **4** | Social features — Apple Sign-In, community gallery, favorites, sharing | Complete |
| **5** | AR — ARKit preview of suggested items in the real room, multi-room projects | Complete |
| **6** | Platform expansion — backend proxy, subscriptions, iPad layout, analytics, widgets, ASO | Complete |

## License

MIT License

Copyright (c) 2026 Cozify contributors

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
