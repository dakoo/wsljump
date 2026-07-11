# Jump Directory (Windows + WSL)

A lightweight directory bookmark utility for developers who work in both **Windows PowerShell** and **WSL**.

With a single command (`d`), you can bookmark frequently used directories and jump to them from either environment. If the target directory belongs to the other environment, a new Windows Terminal tab is automatically opened.

---

## Features

- Shared alias database between Windows and WSL
- Jump to bookmarked directories with a single command
- Automatic environment switching
- Detects invalid aliases (missing targets, dead directories, duplicates)
- Simple installation
- Idempotent installer (safe to run multiple times)

---

## Requirements

- Windows 11
- Windows Terminal
- WSL (Ubuntu or another supported distribution)
- PowerShell 7 or Windows PowerShell
- Bash or Zsh

---

## Repository Layout

```
jump/
│
├── install.sh
├── setup_jump.sh
├── README.md
│
└── templates/
    ├── d_jump.sh.template
    └── jump.ps1.template
```

---

## Installation

Both options below are run **inside WSL**, not PowerShell. The installer talks to PowerShell on your behalf (via `powershell.exe`) to set up the Windows side.

### Option 1: One-line install

From your WSL shell:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/dakoo/wsljump/main/install.sh)"
```

This downloads the repository to a temporary directory, runs the installer, and cleans up afterward — nothing but the generated helper scripts is left on disk.

The command explicitly invokes `bash`, so it works the same whether your interactive shell is Bash or Zsh — the installer wires up both `.bashrc` and `.zshrc` regardless of which one you're currently using.

### Option 2: Clone the repository

If you'd rather keep a local copy of the source (for example, to inspect it first or to make your own changes), clone it inside WSL instead:

```bash
git clone https://github.com/dakoo/wsljump.git

cd wsljump

./setup_jump.sh
```

---

The installer detects your Windows PowerShell profile and home directory automatically (via PowerShell itself, so it works whether your profile lives at the default `C:\Users\<name>` or somewhere redirected, e.g. a Windows VM with a shared/relocated Documents folder).

It will ask for:

```
Windows Terminal Ubuntu profile name [Ubuntu-26.04]:
```

The bracketed value is your current WSL distro name (`$WSL_DISTRO_NAME`), shown as a default. Press Enter to accept it, or type a different profile name to override.

The installer automatically

- installs the WSL helper
- installs the PowerShell helper
- updates your PowerShell profile
- updates your `.bashrc` and `.zshrc`
- creates a shared alias database

Finally, restart

- WSL — or, to keep using your current session, just run `source ~/.bashrc` (Bash) or `source ~/.zshrc` (Zsh)
- PowerShell

`source ~/.bashrc` / `source ~/.zshrc` only affects the terminal you run it in — any other open WSL sessions still need their own restart (or their own `source`) to pick up the change.

---

## Usage

### List aliases

```
d
```

Example

```
project = /home/bryson/project

docs = C:\Users\bryson\Documents
```

---

### Add current directory

```
d + work
```

Example

```
Added: work -> /home/bryson/work
```

Leading/trailing whitespace in the alias name is trimmed before it's stored.

---

### Jump

```
d work
```

Behavior depends on where the alias points.

If the alias is

```
/home/bryson/work
```

then

```
cd /home/bryson/work
```

is executed.

If the alias is

```
C:\Users\bryson\Documents
```

a new Windows PowerShell tab is opened in Windows Terminal.

---

### Remove an alias

```
d - work
```

---

### Validate aliases

```
d validate
```

Checks every alias for a missing target, a name defined more than once, and (for paths native to the shell you're running in) a target directory that no longer exists.

`d validate` never modifies `.dmap` — it only reports. Remove a stale alias yourself with `d - <alias>`.

Example

```
$ d validate
Missing target: work
Duplicate alias: docs
Directory no longer exists: old-project -> /home/bryson/old-project
```

Because a Windows path can't be checked for existence from WSL (and a WSL path can't be checked from PowerShell), the "directory no longer exists" check only covers paths native to the shell you ran `d validate` in. Run it from both shells to fully validate a shared `.dmap`.

---

### Recent aliases

```
d r
```

`r` is a reserved keyword (like the planned `d h` for help), not a `-r` flag — unquoted `-<letter>` flags are unreliable in PowerShell (see Known Limitations).

Shows where you currently are (the alias from your last jump), then the 5 aliases visited before that, deduplicated, and prompts for which one to jump to. Pressing Enter with no input jumps to the most recent of those (`1`) — the alias you were at just before the current one.

Example

```
$ d r
Current: work

1) project   (most recent)
2) docs

Jump to [1]: <Enter>
```

jumps to `project`.

---

### Tab Completion

Both the WSL and PowerShell helpers support Tab completion of existing aliases.

```
d pro<TAB>
```

```
project
```

Completion also works when removing an alias.

```
d - pro<TAB>
```

```
d - project
```

---

## Shared Alias Database

Both environments share the same database.

```
C:\Users\<username>\.dmap
```

Example

```
linux = /home/bryson

docs = C:\Users\bryson\Documents

project = /mnt/c/src/project
```

The PowerShell side writes new entries as UTF-8 without a byte-order-mark, so the file stays plain, readable text no matter which shell added a given line.

---

## Recent History

Visits are also logged to a small history file, shared between environments the same way `.dmap` is:

```
C:\Users\<username>\.dhist
```

It stores up to 20 recently visited aliases, most recent first. `d r` reads it, deduplicates, and shows the top 5. Like `.dmap`, it is recreated each time `setup_jump.sh` runs.

---

## Cross Environment Behavior

### From WSL

| Target | Action |
|---------|--------|
| WSL path | `cd` |
| Windows path | Open Windows PowerShell tab |

---

### From PowerShell

| Target | Action |
|---------|--------|
| Windows path | `Set-Location` |
| WSL path | Open Ubuntu tab |

---

## Reinstall

The installer is idempotent.

Simply run the [installation](#installation) command again.

The helper scripts are regenerated.

The PowerShell profile, `.bashrc`, and `.zshrc` are updated only if necessary.

The alias database (`.dmap`) is recreated during installation.

---

## Customization

If your Windows Terminal profile name changes, simply rerun the [installation](#installation) command and enter the new profile name.

---

## Known Limitations

- Requires Windows Terminal.
- Opening a directory in the other environment always creates a new terminal tab.
- Alias names are case-sensitive.
- In PowerShell, pressing Tab immediately after `d - ` with no characters typed falls back to normal file completion instead of suggesting aliases (a quirk of how PowerShell tokenizes a bare `-`). Typing at least one character of the alias first (`d - pro<TAB>`) completes correctly.
- Action keywords (`r`, and the planned `h`) are bare words, not `-r`/`-h` flags. An unquoted `-<letter>` token that doesn't match a declared PowerShell parameter name is silently dropped rather than erroring or passing through as a value, so a dash-prefixed flag would never reach the function. Bare words avoid this entirely and work identically in both shells.

---

## License

MIT