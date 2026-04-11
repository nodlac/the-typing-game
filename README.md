# The Typing Game

A privacy-first typing practice and analysis tool for Neovim, designed for programmers.

## Features

### Typing Tracker
- Tracks typing metrics whenever Neovim is open
- Segments sessions based on idle time (default: 10s)
- Metrics: CPM, WPM, accuracy, insert/normal mode ratio
- Privacy: all data stays local

### Typing Tests
- Real code samples for 14 languages
- Timed tests: 1m, 2m, 5m, or custom duration
- Overlay and split modes
- Anti-cheat: paste blocking, session signatures

### Gauntlet Mode
- 14-language cumulative typing challenge
- Same mini-app (HTTP server) in each language
- Per-language and combined leaderboards

### Practice Games
- **Delete-Jump**: Endless survival, clear lines before screen fills
- **Vim Motions**: Practice f/F/t/T/w/W/e/b commands
- **Vim Combos**: Complete objectives in minimum keystrokes
- **Macro Chess**: Find optimal macros with hint system
- **Symbols**: All keyboard symbols practice
- **Numbers**: Rapid number entry

### Vim Efficiency Analysis (Opt-In)
- Track command frequency
- Suggestions for optimal equivalents
- Local-only, never transmitted

## Installation

### lazy.nvim
```lua
{
  "the-typing-game/the-typing-game",
  config = function()
    require("the-typing-game").setup({
      track_typo_patterns = true,  -- Enable wrong->correct key tracking
    })
  end
}
```

## Configuration

```lua
require("the-typing-game").setup({
  -- Privacy
  privacy_mode = false,          -- Session-only, no persistence
  encryption = false,            -- Encrypt stored data
  
  -- Tracking
  idle_timeout = 10,            -- Seconds before session ends
  track_typo_patterns = false,   -- Track wrong→correct key pairs
  track_vim_efficiency = false, -- Track vim command usage
  
  -- Tests
  default_duration = 60,        -- Default test length in seconds
  default_language = "typescript",
  
  -- Leaderboard
  enable_leaderboard = true,
  
  -- Custom samples
  custom_samples = {
    github = {},                -- { "owner/repo", "path/to/file" }
    local_paths = {},          -- { "~/path/to/snippets" }
  },
})
```

## Commands

| Command | Description |
|---------|-------------|
| `:TypingGame` | Open main menu |
| `:TypingGame test [lang] [duration]` | Start typing test |
| `:TypingGame gauntlet` | Start gauntlet |
| `:TypingGame dashboard` | View stats |
| `:TypingGame leaderboard` | View leaderboards |
| `:TypingGame stats` | Quick session stats |
| `:TypingGame game delete-jump` | Start delete-jump game |
| `:TypingGame game vim-motions` | Start vim motions game |
| `:TypingGame game vim-combos` | Start vim combos game |
| `:TypingGame game macro-chess` | Start macro chess |
| `:TypingGame game symbols` | Start symbols game |
| `:TypingGame game numbers` | Start numbers game |

## Privacy

**What we store:**
- Aggregated metrics (WPM, CPM, accuracy, time)
- Mistake frequencies (what keys, not sequences)
- Session timestamps
- Leaderboard scores with signatures

**What we NEVER store:**
- Raw keystroke sequences
- Deleted content
- Copied text
- Any data remotely

**Data stays on your machine.** All storage is local (JSON).

## Known Issues / Warnings

### Copy/Paste During Tests
This plugin does NOT currently block copy/paste during typing tests. For a practice tool where:
- You can jump between buffers
- Someone could paste the entire reference text and copy it back
- This isn't suited for competitive leaderboards without anti-cheat

**Mitigation ideas for future:**
- Use a truly isolated buffer (no access to other buffers)
- Track paste events and invalidate scores
- Use a scratch buffer that can't access the buffer list

## License

MIT
