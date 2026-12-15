; extends

; Highlight Jinja (`{{ ... }}`, `{% ... %}`) inside YAML scalars, which is how
; Ansible tasks and vars embed templating. The full `jinja` grammar handles
; mixed text + tags; `jinja_inline` would only parse the expression itself.
; NOTE: `#match?` is Vim regex in Neovim 0.12; use `#lua-match?` for Lua patterns.
; Lua patterns have no alternation, so `{{` and `{%` need separate patterns.
([
  (plain_scalar)
  (single_quote_scalar)
  (double_quote_scalar)
  (block_scalar)
] @injection.content
  (#lua-match? @injection.content "{{")
  (#set! injection.language "jinja"))

([
  (plain_scalar)
  (single_quote_scalar)
  (double_quote_scalar)
  (block_scalar)
] @injection.content
  (#lua-match? @injection.content "{%%")
  (#set! injection.language "jinja"))
