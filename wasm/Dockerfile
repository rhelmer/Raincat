# syntax=docker/dockerfile:1.7-labs

FROM ubuntu:noble AS build

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    USER_NAME=builder \
    UID=1000 \
    GID=1000

RUN --mount=type=cache,id=apt-cache,target=/var/cache/apt \
    --mount=type=cache,id=apt-libs,target=/var/lib/apt \
    apt-get update && \
    apt-get install -y --no-install-recommends \
      sudo git curl ca-certificates locales build-essential \
      libffi-dev libgmp-dev jq zstd nodejs npm unzip && \
    apt-get clean && rm -rf /var/lib/apt/lists/* && \
    sed -i 's/^# *en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen && locale-gen

RUN groupadd -g "$GID" -o "$USER_NAME" && \
    useradd -l -m -u "$UID" -g "$GID" -G sudo -o -s /bin/bash "$USER_NAME" && \
    echo '%sudo ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

USER $USER_NAME
WORKDIR /home/$USER_NAME

ENV GHCUP_INSTALL_BASE_PREFIX=/home/$USER_NAME \
    HOME=/home/$USER_NAME \
    PATH=/home/$USER_NAME/.cabal/bin:/home/$USER_NAME/.ghcup/bin:$PATH \
    BOOTSTRAP_HASKELL_NONINTERACTIVE=1 \
    BOOTSTRAP_HASKELL_NO_UPGRADE=1 \
    BOOTSTRAP_HASKELL_MINIMAL=1 \
    BOOTSTRAP_HASKELL_INSTALL=0

RUN curl -fsSL https://get-ghcup.haskell.org -o /tmp/get-ghcup.sh && \
    chmod +x /tmp/get-ghcup.sh && /tmp/get-ghcup.sh && \
    test -x "$HOME/.ghcup/bin/ghcup" && \
    curl https://gitlab.haskell.org/haskell-wasm/ghc-wasm-meta/-/raw/master/bootstrap.sh \
      -o /tmp/wasm-bootstrap.sh && \
    chmod +x /tmp/wasm-bootstrap.sh && /tmp/wasm-bootstrap.sh && \
    ghcup install cabal 3.14

COPY --chown=$USER_NAME:$USER_NAME Raincat.cabal cabal.project Setup.lhs LICENSE /app/
WORKDIR /app

RUN source ~/.ghc-wasm/env && \
    mkdir -p "$HOME/.cabal" && \
    cabal update && \
    cabal build -f wasm --only-dependencies \
      --with-compiler=wasm32-wasi-ghc \
      --with-hc-pkg=wasm32-wasi-ghc-pkg \
      --with-hsc2hs=wasm32-wasi-hsc2hs

COPY --chown=$USER_NAME:$USER_NAME src/ /app/src/
COPY --chown=$USER_NAME:$USER_NAME src-wasm/ /app/src-wasm/
COPY --chown=$USER_NAME:$USER_NAME data/ /app/data/

RUN source ~/.ghc-wasm/env && \
    cabal build -f wasm \
      --with-compiler=wasm32-wasi-ghc \
      --with-hc-pkg=wasm32-wasi-ghc-pkg \
      --with-hsc2hs=wasm32-wasi-hsc2hs && \
    WASM=$(find dist-newstyle -name "raincat.wasm" -type f | head -n 1) && \
    LIBDIR=$(wasm32-wasi-ghc --print-libdir) && \
    mkdir -p /app/export && \
    node "$LIBDIR/post-link.mjs" -i "$WASM" -o /app/export/ghc_wasm_jsffi.js && \
    cp "$WASM" /app/export/raincat.wasm

FROM scratch AS export
COPY --from=build /app/export/raincat.wasm /raincat.wasm
COPY --from=build /app/export/ghc_wasm_jsffi.js /ghc_wasm_jsffi.js
