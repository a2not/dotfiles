; extends

; Highlight Jinja (`{{ ... }}`, `{% ... %}`) inside YAML scalars, which is how
; Ansible tasks and vars embed templating. The full `jinja` grammar handles
; mixed text + tags; `jinja_inline` would only parse the expression itself.
; NOTE: `#match?` is Vim regex in Neovim 0.12; `#lua-match?` takes a Lua pattern,
; where `%` is the escape character (`{[{%%]` = `{` then `{` or `%`).
([
  (plain_scalar)
  (single_quote_scalar)
  (double_quote_scalar)
  (block_scalar)
] @injection.content
  (#lua-match? @injection.content "{[{%%]")
  (#set! injection.language "jinja"))
