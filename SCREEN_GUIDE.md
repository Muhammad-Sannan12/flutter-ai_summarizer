# NoteAI Screen Implementation Guide

## Quick Reference for Each Screen

### Screen 1: Splash Screen
**File:** `lib/screens/splash/splash_screen.dart`

**Duration on Screen:** 2.5 seconds (auto-advance)

**Visual Hierarchy:**
```
┌─────────────────────────────────┐
│                                 │ ← Primary Color Background (#4358D5)
│                                 │
│         ┌─────────────┐         │
│         │   LOGO      │         │ ← White Box with Icon
│         │  (Rounded)  │         │
│         └─────────────┘         │
│                                 │
│          NoteAI                 │ ← Bold, Large (40px)
│    Smart Notes Summarizer       │ ← Secondary, Small (15px)
│                                 │
│         ◐ Loading ◑             │ ← Spinning indicator
│                                 │
└─────────────────────────────────┘
```

**Key Properties:**
- Background: `AppColors.primary`
- Logo: 100x100px white box, 24px border radius
- Animation: Fade + Scale (1.5s duration)
- Auto-navigation: After 2.5s → Onboarding

---

### Screen 2: Onboarding Screen
**File:** `lib/screens/onboarding/onboarding_screen.dart`

**Interactive Elements:** "Get Started" button, "Skip" button

**Visual Hierarchy:**
```
┌─────────────────────────────────┐
│   ╔═════════════════════════╗   │
│   ║   PURPLE GRADIENT HEADER║   │
│   ║   ┌─────────────┐       ║   │
│   ║   │  ⚡ ICON    │       ║   │
│   ║   └─────────────┘       ║   │
│   ║ Smart Summarization      ║   │
│   ╚═════════════════════════╝   │
│                                 │
│   Welcome to NoteAI             │ ← Heading
│                                 │
│   Transform your notes...       │ ← Description
│                                 │
│   ⚡ Lightning Fast             │ ← Feature 1
│      Get summaries in seconds   │
│                                 │
│   ✓ Accurate Results            │ ← Feature 2
│      AI-powered summarization   │
│                                 │
│   🔒 Private & Secure           │ ← Feature 3
│      Your notes stay private    │
│                                 │
│   ┌───────────────────────┐    │
│   │  Get Started (Button) │    │ ← Primary Action
│   └───────────────────────┘    │
│                                 │
│   ┌───────────────────────┐    │
│   │   Skip (Outlined)     │    │ ← Secondary Action
│   └───────────────────────┘    │
│                                 │
└─────────────────────────────────┘
```

**Features:**
- Gradient header (35% of screen)
- Three feature cards with icons
- Full scrollable content
- Two navigation buttons (both → Home)

---

### Screen 3: Home Dashboard
**File:** `lib/screens/home/home_screen.dart`

**Interactive Elements:** Create Summary card (tap), Settings icon, View All link

**Visual Hierarchy:**
```
┌─────────────────────────────────┐
│ [NoteAI]           [⚙️ Settings] │ ← AppBar
├─────────────────────────────────┤
│ Welcome back!                   │ ← Greeting
│ Create a new summary...         │ ← Subtitle
│                                 │
│  ╔═════════════════════════╗   │
│  ║ 🎨 Create Summary       ║   │ ← Action Card
│  ║ Paste or upload...  →   ║   │   (Tappable)
│  ╚═════════════════════════╝   │
│                                 │
│  ┌─────────────┐  ┌─────────┐  │
│  │ 📊 Summaries│  │📉 65%   │  │ ← Stats Cards
│  │     12      │  │ Reduced │  │
│  └─────────────┘  └─────────┘  │
│                                 │
│ Recent Summaries        View All│ ← Section Header
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📄 Flutter Best Prac... │   │ ← Summary Card 1
│  │ Today                   │   │
│  │ Key points on state ... │   │
│  │ [1240 words] [320 ✓]    │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📄 Dart Fundamentals    │   │ ← Summary Card 2
│  │ Yesterday               │   │
│  │ Overview of null ...    │   │
│  │ [980 words] [280 ✓]     │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │
│  │ 📄 Mobile Dev Trends    │   │ ← Summary Card 3
│  │ 3 days ago              │   │
│  │ Latest trends in ...    │   │
│  │ [1560 words] [420 ✓]    │   │
│  └─────────────────────────┘   │
│                                 │
└─────────────────────────────────┘
```

**Key Sections:**
1. **Header:** NoteAI title + Settings icon
2. **Welcome:** Greeting message
3. **Action Card:** Prominent Create Summary button
4. **Stats:** 2-column grid with metrics
5. **Recent List:** Scrollable list of summaries

**Summary Card Layout:**
```
┌─────────────────────────────────┐
│ 📄 Title              →          │
│ Date                            │
│ Preview text that may wrap to   │
│ two lines (truncated with ...)  │
│ [1240 words] [420 word ✓]       │
└─────────────────────────────────┘
```

---

### Screen 4: Create Summary (Bonus Input Screen)
**File:** `lib/screens/create_summary/create_summary_screen.dart`

**Interactive Elements:** Text input, Summarize button (conditional)

**Visual Hierarchy:**
```
┌─────────────────────────────────┐
│ ← Create Summary                │ ← AppBar with Back
├─────────────────────────────────┤
│ Paste Your Text                 │ ← Heading
│ Enter the text you want to ...  │ ← Subtitle
│                                 │
│ ╔═════════════════════════════╗ │
│ ║ Paste your notes here...    ║ │ ← Text Input (8-10 lines)
│ ║                             ║ │
│ ║ [User typed text would      ║ │
│ ║  appear here in multiple    ║ │
│ ║  lines...]                  ║ │
│ ║                             ║ │
│ ╚═════════════════════════════╝ │
│                                 │
│ 245 characters                  │ ← Character Counter
│                                 │
│ ┌─────────────────────────────┐│
│ │ Summarize (Enabled/Disabled)││ ← Action Button
│ └─────────────────────────────┘│
│                                 │
└─────────────────────────────────┘
```

**Button States:**
- **Enabled:** When text is entered (backgroundColor: primary)
- **Disabled:** When text field is empty (backgroundColor: grey)

---

## Color Reference

| Element | Color | Hex | Usage |
|---------|-------|-----|-------|
| Primary | Purple | #4358D5 | Buttons, Headers, Accents |
| Background | Light Blue | #F8FAFC | App Background |
| Surface | White | #FFFFFF | Cards, Containers |
| Main Text | Dark Blue | #111827 | Primary Text |
| Secondary Text | Slate | #64748B | Hints, Secondary Text |
| Success | Green | #16A34A | Success States, Badges |
| Error | Red | #DC2626 | Error Messages |

---

## Typography Reference

| Style | Size | Weight | Color | Usage |
|-------|------|--------|-------|-------|
| Display Large | 32px | Bold | Main Text | - |
| Display Medium | 28px | Bold | Main Text | Onboarding Heading |
| Display Small | 24px | Bold | Main Text | - |
| Headline Medium | 20px | W600 | Main Text | Card Titles |
| Headline Small | 18px | W600 | Main Text | Section Headers |
| Body Large | 16px | W500 | Main Text | Primary Body |
| Body Medium | 14px | W500 | Main Text | Secondary Body |
| Body Small | 12px | W400 | Secondary | Hints, Captions |
| Label Large | 14px | W600 | White | Button Text |

---

## Spacing & Sizing Guidelines

| Component | Size | Usage |
|-----------|------|-------|
| Standard Padding | 24px | Screen margins |
| Card Padding | 16px | Card content |
| Icon Container | 48px × 48px | Feature icons |
| Small Icon Container | 40px × 40px | Stat icons |
| Button Height | 56px | Primary buttons |
| Secondary Button Height | 48px | Secondary buttons |
| Border Radius (Cards) | 12px | Standard cards |
| Border Radius (Icons) | 8-10px | Icon containers |

---

## Navigation Flow Diagram

```
START
  ↓
[SPLASH] (2.5s auto-advance)
  ↓
[ONBOARDING] ←──────────┐
  ↓                      │
  ├─ Get Started →───→ [HOME]
  │                      ↓
  └─ Skip ────────────→  │
                         ↓
                    [CREATE SUMMARY]
                         ↓
                    (Back Button)
                         ↓
                      [HOME]
```

---

## Component Reusability

### Reusable Widget Methods in Home Screen:
1. `_buildStatCard()` - Statistics display cards
2. `_buildSummaryCard()` - Summary list items
3. `_buildFeatureItem()` (in Onboarding) - Feature list items

**When to Create Reusable Widgets:**
- Used 3+ times in same context
- Needs internal state management
- Complex layout logic
- Shared across multiple screens

---

## Responsive Behavior

| Screen Size | Behavior |
|-------------|----------|
| < 320px | Full width containers, single column |
| 320px - 600px | Optimized for mobile |
| 600px - 900px | Tablet layout (not yet implemented) |
| > 900px | Desktop layout (not yet implemented) |

**Current:** Mobile-optimized (320px+)

---

## Testing Checklist

- [ ] Splash screen displays and auto-advances
- [ ] Onboarding buttons navigate to home
- [ ] Home dashboard displays all sections
- [ ] Create Summary card is tappable
- [ ] Text input enables/disables summarize button
- [ ] No overflow on smaller screens
- [ ] All colors match the design system
- [ ] Animations are smooth
- [ ] Back buttons work correctly
- [ ] Settings icon is visible (placeholder)

