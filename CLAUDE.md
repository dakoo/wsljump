# CLAUDE.md

This file provides guidance to AI coding assistants (Claude, ChatGPT, Copilot, etc.) when working on this repository.

# Project

**wsljump**

A lightweight cross-shell directory bookmark utility for Windows 11.

The project allows developers to jump between Windows PowerShell and WSL using a shared alias database.

Example:

```
PowerShell

PS> d linux

↓

Windows Terminal opens Ubuntu
↓

~/linux
```

or

```
WSL

$ d docs

↓

Windows Terminal opens PowerShell

↓

C:\Users\<user>\Documents
```

The primary goal is **fast navigation**, not shell management.

---

# Design Philosophy

The project intentionally remains:

- lightweight
- dependency-free
- transparent
- easy to understand
- easy to install
- easy to remove

Users should be able to understand the entire project within a few minutes.

Avoid introducing unnecessary complexity.

---

# Non-goals

This project is NOT intended to become:

- a shell framework
- a package manager
- a launcher
- a synchronization tool
- a terminal multiplexer

If a feature significantly increases complexity while offering only marginal benefit, it should not be implemented.

---

# Architecture

The project consists of only four major components.

```
setup_jump.sh

↓

templates/

    d_jump.sh.template

    jump.ps1.template

↓

Generated scripts

↓

Shared alias database (.dmap)
```

The generated scripts should never contain installation logic.

The installer is responsible for configuration.

---

# Shared Alias Database

The only persistent data is

```
C:\Users\<user>\.dmap
```

Both PowerShell and WSL must remain fully compatible with this file.

Do not introduce additional metadata files.

Do not introduce databases.

Do not introduce JSON or YAML.

The alias file should remain human-readable.

Example:

```
repo = /home/bryson/repo

docs = C:\Users\bryson\Documents
```

---

# Compatibility

Target platforms:

- Windows 11
- Windows Terminal
- PowerShell
- WSL

Linux-only features should be avoided unless they gracefully degrade.

---

# Installation

Installation must remain idempotent.

Running

```
./setup_jump.sh
```

multiple times should always produce the same result.

The installer should:

- regenerate helper scripts
- preserve existing PowerShell customizations
- preserve existing Bash customizations
- avoid duplicate entries
- recreate `.dmap`

---

# Coding Style

Favor readability over cleverness.

Prefer explicit code.

Avoid dense Bash one-liners.

Keep PowerShell and Bash implementations conceptually similar.

---

# Error Handling

Provide user-friendly error messages.

Example:

```
Alias 'repo' not found.
```

instead of stack traces or shell errors.

---

# Performance

The alias database is expected to remain very small.

Typical size:

- 10–100 aliases

Optimizing for thousands of aliases is unnecessary.

Readability is more important than micro-optimizations.

---

# Future Direction

The project should continue to focus on:

- cross-shell navigation
- developer productivity
- zero dependencies
- excellent shell integration

Features that improve usability without increasing complexity are preferred.

---

# License

MIT