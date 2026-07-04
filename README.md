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

The installer will ask for:

```
Windows username:
```

Example:

```
bryson
```

and

```
Windows Terminal Ubuntu profile name:
```

Example:

```
Ubuntu-26.04
```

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

---

## License

MIT