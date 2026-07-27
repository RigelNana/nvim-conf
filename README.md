<!--
THESIS: A personal Neovim config presented as a bootable developer workstation, not another plugin shopping list.
OWN-WORLD: Nord terminal captures, operator tables, terse boot-log copy, and subsystem diagrams.
STORY: Inspect the real UI, understand the runtime, clone it, then discover the keymap by namespace.
FIRST VIEWPORT: Nameplate, one-line contract, live status badges, install command, and the real dashboard capture.
FORM: Rack-mounted workstation manual; the direct artifact-led structure is the strongest fit for this existing configuration.
-->

<div align="center">

# `nvim-conf`

**A keyboard-driven polyglot workstation disguised as a text editor.**

[![Neovim](https://img.shields.io/badge/Neovim-0.12%2B-5E81AC?style=for-the-badge&logo=neovim&logoColor=ECEFF4)](https://neovim.io/)
[![Lua](https://img.shields.io/badge/Config-Lua-B48EAD?style=for-the-badge&logo=lua&logoColor=ECEFF4)](lua/)
[![Theme](https://img.shields.io/badge/Theme-Nord-88C0D0?style=for-the-badge)](https://www.nordtheme.com/)
[![Plugins](https://img.shields.io/badge/Plugins-72_locked-A3BE8C?style=for-the-badge)](lazy-lock.json)

```console
$ git clone https://github.com/RigelNana/nvim-conf.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
$ nvim
```

![Dashboard — real Neovim capture](assets/dashboard.png)

</div>

> [!IMPORTANT]
> This is my daily driver, not a distribution. Read it, fork it, steal the good bits—but expect the wiring to follow my workflow.

## `POST /boot`

```text
editor      Neovim 0.12+
loader      lazy.nvim
palette     Nord / Polar Night
font        Nerd Font recommended (capture: Maple Mono NF CN)
leader      <Space>
mission     edit · navigate · build · test · debug · ship
```

The configuration treats Neovim as the control plane for a project. Manifests set the working root, tools load only where they belong, and external binaries are resolved from `PATH` before optional VSCodium-extension fallbacks.

![Configuration as code — real Neovim capture](assets/code.png)

## Runtime topology

```mermaid
flowchart LR
    K[Keyboard] --> S[Snacks]
    S --> P[Picker / Explorer]
    S --> T[Terminal]
    K --> L[LSP + blink.cmp]
    L --> F[Conform]
    L --> D[Tiny diagnostics]
    K --> O[Overseer]
    O --> M{Project manifest}
    M --> R[Rust / Cargo]
    M --> G[Go]
    M --> C[CMake / Xmake]
    M --> J[JS / TS]
    M --> Y[Python / uv / pixi]
    M --> H[Shell / Bats]
    K --> A[nvim-dap]
    A --> N[Neotest]
```

### Subsystems

| Plane | Stack | What it does |
|---|---|---|
| Navigation | Snacks, Oil, Flash, Dropbar, Bufferline | Files, symbols, projects, breadcrumbs, motions |
| Intelligence | native LSP, blink.cmp, Treesitter | Completion, references, inlay hints, semantic structure |
| Diagnostics | Trouble, tiny-inline-diagnostic, ShellCheck | Inline context, lists, live shell diagnostics |
| Shell | bashls, ShellCheck, shfmt, Bats, tealdeer | LSP, lint, format, tests, lookups, watch tools |
| Formatting | Conform | Go, Rust, C/C++, Python, JS/TS, shell, JSON, CSS, HTML |
| Execution | Overseer, Snacks terminal | Project-aware build/run/test/clean tasks |
| Debugging | nvim-dap, DAP UI, codelldb, debugpy, Delve, vscode-js-debug | C/C++, Rust, Python, Go, Node, browser debugging |
| Tests | Neotest | Rust, Go, Python, Vitest, Jest, CTest |
| Build systems | Cargo, CMake, Xmake, Make, npm/bun/pnpm/yarn | Native project commands without one global runner |

## Boot sequence

### Requirements

- Neovim `0.12+`
- Git
- A terminal with true color and a Nerd Font
- Node.js and npm (required to build the JavaScript debugger adapter)
- Optional tools for the languages you use: `clangd`, `gopls`, `rust-analyzer`, `pyrefly`, `ruff`, `oxlint`, `neocmakelsp`, `bash-language-server`
- Optional shell tools: `shellcheck`, `shfmt`, `bats`, `tldr` (tealdeer), `entr`, `watchexec`, `viddy`, `curl` (cheat.sh)
- Optional execution/debug tools: `cmake`, `ninja`, `xmake`, `cargo`, `codelldb`, `dlv`, Docker

### Install

Back up an existing configuration, then clone:

```bash
mv "${XDG_CONFIG_HOME:-$HOME/.config}/nvim" "${XDG_CONFIG_HOME:-$HOME/.config}/nvim.bak"
git clone https://github.com/RigelNana/nvim-conf.git "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
nvim
```

`lazy.nvim` bootstraps itself and installs the locked plugin graph on first launch.

### Update

```vim
:Lazy sync
:TSUpdate
:checkhealth
```

## Operator console

`<leader>` is `Space`. The keymap is namespaced instead of memorized as isolated chords.

| Namespace | Domain | High-signal bindings |
|---|---|---|
| `<leader>f` | Find/files | `ff` files · `fw` grep · `fr` recent · `fp` projects · `fs` symbols |
| `<leader>b` | Buffers | `bb` alternate · `bc` close · `bo` close others |
| `<leader>c` | Code | `cf` format · `ci` inlay hints · `cD` diagnostics · `cm*` CMake · `cg*` Go |
| `<leader>d` | Debug | `db` breakpoint · `dc` continue · `di/do/dO` step · `du` UI · `dq` terminate |
| `<leader>t` | Tests | `tt` nearest · `tf` file · `ta` all · `td` debug · `ts` summary |
| `<leader>o` | Tasks | `oo` choose · `or` run · `ob` build · `op` test · `oc` clean |
| `<leader>x` | Xmake | `xr` run · `xb` build · `xm` mode · `xa` arch · `xT` toolchain |
| `<leader>v` | Ops | `vv` lazydocker · `vc/vC` Compose up/down · `vs` SSH |
| `<leader>!` | Shell | `!f` filter · `!r` read · `!t` tldr · `!c` cheat.sh · `!h` bash help · `!b` run/bats · `!e/!w/!v` entr/watchexec/viddy |
| `<leader>r` | Rust | `rr/rR` run · `rb/rB` build · `rd` debuggables · `rt` testables |
| `-` / `<leader>e` | Filesystem | Oil parent directory / Snacks Explorer |
| `H` / `L` | Buffers | Previous / next buffer |
| `s` / `S` | Motion | Flash / Treesitter Flash |

Press `<leader>` and let WhichKey expose the rest.

## Project intelligence

The root resolver recognizes:

```text
pixi.toml  uv.toml  pyproject.toml  Cargo.toml  go.work  go.mod
package.json  xmake.lua  CMakeLists.txt  Makefile  justfile  mise.toml
```

Overseer then synthesizes only the tasks supported by that project. Xmake is deliberately lazy: opening an unrelated Compose file does **not** probe for `xmake.lua` or emit project errors.

## Filesystem

```text
.
├── init.lua                     # entrypoint
├── lazy-lock.json               # reproducible plugin graph
├── lua
│   ├── config
│   │   ├── autocmds.lua         # roots, ShellCheck, file behavior
│   │   ├── keymap.lua           # operator surface
│   │   ├── lazy.lua             # bootstrap
│   │   ├── options.lua          # editor invariants
│   │   ├── shell.lua            # filter/read, lookups, watch helpers
│   │   └── tools.lua            # portable executable discovery
│   ├── overseer/template
│   │   └── languages.lua        # project-aware task synthesis
│   └── plugins
│       ├── coding.lua
│       ├── debug.lua
│       ├── lsp.lua
│       ├── tools.lua
│       ├── treesitter.lua
│       └── ui.lua
└── assets                       # real README captures
```

## Design constraints

- No absolute user-specific tool paths.
- No Mason dependency: system/project tooling stays visible and inspectable.
- No Xmake work outside an Xmake workflow.
- No custom framework where Neovim, the platform, or an installed plugin already supplies the primitive.
- The lockfile is committed; screenshots are real.

## License

No license is currently granted. The code is public for inspection and personal forking; add a license in your fork if you intend to redistribute it.

<div align="center">

`NORMAL` is a state of mind.

</div>
