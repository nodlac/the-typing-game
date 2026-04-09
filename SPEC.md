# The Typing Game - Specification

## Overview

A Neovim plugin for typing practice and analysis, designed for programmers. Two main components:

1. **Typing Tracker** — Passive tracking of typing metrics whenever Neovim is open
2. **Typing Tests & Games** — Active practice with code samples and vim skill games

**Core principle:** Privacy-first. All data stays local.

---

## 1. Typing Tracker

### Session Management

| Property | Value |
|----------|-------|
| Session start | First keypress |
| Session end | 10 seconds of idle (configurable) |
| Data granularity | Aggregated counts only |

### Metrics Collected

| Metric | Formula | Storage |
|--------|---------|---------|
| Total keystrokes | Count | Yes |
| Characters output | Output - Deleted | Yes |
| Expected characters | Per segment | Yes |
| Accuracy | correct / expected | Yes |
| CPM | chars_output / minutes | Yes |
| WPM | CPM / 5 | Yes |
| Insert mode time | Timer | Yes |
| Normal mode time | Timer | Yes |

### Mistake Tracking

**Basic tracking (always on):**
- Track which **keys** are frequently mistyped (frequency count)
- Track which **symbols** cause errors
- **DO NOT** store raw keystroke sequences
- **DO NOT** store deleted content

**Detailed mistake tracking (opt-in):**
When enabled, track typo patterns:

| Wrong Key | → | Correct Key | Count |
|-----------|---|-------------|-------|
| e | | r | 42 |
| i | | o | 38 |
| s | | a | 31 |

**How it works:**
1. User types a character
2. If wrong and immediately deleted (within 500ms), record `{wrong_key, correct_key}`
3. Aggregate across sessions

**Why opt-in:** This tracks individual key presses (not sequences), but users should explicitly enable it.

**Dashboard visualization:**
- Heatmap of keyboard showing most-mistyped keys
- "Common confusions" list (e.g., "You often type 'e' when you mean 'r'")
- Progress tracking: are you improving on your worst keys?

### Privacy Mode

When enabled:
- No data persisted to disk
- All metrics exist only for current session
- Cleared on Neovim exit

---

## 2. Typing Tests

### Timer Options

| Option | Duration |
|--------|----------|
| Quick | 30 seconds |
| Standard | 1 minute |
| Extended | 2 minutes |
| Long | 5 minutes |
| Custom | User-specified |

### Code Samples

**Requirements:**
- 1000+ lines per language
- Real open-source code (MIT/Apache 2.0/Bootstrap only)
- No GPL/LGPL/AGPL
- Proper formatting (tabs, newlines) handled automatically

**Languages:**
Go, Python, TypeScript, C++, Ruby, HTML, CSS, Kotlin, Swift, Java, Elixir, OCaml, Haskell, SQL

**Start Point Selection:**
- Random, but must be a logical boundary
- Options: function start, class start, line after `{`, blank line
- Never start mid-token or mid-word

### Test Modes

**Overlay Mode:**
```
Reference text with inline highlights
  - Green: Correct characters
  - Red: Current position / errors
  - Dim: Remaining text
```

**Split Mode:**
```
┌─────────────────────────────────────┐
│ Reference          │  Your Typing   │
├─────────────────────────────────────┤
│ func main() {     │ func main() {  │
│   fmt.Println     │  fmt.Printl_   │
│ }                 │  _              │
└─────────────────────────────────────┘
```

### Anti-Cheat

| Mechanism | Implementation |
|-----------|----------------|
| Paste blocking | Clear registers, set nomodifiable except typing region |
| Paste detection | Monitor `<C-v>`, invalidate session on paste |
| Yanked text blocking | Block `"+` and `"*` registers during test |
| Session signature | SHA256 hash of (result + timestamp + random_nonce) |
| Time bounds | Reject impossible times (e.g., 1000 chars in 5s) |

### Scoring

```
CPM = (characters_output - characters_deleted) / minutes
WPM = CPM / 5
Accuracy = correct_characters / expected_characters
```

---

## 3. Gauntlet Mode

### Structure

- 14 languages, one mini-app per language
- Each mini-app: 30-50 lines
- Same functionality across languages (e.g., HTTP server with routing)
- Cumulative timer for full gauntlet

### Challenges per Language

Each gauntlet challenge implements the same mini-app:
1. Variable declarations
2. Function/method definition
3. HTTP server or equivalent
4. Routing/endpoints
5. Data structures (struct/class/type)
6. Error handling
7. Tests or main function

### Leaderboard

**Tracking:**
- Full gauntlet time
- Per-language best time

**Integrity:**
- Session signatures
- Time bounds (minimum viable time based on total characters)

---

## 4. Games

### Delete-Jump (Endless Survival)

**Gameplay:**
- Lines spawn at bottom, rise toward top
- Clear lines before screen fills
- Speed increases over time
- Game over when lines reach top

**Difficulty Tiers:**

| Tier | Clear Method | Focus |
|------|--------------|-------|
| 1 | `d{motion}` | Vim motion speed |
| 2 | Type exact line, then auto-clear | Accuracy + speed |
| 3 | Copy, paste, edit, then clear | Full workflow |

**Difficulty Levels:**
- Easy: 1 line every 3s, slow rise
- Medium: 1 line every 2s, medium rise
- Hard: 1 line every 1s, fast rise

### Vim Motions Game

**Targets:**
- `f`, `F` — find character
- `t`, `T` — until character
- `w`, `W` — word forward
- `e`, `E` — end of word
- `b`, `B` — back word
- Numeric prefixes: `3w`, `5f`

**Modes:**
- Target practice: click target with motion
- Speed challenge: clear all targets in order as fast as possible
- Precision: exact position required

### Vim Combos Game

**Puzzles:**
- "Delete this line" → `dd`
- "Copy 3 lines below" → `3yy`
- "Jump to function and delete it" → `]]dd`
- "Swap these two words" → complex sequences

**Challenge format:**
- Before/after state shown
- User must execute in minimum keystrokes
- Hints available with score penalty

### Macro Chess

**Concept:** Given a before/after text state, find the optimal macro in N keystrokes.

**Example:**
```
Before: [hello world]
After:  [WORLD hello]

Hint 1: q...q @.
Hint 2: qqyePjqxePxp
```

**Scoring:**
| Condition | Stars |
|------------|-------|
| Optimal solution, no hints | 3 |
| Optimal solution, 1 hint | 2 |
| Correct solution, 2 hints | 1 |
| Inefficient solution | 0 |

### Symbols Game

**Content:**
- All keyboard symbols in random sequences
- Focus on: `{}[]()<>?!@#$%^&*|\~`
- Common programming patterns: `{}`, `[]`, `()`, `->`, `=>`, `!=`

### Numbers Game

**Content:**
- Integers: `12345`
- Floats: `3.14159`
- Scientific: `1e10`, `2.5e-3`
- Hex: `0xFF`
- Binary: `0b1010`

---

## 5. Vim Efficiency Analysis (Opt-In)

**Tracked (if enabled):**
- Command frequency in normal mode
- Motion usage patterns
- Repeat counts (`3x` vs `xxx`)

**Suggestions:**
| Pattern | Suggestion |
|---------|------------|
| `xxxx` | `4x` or `4lX` |
| `dw` | `diw` (if word only) |
| `yy` + `p` + `dd` | `ddp` |
| `i...<esc>` | `ci{` or `ci"` |
| `0v$y` | `y$` (from start) |

**Privacy Prompts:**
- Clear message: "Vim efficiency tracking is LOCAL ONLY"
- Explain what is/isn't stored
- Easy opt-out

---

## 6. Dashboard

### Views

1. **Session Stats** — Current session summary
2. **Historical Trends** — WPM/accuracy over time (charts)
3. **Mistake Analysis** — Common errors by key/symbol
4. **Per-Language Stats** — Breakdown by language
5. **Leaderboards** — Local (and future server)

### Data Stored

| Data | Format |
|------|--------|
| Session date | ISO timestamp |
| Duration | seconds |
| Total chars | integer |
| Correct chars | integer |
| CPM | float |
| WPM | float |
| Accuracy | percentage |
| Language | string |
| Game mode | string |
| Score/stars | integer |

---

## 7. Storage

### Options

1. **JSON** (default) — Plain text, human-readable
2. **SQLite** (optional) — Faster queries, encrypted at rest

### Schema (SQLite)

```sql
CREATE TABLE sessions (
  id INTEGER PRIMARY KEY,
  timestamp TEXT,
  duration INTEGER,
  total_chars INTEGER,
  correct_chars INTEGER,
  cpm REAL,
  wpm REAL,
  accuracy REAL,
  language TEXT,
  mode TEXT
);

CREATE TABLE mistakes (
  id INTEGER PRIMARY KEY,
  key TEXT,
  frequency INTEGER,
  last_seen TEXT
);

-- Detailed typo tracking (opt-in)
CREATE TABLE typo_patterns (
  id INTEGER PRIMARY KEY,
  wrong_key TEXT,
  correct_key TEXT,
  frequency INTEGER,
  last_seen TEXT
);

CREATE TABLE leaderboard (
  id INTEGER PRIMARY KEY,
  mode TEXT,
  language TEXT,
  score REAL,
  signature TEXT,
  timestamp TEXT
);

CREATE TABLE vim_commands (
  id INTEGER PRIMARY KEY,
  command TEXT,
  frequency INTEGER
);
```

### Encryption

- Optional using `scrypt` or similar
- Key derived from machine ID (not user-provided password)
- Can be disabled for debugging

---

## 8. Configuration Defaults

```lua
{
  -- Privacy
  privacy_mode = false,
  encryption = false,
  
  -- Tracking
  idle_timeout = 10,
  track_insert_normal_ratio = true,
  track_typo_patterns = false,    -- Track wrong→correct key pairs (opt-in)
  
  -- Tests
  default_duration = 60,
  default_language = 'typescript',
  
  -- Leaderboard
  enable_leaderboard = true,
  
  -- Vim efficiency
  track_vim_efficiency = false,
  
  -- UI
  show_session_stats = false,  -- Inline status in buffer
  
  -- Samples
  custom_samples = {
    github = {},
    local_paths = {}
  }
}
```

---

## 9. Commands

| Command | Description |
|---------|-------------|
| `:TypingGame` | Open main menu |
| `:TypingGame test [lang] [duration]` | Start typing test |
| `:TypingGame gauntlet` | Start gauntlet |
| `:TypingGame dashboard` | View stats dashboard |
| `:TypingGame game delete-jump [tier]` | Start delete-jump game |
| `:TypingGame game vim-motions` | Start vim motions game |
| `:TypingGame game vim-combos` | Start vim combos game |
| `:TypingGame game macro-chess` | Start macro chess |
| `:TypingGame game symbols` | Start symbols game |
| `:TypingGame game numbers` | Start numbers game |
| `:TypingGame leaderboard` | View leaderboards |
| `:TypingGame stats` | Quick session stats |
| `:TypingGame config` | Open config |

---

## 10. Keymaps

Minimal keymaps to avoid conflicts:

- No default `<leader>` bindings
- All interaction via commands
- Optional `<Plug>` mappings for power users

---

## 11. Dependencies

| Dependency | Required | Fallback |
|------------|----------|----------|
| Neovim 0.9+ | Yes | N/A |
| lua 5.1+ | Yes | N/A |
| nui.nvim | No | vim.ui |
| sqlite.nvim | No | JSON |

---

## 12. Privacy Policy (in-code)

Displayed on first enable and in README:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
THE TYPING GAME - PRIVACY NOTICE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

This plugin stores data LOCALLY on your machine.

What we store:
  ✓ Aggregated metrics (WPM, accuracy, time)
  ✓ Mistake frequencies (what keys, not sequences)
  ✓ Session timestamps
  ✓ Leaderboard scores
  ✓ Typo patterns (if enabled: wrong_key→correct_key pairs)

What we NEVER store:
  ✗ Raw keystroke sequences
  ✗ Deleted content
  ✗ Copied text
  ✗ Any data remotely (by default)

Your data never leaves your machine.

Privacy controls:
  - privacy_mode: No data persisted to disk
  - track_typo_patterns: OFF by default, opt-in only
  - track_vim_efficiency: OFF by default, opt-in only

Learn more: :h the-typing-game-privacy
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

## 13. Future Enhancements (Phase 2)

- Self-hosted leaderboard server
- Global rankings
- Sync across machines
- Community code samples
- Social features (challenges, races)
