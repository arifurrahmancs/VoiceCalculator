# VoiceCalc — SwiftUI Voice Calculator for iOS

A voice-driven calculator that captures spoken math via Apple's Speech framework, evaluates the expression, and logs results in a table.

---

## Project Structure

```
VoiceCalculator/
├── VoiceCalculatorApp.swift      # @main entry point
├── ContentView.swift             # Root view + tab routing
├── CalculatorViewModel.swift     # Speech recognition + math engine
├── HeaderView.swift              # Display panel (transcription + result)
├── ListenView.swift              # Mic button + animated waveform
├── ReadView.swift                # Scrollable entries table
├── ActionViews.swift             # Clear, Delete, Equals tabs
├── BottomTabBar.swift            # 5-tab navigation bar
├── Extensions.swift              # Color(hex:) helper
└── Info.plist                    # Microphone & speech permissions
```

---

## Setup in Xcode

1. **Create a new Xcode project**
   - Template: *App* (SwiftUI, Swift)
   - Product name: `VoiceCalculator`
   - Minimum deployment: **iOS 17+**

2. **Add all `.swift` files** to the project (delete the default `ContentView.swift` Xcode creates and use the one provided).

3. **Replace Info.plist** with the provided one, or manually add these two keys:
   - `NSMicrophoneUsageDescription` — microphone usage string
   - `NSSpeechRecognitionUsageDescription` — speech recognition usage string

4. **Capabilities** — In *Signing & Capabilities*, no special entitlements are needed. `Speech` and `AVFoundation` are standard system frameworks.

5. **Build & Run** on a real device (Speech Recognition is not supported in Simulator).

---

## How It Works

### 5 Tabs

| Tab | Icon | Function |
|-----|------|----------|
| **CLEAR** | 🗑 | Removes all table entries with confirmation dialog |
| **READ** | 🗂 | Scrollable table of all entries + running total |
| **LISTEN** | 🎤 | Tap mic to record; tap again (or let Apple auto-stop) |
| **DELETE** | ➖ | Swipe-to-delete individual entries |
| **EQUALS** | = | Summary panel: total, average, max, min |

### Voice Recognition Flow

```
Mic tap → AVAudioEngine taps input node
         → SFSpeechAudioBufferRecognitionRequest
         → SFSpeechRecognizer (en-US)
         → Partial transcriptions update live
         → Final result → normalizeText() → evaluate()
         → CalcEntry saved to table
```

### Math Engine

The spoken text is normalized:
- Number words → digits (`"twelve"` → `12`)
- Operator words → symbols (`"plus"` → `+`, `"divided by"` → `/`)

Then evaluated with a hand-rolled recursive-descent parser supporting:
- `+` `-` `*` `/` `%`
- Correct operator precedence
- Unary minus
- Division-by-zero detection

### Example Phrases

- *"twelve plus seven"* → `12 + 7 = 19`
- *"one hundred divided by four"* → `100 / 4 = 25`
- *"fifty times three minus eight"* → `50 * 3 - 8 = 142`
- *"twenty percent of sixty"* → `20 % 60 = 20` *(modulo)*

---

## Design Notes

- **Dark industrial** aesthetic: deep navy/black background, electric blue (`#5A9FFF`) accent
- Monospaced typography throughout for numeric clarity
- Animated waveform bars driven by real-time audio RMS levels
- Pulsing concentric rings on the mic button while recording
- Spring animations on all tab transitions and list insertions

---

## Requirements

- Xcode 15+
- iOS 17+ deployment target
- Real device (not Simulator) for speech recognition
- Microphone permission granted at runtime
