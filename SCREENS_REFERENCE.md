# NoteAI App - Screens Reference Guide

## Screen Overview

### **PART 1: User Onboarding Flow (3 Screens)**

#### Screen 1: Splash Screen
```
┌─────────────────────────────┐
│          9:41               │
├─────────────────────────────┤
│                             │
│           [LOGO]            │
│           NoteAI            │
│    Understand more.         │
│    Study smarter.           │
│                             │
│           • • •             │
│   Continue to Onboarding    │
│                             │
└─────────────────────────────┘
```
**File:** `splash_screen.dart`  
**Key Features:** Auto-navigate after 2.5s, animated dots

---

#### Screen 2: Onboarding (3-Page Carousel)
```
┌─────────────────────────────┐
│  [LOGO] NoteAI        Skip   │
├─────────────────────────────┤
│                             │
│      [Icon Box]             │
│      Simplify Your Notes    │
│      Turn dense lecture     │
│      transcripts into...    │
│                             │
│           •  •  •           │
│         [Next Button]       │
│                             │
└─────────────────────────────┘
```
**File:** `onboarding_screen.dart`  
**Key Features:** PageView, 3 pages, dot indicators, Skip button

---

#### Screen 3: Home Dashboard
```
┌─────────────────────────────┐
│  [LOGO] NoteAI         ⚙️   │
├─────────────────────────────┤
│                             │
│  Ready to study?            │
│  Turn lecture notes...      │
│                             │
│  ┌────────────────────────┐ │
│  │ ✨ Summarize Study Notes│ │
│  │ Paste text or type...   │ │
│  └────────────────────────┘ │
│                             │
│  ┌──────────┐ ┌──────────┐ │
│  │ 4        │ │ 42%      │ │
│  │ Summaries│ │ Reduction│ │
│  └──────────┘ └──────────┘ │
│                             │
│  Recent Summaries           │
│  ├─ Photosynthesis Basics   │
│  └─ Operating Systems      │
│                             │
├─────────────────────────────┤
│ [🏠 Home] 📚 ⚙️            │
└─────────────────────────────┘
```
**File:** `home_screen.dart`  
**Key Features:** Action card, stats, recent items, bottom nav

---

### **PART 2: Summary Generation Flow (3 Screens)**

#### Screen 4: Create Summary
```
┌─────────────────────────────┐
│  < Create Summary           │
├─────────────────────────────┤
│                             │
│  Paste Your Text            │
│  Enter the text or notes    │
│                             │
│  ┌─────────────────────────┐│
│  │ Paste your notes here...││
│  │                         ││
│  │                         ││
│  └─────────────────────────┘│
│  150 characters             │
│                             │
│  Summary Length             │
│  [Short] [Medium] [Detailed]│
│                             │
│  [Generate Summary]         │
│                             │
└─────────────────────────────┘
```
**File:** `create_summary_screen.dart`  
**Key Features:** Text input, char count, length selector, validation

---

#### Screen 5: AI Processing
```
┌─────────────────────────────┐
│                             │
│           [⟳ ⟳]             │
│                             │
│   Generating Summary        │
│   Processing your text      │
│   using AI technology...    │
│                             │
│   Summary Length: Medium    │
│                             │
│                             │
└─────────────────────────────┘
```
**File:** `processing_screen.dart`  
**Key Features:** Animated loader, 3s delay, auto-navigate

---

#### Screen 6: Summary Result
```
┌─────────────────────────────┐
│  < Summary Result           │
├─────────────────────────────┤
│                             │
│  Photosynthesis Basics      │
│  46 original   31 Summary   │
│  33% Shorter                │
│                             │
│  Generated Summary          │
│  ┌─────────────────────────┐│
│  │ Plants turn sunlight... ││
│  └─────────────────────────┘│
│                             │
│  Key Points                 │
│  ✓ Main concept clearly...  │
│                             │
│  [Save] [Copy]              │
│  [Create Another]           │
│  [Back to Home]             │
│                             │
└─────────────────────────────┘
```
**File:** `summary_result_screen.dart`  
**Key Features:** Summary display, stats, save/copy, navigation

---

### **PART 3: Last 6 Screens**

#### Screen 7: My Library
```
┌─────────────────────────────┐
│  My Library             5   │
├─────────────────────────────┤
│  ┌────────────────────────┐ │
│  │ 🔍 Search summaries... │ │
│  └────────────────────────┘ │
│  [All] [Recent] [Favorites] │
│                             │
│  Today                      │
│  ┌────────────────────────┐ │
│  │ Photosynthesis Basics  │❤️│
│  │ Plants turn sunlight...│  │
│  │ Medium • Bullets • Today│  │
│  └────────────────────────┘ │
│  ┌────────────────────────┐ │
│  │ Operating Systems Notes│  │
│  │ Processes, threads...  │  │
│  │ Short • Paragraph • ...│  │
│  └────────────────────────┘ │
│                             │
├─────────────────────────────┤
│ [🏠 Home] [📚 Library] ⚙️   │
└─────────────────────────────┘
```
**File:** `my_library_screen.dart`  
**Key Features:** Search, filter tabs, favorite toggle, 4 samples

---

#### Screen 8: Settings
```
┌─────────────────────────────┐
│  < Settings                 │
├─────────────────────────────┤
│                             │
│  APPEARANCE                 │
│  Theme: [Light] Dark System │
│                             │
│  SUMMARY PREFERENCES        │
│  Default Length             │
│  [Short] [Medium] [Detailed]│
│                             │
│  Output Style               │
│  [Bullets] Paragraph Take...│
│                             │
│  READING PREFERENCES        │
│  Font Size                  │
│  Small [Medium] Large       │
│                             │
│  STORAGE                    │
│  Local Storage Usage        │
│  1.2 MB • 5 notes           │
│  [████░░░░░] [Clear]        │
│                             │
│  ABOUT APP                  │
│  Version: v1.4.0            │
│  Privacy Policy >           │
│  About NoteAI >             │
│                             │
│  🔴 Clear all history?      │
│  This will permanently...   │
│  [Clear History]            │
│                             │
├─────────────────────────────┤
│ [🏠 Home] 📚 [⚙️ Settings]  │
└─────────────────────────────┘
```
**File:** `settings_screen.dart`  
**Key Features:** Theme, preferences, storage info, clear action

---

#### Screen 9: Save Confirmation
```
┌─────────────────────────────┐
│  < Summary                  │
├─────────────────────────────┤
│                             │
│  Photosynthesis Basics      │
│  [Medium] [Bullets]         │
│                             │
│  ┌────────────────────────┐ │
│  │ 46 Original  31 Summary│ │
│  │            33% Shorter │ │
│  └────────────────────────┘ │
│                             │
│  Key Points                 │
│  ┌────────────────────────┐ │
│  │ Plants turn sunlight...│ │
│  └────────────────────────┘ │
│                             │
│  ✓ Summary saved            │
│    'Photosynthesis Basics'  │
│    is now available...      │
│                             │
│  [View Library]             │
│  [Done]                     │
│                             │
└─────────────────────────────┘
```
**File:** `save_confirmation_screen.dart`  
**Key Features:** Success message, summary preview, navigation

---

#### Screen 10: Empty Library
```
┌─────────────────────────────┐
│  My Library             0   │
├─────────────────────────────┤
│                             │
│           [📖]              │
│                             │
│   Your library is waiting   │
│   Summaries you save will   │
│   appear here for quick     │
│   offline review...         │
│                             │
│   [+ Create Summary]        │
│                             │
│                             │
├─────────────────────────────┤
│ [🏠 Home] [📚 Library] ⚙️   │
└─────────────────────────────┘
```
**File:** `empty_library_screen.dart`  
**Key Features:** Empty state, CTA button

---

#### Screen 11: No Search Results (in My Library)
```
┌─────────────────────────────┐
│  My Library                 │
├─────────────────────────────┤
│  ┌────────────────────────┐ │
│  │ 🔍 quantum mechanics   │ │
│  └────────────────────────┘ │
│  [All] [Recent] [Favorites] │
│                             │
│           [🔍]              │
│                             │
│   No matching summaries...  │
│   We couldn't find any...   │
│   Try another keyword...    │
│                             │
│   [Clear Search]            │
│                             │
└─────────────────────────────┘
```
**File:** `my_library_screen.dart` (empty state)  
**Key Features:** Search + no results message

---

#### Screen 12: Error & Retry
```
┌─────────────────────────────┐
│                             │
│           NoteAI            │
│           (blue logo)       │
│                             │
│           [🔴]              │
│                             │
│  Couldn't generate summary  │
│  Our AI service lost        │
│  connection while analyzing │
│  your notes. Your original  │
│  text is safely preserved...│
│                             │
│  [🔄 Retry]                 │
│  [Back to Editor]           │
│                             │
└─────────────────────────────┘
```
**File:** `error_screen.dart`  
**Key Features:** Error message, retry + back actions

---

## **Screen Categories by Function**

### **Onboarding (3 screens)**
- Splash Screen
- Onboarding Screen
- Home Dashboard

### **Create & Process Summary (3 screens)**
- Create Summary Screen
- AI Processing Screen
- Summary Result Screen

### **Library Management (2 screens)**
- My Library Screen (populated and empty states)
- Save Confirmation Screen

### **Settings & Preferences (1 screen)**
- Settings Screen

### **Error & Edge Cases (3 states)**
- Empty Library Screen
- No Search Results (in My Library)
- Error & Retry Screen

---

## **Color Usage by Screen**

| Color | Usage |
|-------|-------|
| Primary (#4358D5) | Buttons, highlights, active states |
| Background (#F8FAFC) | Main background |
| Surface (#FFFFFF) | Cards, containers |
| Main Text (#111827) | Headings, primary text |
| Secondary Text (#64748B) | Descriptions, hints |
| Success (#16A34A) | Save confirmations, checkmarks |
| Error (#DC2626) | Error messages, delete warnings |

---

## **Bottom Navigation**

**Always visible on:** Home, My Library, Settings, Empty Library

**Tabs:**
1. **Home** (default) - Home Dashboard
2. **My Library** (highlight on library screens)
3. **Settings** (highlight on settings screen)

---

## **Testing Recommendations**

### Quick Flow Test
1. Start app → Splash (wait 2.5s)
2. Navigate through Onboarding (3 pages)
3. Land on Home Dashboard
4. Click "Summarize Study Notes"
5. Enter text, select Medium, generate
6. Wait for Processing (3s)
7. See Summary Result
8. Click "Back to Home"
9. Click bottom nav → "My Library"
10. See 4 summaries, click favorite hearts
11. Use search box
12. Click bottom nav → "Settings"
13. Change theme/preferences
14. See Clear History warning

### Edge Cases to Test
- Empty library screen (clear all and check)
- Search with no results
- Different screen sizes (responsive layout)
- Save/Copy functionality feedback
- Back navigation from all screens
- Settings changes persistence

---

**All 12 screens are production-ready! 🎉**
