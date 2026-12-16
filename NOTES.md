# Notes

- Rendering optimisation ideas:
  - Use repeat (REP) when implementing splat?
  - Move cursor instead of sending multiple spaces (splat special case)?
  - Faster if everything fits in render buffer? 16K is not enough at 400x300.

## TODO

- Add lower/uppercase toggling (`u`, `U`).
- Add comment toggling.
- Add `{`, `}`, and `_` motions.
- Add `%` motion.
- Add `*` motion.
- Yank, cut, and paste using system clipboard: `CSI ? 2004 h`, `CSI ? 2004 l`,
  `CSI 200 ~`, and `CSI 201 ~`.
- Newlines should be included when highlighting. Highlighting doesn't work on a
  blank cell so print a space for newlines.
- Add basic in-file go-to-definition. Search for:
  - `fn search_term`
  - `const search_term`
- Add searching in new tab using Ghostty CLI + fzf utils. Searches include Zig
  sources.
  - go-to-definition
  - grep
  - file search
  - grep selection

- Add grid writer that renders output so we can check things like cursor
  position, scroll (printed too many lines), etc.
- Add some mutation testing to better gauge test coverage.
  - Add tests for every error path. Maybe I can have something similar to fuzzer
    but only generates errors we need to be able to handle.
- Undo. Use a ring buffer for fixed-size, overwriting oldest entries.
  - Sketch out implementation, then compare with Vim, Helix, Flow.
  - Diff for formatting changes?
- Allow tabs (without converting to spaces). Have to update all text functions
  to be aware that size != cols.
- Word motion improvements: Remove '_' from `alphanumeric`. Make it recognise
  camelCase?
- Add hard wrapping functionality (e.g. for git message formatting).
- Bring back weighting strategies. Swarm the strategies themselves. Make the
  file look like a file. Same for file name.
- Add custom in-process fuzzer. Use normal tests that do short runs then use a
  fuzz filter for longer runs like benchmarks?
- Add AFL++ fuzzer.
- Detect external changes to file.
- Basic find and replace.
- Add an abstraction for editing (e.g. prompt should behave the same as insert
  mode).
  - Can command prompt use scratch buffer and just limit on viewport width?
  - Add keybinds (e.g. CTRL+W to delete word).
- Add timing instrumentation. Is 2ms max reasonable per-tick?
- Add visual fuzzing repro replay tool.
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
