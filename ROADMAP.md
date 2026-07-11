# Roadmap

## Version 1.1

### Help

```
d --help
```

Example

```
Usage

d
    List aliases

d + <alias>
    Add current directory

d - <alias>
    Remove alias

d <alias>
    Jump
```

---

### Version

```
d --version
```

Example

```
wsljump 1.1.0
```

---

### Recent Aliases

```
d r
```

Shows where you currently are (the alias from your last jump), then the 5 aliases visited before that, deduplicated, and prompts for which one to jump to. Pressing Enter with no input defaults to the most recent of those (`1`) — the alias you were at just before the current one.

Example

```
$ d r
Current: linux

1) project   (most recent)
2) docs
3) repo
4) sdk

Jump to [1]: <Enter>
```

jumps to `project`.

`r` is a reserved bare-word keyword, not a `-r` flag. Any unquoted `-<letter>` token (`-h`, `-r`, `--`, ...) is unsafe in PowerShell: if it doesn't match a declared parameter name, PowerShell silently drops it instead of erroring or passing it through as a value, so the flag never reaches the function. A bare word like `r` sidesteps this entirely and works identically in both shells. `h` is reserved the same way for the future `d h` help command (see `d --help` below, which may be superseded by this).

---

## Version 1.2

### Pretty Alias List

Instead of

```
repo = /home/user/repo
```

display

```
Alias      Target
------------------------------
repo       /home/user/repo
sdk        C:\Users\User\sdk
```

---

### Edit

```
d edit
```

Open the alias database in the user's default editor.

WSL

```
${EDITOR}
```

PowerShell

```
notepad
```

---

### Update Alias

```
d update repo
```

Replace the existing path with the current directory.

Equivalent to

```
remove
+
add
```

but atomic.

---

## Version 2.0

### Automatic Windows Terminal Profile Detection

Read

```
settings.json
```

and present available profiles.

Example

```
1 Ubuntu-24.04

2 Ubuntu-26.04

3 Debian

4 PowerShell
```

The user selects one.

---

### Alias Validation

Detect invalid aliases.

Example

```
Missing target

Directory no longer exists

Duplicate aliases
```

---

### Import / Export

```
d export aliases.txt

d import aliases.txt
```

Useful for migrating to a new machine.

---

### Optional Backup

Before recreating `.dmap`

```
.dmap.bak
```

can optionally be generated.

---

### Better Completion

Completion should display both

- alias
- destination

Example

```
project    /home/user/project

docs       C:\Users\User\Documents
```

---

### Tests

Introduce automated tests for

- Bash parser
- PowerShell parser
- alias parsing
- installer

---

### CI

GitHub Actions

Run shellcheck

Verify installer

Basic regression tests

---

## Future Ideas

These features are intentionally lower priority.

### Fuzzy Search

```
d proj
```

matches

```
project
```

even without exact prefixes.

---

### Interactive Picker

```
d
```

could optionally launch an interactive selector.

---

### VS Code Integration

```
d code project
```

Open the directory directly in VS Code.

---

## Guiding Principle

Every new feature should satisfy at least one of the following:

- reduce typing
- improve discoverability
- improve cross-shell workflow
- remain dependency-free

If a feature increases complexity without significantly improving usability, it should not be added.