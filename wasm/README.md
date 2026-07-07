# Raincat WebAssembly build

This directory contains the browser build for Raincat, compiled with the
[GHC WebAssembly backend](https://gitlab.haskell.org/haskell-wasm/ghc-wasm-meta).

## Architecture

The port keeps almost all game logic in `src/` and swaps platform-specific code
via Cabal's `wasm` flag:

| Directory    | Role                                              |
|-------------|---------------------------------------------------|
| `src/`      | Shared game logic (cat, levels, items, rain, …)   |
| `src-native/` | Desktop: GLUT + OpenGL + SDL2 (original stack)  |
| `src-wasm/` | Browser: Canvas 2D + Web Audio via JavaScript FFI |

## Prerequisites

- Docker (recommended), or a local install of [ghc-wasm-meta](https://gitlab.haskell.org/haskell-wasm/ghc-wasm-meta)

## Build (Docker)

```bash
./wasm/build.sh
cd wasm/dist
python3 -m http.server 8000
```

Open http://localhost:8000

## Build (local toolchain)

If you already have `wasm32-wasi-ghc` on your PATH:

```bash
source ~/.ghc-wasm/env
cabal build -f wasm \
  --with-compiler=wasm32-wasi-ghc \
  --with-hc-pkg=wasm32-wasi-ghc-pkg \
  --with-hsc2hs=wasm32-wasi-hsc2hs

# Generate JS FFI glue and copy assets into wasm/dist/ — see build.sh for details
```

## Controls

Same as the desktop game:

- Arrow keys: pan camera
- Space: start/stop the cat
- Left click: place/use items
- Right click: erase items
- Escape: menu navigation

Click the canvas first so it receives keyboard focus.

### Mobile / touch

On phones and tablets the game scales to fit the screen (internal resolution stays
1024×768). Touch input maps to mouse buttons:

- **Tap / drag** — left click (menus, items, GO button)
- **Long press (~0.5s)** — right click (erase item)
- **On-screen D-pad** — arrow keys (pan camera during gameplay)

Landscape orientation gives the largest play area. First load is ~13 MB (WASM +
sprites); use Wi‑Fi if possible.

## Status

This is an initial WASM port. Known limitations:

- Audio uses HTML5 `<audio>` (may require a user gesture before playing)
- Text rendering uses Canvas 2D fonts instead of GLUT bitmap fonts
- Performance has not been profiled in browsers yet

Native desktop builds are unchanged:

```bash
cabal build
cabal run raincat
```

## Deploy (Cloudflare Pages)

Production URL: https://raincat-web.pages.dev/

Custom domain (pending DNS): https://raincat-web.moonfroggy.com/

```bash
./wasm/build.sh
wrangler pages deploy wasm/dist --project-name=raincat-web --branch=master
```

If the custom domain does not resolve, add a proxied CNAME in the `moonfroggy.com`
zone: `raincat-web` → `raincat-web.pages.dev`.
