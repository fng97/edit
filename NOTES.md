# Notes

- Rendering optimisation ideas:
  - Use repeat (REP) when implementing splat?
  - Move cursor instead of sending multiple spaces (splat special case)?
  - Faster if everything fits in render buffer? 16K is not enough at 400x300.

## TODO

- Add lower/uppercase toggling (`u`, `U`).
- Add comment toggling.
- Add `{`, `}`, and `_` motions.
- Add `%` motion. Maybe call it `m` for matching?
- Add `*` motion.
- Better selection (keep it one-key). The selection is the state. Each key
  computes its object from the cursor. If the selection already equals it, the
  key grows it instead. Anchor at the head, cursor at the tail, snap updated.
  - `s` word (same `characterKind`), again grows to the token (`W`/`E`/`B`).
  - `}`/`{` paragraph (linewise), again extends to the next/previous one.
  - ``"`` inside the nearest quotes on the line (", ', `), again includes them.
  - `(` inside the nearest enclosing `()`/`[]`/`{}`, again includes the
    brackets, then the next pair out. `)` same but brackets included.
- Basic find and replace.
- Bring back weighting strategies. Swarm the strategies themselves. Make the
  file look like a file. Same for file name.
- Add grid writer that renders output so we can check things like cursor
  position, scroll (printed too many lines), etc in fuzzer.
  - Good place to inject write failures.
  - Feed each frame through `Parser`. Fail on unknown sequences.
  - Track highlight to check the selection?
- Add visual fuzzing repro replay tool. Draw frames from the grid. Salvage
  `ai/repro-replay` and `ai/repro-subprocess` (replay in a child, open at the
  crash).
- Undo. Use a ring buffer for fixed-size, overwriting oldest entries.
  - Fuzz: undo all and expect the loaded file, redo all and expect the end.
  - Record each edit in replace as the offset, the new text's length and the old
    bytes.
  - On undo, the bytes about to be overwritten become the redo record.
  - Group by normal-mode tick and by insert session.
  - For formatting changes, trim the common prefix and suffix and record the
    middle as one edit.
- Add basic in-file go-to-definition. Search for:
  - `fn search_term`
  - `const search_term`
- Add searching in new tab using Ghostty CLI + fzf utils. Searches include Zig
  sources.
  - go-to-definition
  - grep
  - file search
  - grep selection

- Word motion improvements: Remove '_' from `alphanumeric`. Make it recognise
  camelCase?
- Add hard wrapping functionality (e.g. for git message formatting).
- Add AFL++ fuzzer.
- Detect external changes to file.
- Add an abstraction for editing (e.g. prompt should behave the same as insert
  mode).
  - Add keybinds (e.g. CTRL+W to delete word).
- Add timing instrumentation. Is 2ms max reasonable per-tick?
- Optimise rendering: keep render the same but double buffer and cell diff.
  Let's us keep rendering simple while reducing writes.
  - Once implemented, do it twice in debug mode so we can compare the result of
    both directly (e.g. using libghostty-vt).
- Regex search.
- Regex find and replace.
- Regression replay tests: Add capture mode that records the following so that
  we can replay through the editor and assert we get the same file at the end.
  - raw stdin bytes
  - starting file bytes
  - file path
  - `--goto` position if used
  - saved file bytes (end state)
