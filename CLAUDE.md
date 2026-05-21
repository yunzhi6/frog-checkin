# CLAUDE.md — frog-checkin

## Project Overview

**frog-checkin** is a minimalist team daily stand-up tracker. The Chinese title "每日起床就吃掉那颗酸苹果" translates to "Eat the sour apple first thing every morning" — a riff on the "eat the frog" productivity concept. Team members check in each day and optionally upload a screenshot as proof.

The app is a **single-file, zero-dependency static web page** deployed to GitHub Pages. All data lives in the visitor's browser `localStorage` — there is no backend, no database, and no server.

---

## Repository Structure

```
frog-checkin/
├── index.html          # Entire application (HTML + CSS + JS, ~492 lines)
├── README.md           # Brief project description (Chinese)
├── .gitignore          # Excludes node_modules, .DS_Store, *.log, .env, IDE dirs
├── 一键更新.bat         # Windows helper: git add → commit → push in one click
└── .github/
    └── workflows/
        └── deploy.yml  # GitHub Pages auto-deploy on push to main
```

There is no `src/` directory, no `package.json`, no build tool, no bundler, and no test suite. The single `index.html` file is the complete deliverable.

---

## Tech Stack

| Concern | Technology |
|---------|-----------|
| Language | HTML5, CSS3, Vanilla JavaScript (ES6) |
| Framework | None |
| Persistence | Browser `localStorage` |
| Hosting | GitHub Pages |
| CI/CD | GitHub Actions |
| Build system | None |
| Package manager | None |
| Tests | None |

---

## Application Architecture

### Single-file layout (`index.html`)

| Lines | Section |
|-------|---------|
| 1–6 | HTML `<head>`: charset, viewport, title |
| 7–291 | `<style>`: all CSS (CSS variables, layout, animations, responsive) |
| 293–345 | `<body>` HTML: header, progress card, member grid, history, modals |
| 347–491 | `<script>`: all JavaScript logic |

### JavaScript — key globals

```js
const MEMBERS = ['小黄', '小白', '小蓝', '小绿', '小红']; // fixed member list
const STORAGE_KEY = 'frog-checkin-data';                  // localStorage key
let currentMember = null;      // member name being checked in
let currentScreenshot = null;  // compressed base64 image or null
```

### Data model (localStorage)

The entire dataset is stored under `frog-checkin-data` as a JSON-serialised object:

```json
{
  "2025-05-21": {
    "小黄": { "time": "08:34", "img": "data:image/jpeg;base64,..." },
    "小白": { "time": "09:12", "img": null }
  },
  "2025-05-20": { ... }
}
```

- Top-level keys are `YYYY-MM-DD` date strings.
- Each member key maps to `{ time: "HH:MM", img: string|null }`.
- A member's absence from a date key means they have not checked in that day.

### Key functions

| Function | Purpose |
|----------|---------|
| `todayKey()` | Returns `YYYY-MM-DD` string for today |
| `formatDate(key)` | Formats a date key into Chinese display string with day-of-week |
| `loadData()` | Reads and parses `localStorage`; returns `{}` on error |
| `saveData(data)` | JSON-stringifies and writes to `localStorage` |
| `render()` | Full UI refresh — rebuilds member grid, progress bar, and history list |
| `openModal(name)` | Opens checkin dialog; if already checked in, offers undo via `confirm()` |
| `closeModal()` | Hides checkin modal |
| `confirmCheckin()` | Records checkin with current timestamp and optional screenshot |
| `showImg(src)` | Opens full-screen image preview overlay |

### Image compression

When a user uploads a screenshot, the app resizes it using `<canvas>`:
- Max width: 800 px (preserves aspect ratio)
- Format: JPEG at 75% quality
- Result stored as base64 data URL in localStorage

---

## CSS Architecture

### CSS custom properties (design tokens)

```css
:root {
  --bg: #f5f1e8;          /* warm off-white page background */
  --card: #ffffff;         /* card surface */
  --primary: #6c8e3f;      /* green — primary actions, checked state */
  --primary-dark: #54712f; /* darker green for headings/hover */
  --accent: #d97706;       /* amber — date display */
  --text: #2d3436;         /* body text */
  --muted: #7a7a7a;        /* secondary/placeholder text */
  --border: #e8e2d4;       /* card borders */
  --done: #6c8e3f;         /* alias for checked state */
  --pending: #d4d0c4;      /* unchecked / progress bar track */
}
```

### Responsive breakpoint

Only one breakpoint: `@media (max-width: 600px)` — reduces heading size and collapses the member grid to two columns.

### Naming conventions

CSS classes use lowercase hyphenated BEM-style names (`.member-card`, `.member-card.checked`, `.progress-fill`, `.btn-primary`). No CSS preprocessor — plain CSS only.

---

## Deployment

### Automatic (GitHub Actions)

Pushing to `main` triggers `.github/workflows/deploy.yml`, which:
1. Checks out the repo
2. Configures GitHub Pages
3. Uploads the whole repo root as the Pages artifact
4. Deploys to https://yunzhi6.github.io/frog-checkin/

No build step — the root `index.html` is served directly.

### Manual (Windows helper)

`一键更新.bat` prompts for a commit message then runs `git add . && git commit && git push`. Intended for non-technical team members to deploy updates without opening a terminal.

---

## Development Conventions

### Making changes

Because the entire app is one file, all edits happen in `index.html`. Structure within the file:

- **CSS changes** → edit inside `<style>` (lines 7–291)
- **HTML structure changes** → edit inside `<body>` (lines 293–345)
- **Logic changes** → edit inside `<script>` (lines 347–491)

### Adding or removing members

Change only the `MEMBERS` array at the top of the `<script>` block:

```js
const MEMBERS = ['小黄', '小白', '小蓝', '小绿', '小红'];
```

`render()` is data-driven; everything else (grid, progress, history counts) updates automatically.

### Theming

Update CSS custom properties in `:root` to retheme. No other files need changing.

### No build step needed

Open `index.html` directly in a browser to develop locally. No server, no `npm install`, no compilation. `python3 -m http.server` or any static file server works if you need a proper origin for `localStorage` (file:// shares storage across all local pages, which can cause cross-contamination during dev).

### No tests

There is no test infrastructure. Verify changes by opening the page in a browser and exercising the checkin flow manually.

---

## Important Constraints

- **Data is browser-local.** Each user's browser holds only their own copy. There is no sync between devices or users. Clearing browser data erases all checkin history.
- **No server.** Adding backend persistence, user authentication, or multi-device sync would require adding a backend — currently entirely out of scope.
- **Undo is destructive.** Clicking an already-checked member and confirming the prompt permanently deletes that day's checkin record for that member.
- **Image storage is expensive.** Base64-encoded images in `localStorage` consume quota quickly. The 800 px / 75% compression keeps single images ≈30–80 KB, but many images across many days can approach the ~5 MB `localStorage` limit.
- **No authentication.** Any team member (or anyone with access to the page) can check in or undo checkins for any member. This is by design — trust-based lightweight tool.
