# dotfiles

My personal dotfiles.

## Usage

```sh
make check    # show what would change (default)
make install  # bring this machine up to date with the repo
```

`make install` symlinks every tracked file under `files/` into `$HOME`
(backing up anything it replaces), removes links to files deleted from the
repo, applies macOS defaults, installs missing Homebrew packages and sets
global git config. Each step only acts when something differs.
