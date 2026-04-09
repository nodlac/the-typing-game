# The Typing Game - Neovim Plugin

A privacy-first typing practice and analysis tool for Neovim, designed for programmers who want to improve their typing speed, accuracy, and vim efficiency.

## Features

### 1. Typing Tracking (Always-On)
- Tracks typing metrics whenever Neovim is open
- Segments: start on first keypress, end after 10s idle (configurable)
- Metrics: CPM, WPM, accuracy, total keystrokes, time in insert vs normal mode
- Stores aggregated data only — no raw keystroke sequences
- Privacy: all data stays local, optional encrypted storage

### 1b. Typo Pattern Tracking (Opt-In)
- Track wrong key → correct key pairs when immediately deleted
- Example: typed 'e' but meant 'r', deleted within 500ms → record `e→r`
- Dashboard shows keyboard heatmap of most-mistyped keys
- "Common confusions" list for targeted practice
- Progress tracking: are your worst keys improving?

### 2. Typing Tests
**Modes:**
- **Overlay**: Virtual text highlights over the reference text
- **Split**: Side-by-side with reference on left, typing on right

**Timer Options:**
- 1 minute, 2 minutes, 5 minutes, custom duration

**Code Samples:**
- Real open-source code (MIT/Apache 2.0/Bootstrap licensed only)
- 1000+ lines per language
- Random logical starting point (function start, line boundary)
- Automatic formatting handled (tabs, newlines)

**Languages:** Go, Python, TypeScript, C++, Ruby, HTML, CSS, Kotlin, Swift, Java, Elixir, OCaml, Haskell, SQL

**Anti-Cheat:**
- Paste/yank blocking during tests
- Session signature hash for result verification
- Time bounds checking

**Metrics:**
- CPM = (chars_output - chars_deleted) / expected_chars
- WPM = CPM / 5
- Accuracy = correct_chars / expected_chars

### 3. Gauntlet Mode
- 14-language cumulative typing challenge
- Each language: 30-50 lines building the same mini app
- Cumulative timer, one combined score
- Per-language leaderboards
- Same anti-cheat as typing tests

### 4. Vim Practice Games

#### Delete-Jump (Endless Survival)
- Lines appear and fill screen bottom-to-top
- Clear lines before they stack
- Speed increases over time
- **Tier 1:** Delete with vim motion (`d{motion}`)
- **Tier 2:** Type the line exactly, then it clears
- **Tier 3:** Copy, paste, edit the line
- Difficulty levels: easy/medium/hard

#### Vim Motions Game
- Practice horizontal movement: `f`, `F`, `t`, `T`, `w`, `W`, `e`, `E`, `b`, `B`
- Numeric counts: `3w`, `5f`
- Target practice, speed challenges

#### Vim Combos Game
- "Delete this line", "Copy 3 lines", "Jump to X and Y" puzzles
- Examples: `7kdd`, `8kyy`, `3jp`
- Challenge: complete the objective in minimum keystrokes

#### Macro Chess
- Given before/after state, find optimal macro in N keystrokes
- Progressive hints: 1st hint = partial solution, 2nd = full solution
- **Scoring:** 3 stars (no hints + optimal), 2 stars (1 hint), 1 star (2 hints), 0 stars (inefficient)

#### Symbols Game
- Practice all keyboard symbols in random sequences
- Focus on rarely-used characters: `{}[]()<>?!@#$%^&*`

#### Numbers Game
- Rapid number entry (row 3-4 of keyboard)
- Mix of integers, floats, scientific notation

### 5. Vim Efficiency Analysis (Opt-In)
- Track normal mode command frequency
- Compare to optimal equivalents
- Examples:
  - `xxxx` → suggest `3x`
  - `dw` → suggest `diw`
  - `yy` + `p` + `dd` → suggest `ddp`
- Clear prompts that this is local-only, never transmitted

### 6. Stats Dashboard
- Full historical view of all metrics
- Trends: WPM over time, accuracy over time
- Common mistake analysis (stored as frequency counts, not raw text)
- Per-language breakdown
- Leaderboard view (local + future server)

---

## Architecture

```
the-typing-game/
├── lua/the_typing_game/
│   ├── init.lua                    # Plugin entry, lazy config
│   ├── tracking/
│   │   ├── session.lua             # Active typing session state
│   │   ├── metrics.lua             # CPM, WPM, accuracy calculations
│   │   ├── persistence.lua         # SQLite/JSON storage layer
│   │   ├── keystrokes.lua           # Keystroke capture + analysis
│   │   └── typo_patterns.lua        # Wrong→correct key pair tracking
│   ├── tests/
│   │   ├── runner.lua              # Test state machine, timer
│   │   ├── modes/
│   │   │   ├── overlay.lua         # Virtual text + char-by-char validation
│   │   │   └── split.lua           # Side-by-side diff
│   │   ├── results.lua             # Post-test summary
│   │   └── anti_cheat.lua          # Paste blocking, signature generation
│   ├── gauntlet/
│   │   ├── runner.lua              # Gauntlet state machine
│   │   └── challenges.lua          # Per-language mini-app definitions
│   ├── games/
│   │   ├── delete_jump.lua         # Delete-jump survival game
│   │   ├── vim_motions.lua         # Motion practice
│   │   ├── vim_combos.lua          # Combo puzzles
│   │   ├── macro_chess.lua         # Macro challenges
│   │   ├── symbols.lua             # Symbol practice
│   │   └── numbers.lua             # Number entry practice
│   ├── code_samples/
│   │   ├── loader.lua              # Sample loading system
│   │   ├── github.lua              # GitHub URL fetching
│   │   └── custom.lua              # Local custom samples
│   ├── ui/
│   │   ├── dashboard.lua           # Full stats dashboard
│   │   ├── menu.lua                # Main menu
│   │   ├── test_view.lua           # Typing test view
│   │   └── game_view.lua           # Game views
│   ├── storage/
│   │   ├── sqlite.lua              # DB layer (optional)
│   │   └── json.lua                # JSON fallback
│   ├── leaderboard/
│   │   ├── local.lua               # Local leaderboard storage
│   │   └── signature.lua           # Session signatures, time bounds
│   └── utils/
│       ├── config.lua              # User preferences
│       └── privacy.lua             # Privacy prompts, local-only messaging
├── data/samples/                   # Code sample files
│   ├── go/                         # 1000+ lines, MIT/Apache licensed
│   ├── python/
│   ├── typescript/
│   ├── cpp/
│   ├── ruby/
│   ├── html/
│   ├── css/
│   ├── kotlin/
│   ├── swift/
│   ├── java/
│   ├── elixir/
│   ├── ocaml/
│   ├── haskell/
│   ├── sql/
│   └── gauntlet/                   # 30-50 line mini-apps per language
├── README.md
└── SPEC.md
```

---

## Implementation Phases

### Phase 1: Foundation (1-2 days)
- [ ] Plugin scaffolding with lazy.nvim config
- [ ] Basic keystroke tracking (start/stop on 10s idle)
- [ ] Session metrics: CPM, accuracy, total time
- [ ] Typo pattern tracking (opt-in): wrong→correct key pair detection
- [ ] JSON persistence layer with privacy toggle
- [ ] Gather code samples for all 14 languages (1000+ lines each)
- [ ] Sample loader with GitHub URL support
- [ ] Custom sample path support

### Phase 2: Typing Tests (2-3 days)
- [ ] Test runner with 1m/2m/5m/custom timers
- [ ] Random start point selection (logical boundaries)
- [ ] Overlay mode: virtual text highlighting (green/red/dim)
- [ ] Split mode: side-by-side view
- [ ] Anti-cheat: register blocking, paste detection
- [ ] Results screen: CPM, WPM, accuracy, errors per category
- [ ] Session signature generation for leaderboards

### Phase 3: Dashboard & Stats (1-2 days)
- [ ] Full stats dashboard UI
- [ ] Historical trends visualization
- [ ] Common mistake frequency analysis
- [ ] Per-language breakdown
- [ ] Local leaderboard storage

### Phase 4: Gauntlet (1-2 days)
- [ ] Gauntlet challenge definitions (same mini-app per language)
- [ ] Cumulative timer system
- [ ] Per-language splits + combined score
- [ ] Leaderboard integration

### Phase 5: Games (2-3 days)
- [ ] Symbols game
- [ ] Numbers game
- [ ] Vim motions game with difficulty levels
- [ ] Vim combos game
- [ ] Delete-jump game (3 tiers, endless survival)
- [ ] Macro chess with hint system

### Phase 6: Vim Efficiency (1 day)
- [ ] Command sequence tracking (opt-in)
- [ ] Efficiency analysis engine
- [ ] Suggestions for optimal equivalents
- [ ] Clear privacy prompts

### Phase 7: Polish (1 day)
- [ ] README with privacy documentation
- [ ] Config options (keybindings, durations, privacy mode)
- [ ] Edge case handling (special keys, Unicode)
- [ ] Optional: sound effects infrastructure

### Phase 8: Future (Phase 2)
- [ ] Self-hosted leaderboard server
- [ ] Global rankings

---

## Privacy

**What we store:**
- Aggregated metrics (total chars typed, accuracy buckets)
- Session timestamps and duration
- Mistake frequencies (what keys/symbols, not raw sequences)
- Typo patterns (if enabled): wrong_key→correct_key pairs
- Leaderboard scores with signatures

**What we NEVER store:**
- Raw keystroke sequences
- Deleted content
- Copied text from tests
- Any data transmitted over network (by default)

**Data stays on your machine.** All storage is local (JSON or SQLite). Optional encryption at rest.

---

## Configuration

```lua
require('the-typing-game').setup({
  -- Privacy
  privacy_mode = false,           -- Session-only, no persistence
  encryption = false,             -- Encrypt stored data
  
  -- Tracking
  idle_timeout = 10,              -- Seconds before session ends
  track_typo_patterns = false,    -- Track wrong→correct key pairs (opt-in)
  
  -- Tests
  default_duration = 60,          -- Default test length in seconds
  languages = { 'go', 'python' }, -- Languages to include
  
  -- Leaderboard
  enable_leaderboard = true,      -- Local leaderboard
  -- future: server = 'https://your-server.com'
  
  -- Vim efficiency tracking
  track_vim_efficiency = false,   -- Opt-in
  
  -- Custom samples
  custom_samples = {
    github = {},                  -- { 'owner/repo', 'path' }
    local = {},                   -- { '~/path/to/snippets' }
  },
})
```

Commands:
- `:TypingGame` — Open main menu
- `:TypingGame test` — Start typing test
- `:TypingGame gauntlet` — Start gauntlet
- `:TypingGame dashboard` — View stats
- `:TypingGame game <name>` — Start specific game

---

## Dependencies

**Required:**
- Neovim 0.10+ (compatible with 0.9+)
- lua >= 5.1

**Optional:**
- `sqlite.nvim` — For SQLite storage (falls back to JSON)

**Recommended:**
- `nui.nvim` — For UI components (uses vim.ui fallback if missing)

---

## License

MIT
