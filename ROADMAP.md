# Roadmap

## Version 1.1

### Shell Completion

Add Tab completion.

WSL

```
d <TAB>
```

PowerShell

```
d <TAB>
```

Completion should suggest existing aliases.

Examples

```
d pro<TAB>

↓

project
```

For

```
d - <TAB>
```

completion should also suggest aliases.

---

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

### Automatic Windows User Detection

The installer should automatically detect

```
C:\Users\<username>
```

Users can override it if necessary.

---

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

### Directory History

```
d --
```

could display recently visited aliases.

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