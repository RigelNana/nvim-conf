# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

Developers evaluating or installing RigelNana's personal Neovim configuration, especially polyglot terminal users who want an IDE-grade workflow without leaving Neovim.

## Product Purpose

Document and distribute a working Neovim setup built around fast navigation, code intelligence, testing, debugging, and project-aware task execution.

## Positioning

A real daily-driver configuration rather than a starter template: project workflows for Rust, Go, C/C++, Python, TypeScript, Lua, MoonBit, Docker Compose, CMake, and Xmake are wired into one keyboard-first interface.

## Operating Context

Neovim 0.12+, Git, a Nerd Font terminal, lazy.nvim, language servers, compilers, debuggers, and project manifests. The repository is installed as the user's Neovim configuration directory.

## Capabilities and Constraints

- Nord visual system with Snacks dashboard, picker, explorer, terminal, and notifications.
- LSP, completion, diagnostics, formatting, Treesitter, DAP, Neotest, and Overseer.
- External language tools remain optional and are discovered from `PATH`; selected VSCodium extension binaries are fallback sources.
- This repository represents a personal configuration and may change without backward-compatibility guarantees.

## Brand Commitments

Technical, keyboard-first, dense, and explicitly nerdy. Screenshots must be real captures of the configuration rather than mockups.

## Evidence on Hand

- Working Lua configuration under `lua/`.
- Reproducible plugin versions in `lazy-lock.json`.
- Real dashboard and editor captures under `assets/`.

## Product Principles

- Project context before global behavior.
- Native Neovim and existing plugin features before custom abstractions.
- Fast paths stay on the keyboard.
- Tool integrations fail locally rather than contaminating unrelated projects.
