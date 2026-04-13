# UI/CSS Theme Definitions & Component Structures: WordHive App

Although WordHive is primarily built in Flutter (which uses Dart `ThemeData` instead of CSS), maintaining a CSS-equivalent design token and styling document is critical for web parity, design handoffs, and potential future web-native adaptations. 

Below are the CSS style definitions, design tokens, Flutter Theme equivalents, and the UI component structures for the WordHive app.

---

## 1. Design Tokens & CSS Variables (`theme.css`)

These CSS variables define the foundational minimalist aesthetic of the application.

```css
/* =========================================
   WORDHIVE GLOBAL DESIGN TOKENS
   ========================================= */

:root {
  /* Colors */
  --color-primary: #FFC107;         /* Golden Yellow - Used for branding, center hex, primary actions */
  --color-background: #F8F9FA;      /* Off-White/Light Grey - Main scaffold background */
  --color-surface: #E0E0E0;         /* Neutral Grey - Used for outer unused hexagons */
  --color-text-primary: #000000;    /* Black - High contrast text on yellow/grey */
  --color-text-secondary: #555555;  /* Dark Grey - Subtitles and secondary info */
  --color-transparent: transparent;

  /* Typography */
  --font-family-primary: 'Roboto', 'Montserrat', sans-serif;
  --font-weight-regular: 400;
  --font-weight-bold: 700;
  
  /* Font Sizes */
  --text-xs: 12px;
  --text-sm: 16px;                  /* Score & Header text */
  --text-md: 20px;                  /* Buttons */
  --text-lg: 28px;                  /* Hexagon Letters */
  --text-xl: 32px;                  /* Current Input Display */

  /* Spacing */
  --spacing-sm: 8px;
  --spacing-md: 16px;
  --spacing-lg: 24px;
  --spacing-xl: 40px;

  /* Borders & Radii */
  --radius-pill: 30px;              /* Action buttons (Delete, Enter) */
  --radius-dialog: 20px;            /* Snackbars / Modals */

  /* Constraints */
  --grid-max-width: 400px;          /* Maximum width for the honeycomb grid */
}
```

---

## 2. Global CSS Style Definitions (`styles.css`)

For web-based previews or standard HTML/CSS implementations, the following styles map the design tokens to specific UI elements.

```css
/* =========================================
   TYPOGRAPHY & BASE
   ========================================= */
body {
  background-color: var(--color-background);
  font-family: var(--font-family-primary);
  color: var(--color-text-primary);
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
}

h1, .app-title {
  font-size: var(--text-md);
  font-weight: var(--font-weight-bold);
  text-align: center;
}

.score-header {
  display: flex;
  justify-content: space-between;
  width: 100%;
  max-width: var(--grid-max-width);
  padding: var(--spacing-sm) var(--spacing-lg);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-bold);
}

.current-input {
  height: 60px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: var(--text-xl);
  font-weight: var(--font-weight-bold);
  letter-spacing: 2px;
}

/* =========================================
   HONEYCOMB GRID COMPONENTS
   ========================================= */
.hexagon-grid-container {
  position: relative;
  width: 100%;
  max-width: var(--grid-max-width);
  aspect-ratio: 1 / 1;
}

.hexagon-widget {
  display: flex;
  align-items: center;
  justify-content: center;
  /* Mathematical flat-top hexagon clip-path */
  clip-path: polygon(25% 0%, 75% 0%, 100% 50%, 75% 100%, 25% 100%, 0% 50%);
  cursor: pointer;
  user-select: none;
  transition: transform 0.1s ease;
}

.hexagon-widget:active {
  transform: scale(0.95);
}

.hexagon-center {
  background-color: var(--color-primary);
  color: var(--color-text-primary);
}

.hexagon-outer {
  background-color: var(--color-surface);
  color: var(--color-text-primary);
}

.hexagon-text {
  font-size: var(--text-lg);
  font-weight: var(--font-weight-bold);
}

/* =========================================
   CONTROLS & BUTTONS
   ========================================= */
.controls-container {
  display: flex;
  justify-content: space-evenly;
  align-items: center;
  width: 100%;
  max-width: var(--grid-max-width);
  padding-bottom: var(--spacing-xl);
}

.btn-primary {
  background-color: var(--color-primary);
  color: var(--color-text-primary);
  border: none;
  border-radius: var(--radius-pill);
  padding: var(--spacing-md) var(--spacing-lg);
  font-weight: var(--font-weight-bold);
  cursor: pointer;
}

.btn-outline {
  background-color: var(--color-transparent);
  color: var(--color-text-primary);
  border: 1px solid var(--color-text-primary);
  border-radius: var(--radius-pill);
  padding: var(--spacing-md) var(--spacing-lg);
  cursor: pointer;
}

.icon-btn {
  background-color: var(--color-transparent);
  border: none;
  color: var(--color-text-primary);
  font-size: 30px;
  cursor: pointer;
}
```

---

## 3. Flutter `ThemeData` Implementation

The CSS styles translate directly into the Flutter `MaterialApp` theme definition mapping.

```dart
final ThemeData wordHiveTheme = ThemeData(
  primaryColor: const Color(0xFFFFC107), // var(--color-primary)
  scaffoldBackgroundColor: const Color(0xFFF8F9FA), // var(--color-background)
  fontFamily: 'Roboto', // var(--font-family-primary)
  
  // AppBar styling
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    centerTitle: true,
    iconTheme: IconThemeData(color: Colors.black),
    titleTextStyle: TextStyle(
      color: Colors.black,
      fontWeight: FontWeight.bold,
      fontSize: 20,
    ),
  ),

  // Elevated Button (Enter)
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: Colors.black, // Text Color
      backgroundColor: const Color(0xFFFFC107), // var(--color-primary)
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30), // var(--radius-pill)
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
    ),
  ),

  // Outlined Button (Delete)
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.black,
      side: const BorderSide(color: Colors.black, width: 1.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30), // var(--radius-pill)
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
    ),
  ),

  // SnackBar Feedback (Hints & Validation)
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20), // var(--radius-dialog)
    ),
    contentTextStyle: const TextStyle(
      fontWeight: FontWeight.bold,
      color: Colors.white,
    ),
  ),
);
```

---

## 4. UI Component Structure (DOM / Widget Tree)

This outlines the visual hierarchy and nesting of components in the primary Game Screen, mapping the logical structure to layout containers.

```text
GameScreen (Scaffold)
│
├── AppBar
│   ├── leading: IconButton (Lightbulb Icon -> Triggers useHint)
│   ├── title: Text ("WordHive")
│   └── actions: [ IconButton (Refresh Icon -> Triggers generateNewPuzzle) ]
│
└── Body (Column)
    │
    ├── Score & Progress Header (Padding > Row)
    │   ├── Text ("Found: [X] / [Y]")
    │   └── Text ("Score: [Z]")
    │
    ├── Current Input Display (Container > Center)
    │   └── Text (gameState.currentInput, bold, letter-spacing: 2)
    │
    ├── Interactive Grid Area (Expanded > Center)
    │   └── HexagonGrid (LayoutBuilder > Stack)
    │       ├── CenterHexagon (Positioned > HexagonWidget > ClipPath)
    │       │   └── Background: Golden Yellow (#FFC107)
    │       │   └── Text: centerLetter
    │       │
    │       ├── OuterHexagon 1 (Top)
    │       │   └── Background: Light Grey (#E0E0E0)
    │       │   └── Text: outerLetters[0]
    │       ├── OuterHexagon 2 (Top Right)
    │       ├── OuterHexagon 3 (Bottom Right)
    │       ├── OuterHexagon 4 (Bottom)
    │       ├── OuterHexagon 5 (Bottom Left)
    │       └── OuterHexagon 6 (Top Left)
    │
    └── Control Actions Area (Padding > Row)
        ├── Delete Button (OutlinedButton)
        ├── Shuffle Button (IconButton -> Triggers shuffleOuterLetters)
        └── Enter Button (ElevatedButton -> Triggers submitWord)
```