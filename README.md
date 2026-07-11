# Jump Directory (Windows + WSL)

A lightweight directory bookmark utility for developers who work in both **Windows PowerShell** and **WSL**.

With a single command (`d`), you can bookmark frequently used directories and jump to them from either environment. If the target directory belongs to the other environment, a new Windows Terminal tab is automatically opened.

---

## Features

- Shared alias database between Windows and WSL
- Jump to bookmarked directories with a single command
- Automatic environment switching
- Simple installation
- Idempotent installer (safe to run multiple times)

---

## Requirements

- Windows 11
- Windows Terminal
- WSL (Ubuntu or another supported distribution)
- PowerShell 7 or Windows PowerShell
- Bash

---

## Repository Layout

```
jump/
│
├── setup_jump.sh
├── README.md
│
└── templates/
    ├── d_jump.sh.template
    └── jump.ps1.template
```

---

## Installation

Clone the repository inside WSL.

```bash
git clone https://github.com/<your-account>/jump.git

cd jump
```

Run the installer.

```bash
chmod +x setup_jump.sh

./setup_jump.sh
```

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
- updates your `.bashrc`
- creates a shared alias database

Finally, restart

- WSL
- PowerShell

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

Simply run

```bash
./setup_jump.sh
```

again.

The helper scripts are regenerated.

The PowerShell profile and `.bashrc` are updated only if necessary.

The alias database (`.dmap`) is recreated during installation.

---

## Customization

If your Windows Terminal profile name changes, simply rerun

```bash
./setup_jump.sh
```

and enter the new profile name.

---

## Known Limitations

- Requires Windows Terminal.
- Opening a directory in the other environment always creates a new terminal tab.
- Alias names are case-sensitive.
- In PowerShell, pressing Tab immediately after `d - ` with no characters typed falls back to normal file completion instead of suggesting aliases (a quirk of how PowerShell tokenizes a bare `-`). Typing at least one character of the alias first (`d - pro<TAB>`) completes correctly.

---

## License

MIT