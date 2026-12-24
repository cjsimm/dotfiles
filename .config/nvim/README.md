# Neovim

Pause after `Space` or `Space g` to see which-key suggestions. Lualine shows pending commands such as `3d` beside the file icon. Below 80 columns it hides the Git branch to leave room for the filename.

Tree-sitter Context is on trial. It pins up to two lines of enclosing code. Run `:TSContext toggle` to compare with and without it in the current session. To end the trial, set `enabled = false` in [the plugin spec](lua/plugins/treesitter-context.lua).

## Shortcut ideas for later

These are proposals only. Press the keys in sequence. Uppercase letters use Shift.

| Proposed keys | Action | Implementation |
| --- | --- | --- |
| `Space n` | Review notifications | `Snacks.picker.notifications()` |
| `Space fR` | Reopen recent files | `Snacks.picker.recent()` |
| `Space fS` | Find workspace symbols | `Snacks.picker.lsp_workspace_symbols()` |
| `Space fw` | Search for the word under the cursor | `Snacks.picker.grep_word()` |
| `Space .` | Toggle a scratch buffer | `Snacks.scratch()` |
| `]]` / `[[` | Jump to the next or previous highlighted reference | `Snacks.words.jump(1)` / `Snacks.words.jump(-1)` |
| `Space f"` | Browse registers | `Snacks.picker.registers()` |
| Undecided | Explore callers and callees | `Snacks.picker.lsp_incoming_calls()` / `Snacks.picker.lsp_outgoing_calls()` |
| Existing fold commands | Fold by syntax | Use `vim.treesitter.foldexpr()` with expression folding |

Workspace symbols, reference highlighting and call hierarchies depend on the language server. Keep `Space fr` for resuming the picker and `Space fs` for document symbols.
