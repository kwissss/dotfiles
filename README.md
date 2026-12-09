# dotfiles

These are my dotfiles. [mise](https://mise.jdx.dev/dotfiles.html) deploys them.

## Layout

The repository has three parts:

- `mise.toml` holds the shared configuration: the `[dotfiles]` entries, the git
  identity in `[vars]`, and the bootstrap task. When you apply the dotfiles,
  mise creates a symlink to this file at `~/.config/mise/config.toml`. The file
  is therefore also the global mise configuration.
- `mise.<machine>.toml` is an overlay, an extra configuration file for one
  machine. It holds `[tools]`, the dotfiles for that machine only, and the
  `machine` template variable. `MISE_ENV` selects the overlay.
- `home/` holds the dotfile sources. mise creates a symlink in `~/.config` for
  each file in `home/config`. mise renders each `*.tmpl` file with its template
  engine, for example `~/.gitconfig` and `~/.ssh/config`.

## SSH and commit signing

SSH authentication goes through the 1Password SSH agent. Git signs commits with
`~/.ssh/id_ed25519`, a copy of the same key on disk. If 1Password is locked,
SSH uses this copy instead of the agent. Because of this copy, git can sign
commits and push while 1Password is locked. If the copy is missing, the
bootstrap task exports it from 1Password.

## Machines

| Machine   | Device             | Shell | Packages      |
| --------- | ------------------ | ----- | ------------- |
| `cachyos` | Desktop (CachyOS)  | fish  | pacman + mise |

## Bootstrap (cachyos)

Run these commands on the new machine:

```bash
sudo pacman -S --needed fish ghostty ttf-firacode-nerd vim bat kubectl helm k9s flux krew
paru -S --needed 1password-cli   # From the AUR. It sets the setgid group that the 1Password app needs.
curl https://mise.run | sh   # Installs mise at ~/.local/bin/mise.
git clone https://github.com/kwissss/dotfiles ~/.dotfiles
cd ~/.dotfiles
mise trust
mkdir -p ~/.config/mise
printf 'env = ["cachyos"]\n' > ~/.config/mise/miserc.toml
mise bootstrap --yes
```

`mise bootstrap` applies the dotfiles, installs the declared `[tools]`, and runs
the bootstrap task. After you pull changes, run `mise bootstrap` or
`mise dotfiles apply` again.
