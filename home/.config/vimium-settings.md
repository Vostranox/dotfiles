# Custom key mappings

```
map o scrollPageDown
map u scrollPageUp

map h goBack
map a scrollDown
map e scrollUp
map i goForward
map E previousTab
map A nextTab

map , performFind
map . performBackwardsFind

map l reload
map c Vomnibar.activate
map C Vomnibar.activateInNewTab

map r LinkHints.activateMode
map R LinkHints.activateModeToOpenInNewTab
map t enterInsertMode
map s enterFindMode

map + scrollToTop
map - scrollToBottom
```

# Characters used for link hints

```
nrtsgyhaeildcfou
```

# CSS for Vimium UI

Paste one palette and the shared rules into Vimium's custom CSS field.

## Solarized Dark Minimal

```css
:root, :host {
  --hint-bg: #b58900;
  --hint-text: #002b36;
  --hint-match: #073642;
  --find-bg: #2aa198;
  --find-text: #002b36;
}
```

## Gruber

```css
:root, :host {
  --hint-bg: #f0ca54;
  --hint-text: #000000;
  --hint-match: #484848;
  --find-bg: #87bc61;
  --find-text: #181818;
}
```

## Shared rules

```css
div > .vimiumHintMarker {
  background: var(--hint-bg);
  border: 1px solid var(--find-text);
}

div > .vimiumHintMarker span {
  color: var(--hint-text);
  font-weight: bold;
  font-size: 12px;
  text-shadow: none;
}

div > .vimiumHintMarker > .matchingCharacter {
  color: var(--hint-match);
}

body.vimium-find-mode ::selection,
body.vimiumFindMode ::selection,
body::selection,
body *::selection {
  background-color: var(--find-bg) !important;
  color: var(--find-text) !important;
  text-shadow: none !important;
}
```
