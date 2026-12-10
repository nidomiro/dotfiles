# dotfiles

Deployed with [mise dotfiles](https://mise.jdx.dev/dotfiles.html) (mise 2026.11.7 or newer). Every
top-level folder is a group (the old stow package); `mise.toml` declares them. See `mise.md` for where
local changes show up.

## Per machine

Select the groups in `mise.local.toml` (gitignored), then apply:

```toml
[bootstrap]
dotfile_groups = ["gpg-linux", "shell-common", "bash", "fish", "git", "worktrunk", "fence", "herdr", "ghostty", "omp"]
```

- Linux: `gpg-linux`
- macOS: `gpg-macos`, `ghostty-macos`, `zsh`, `macos`, `zed-macos` (instead of `gpg-linux`)
- Sign commits: add `git-gpgsign`

```shell
mise trust
mise dot apply --prompt-secrets
```

`--prompt-secrets` asks for the git name and email (rendered to `~/.gitconfig.local`, never committed). Instead
of prompting, export `DOTFILES_GIT_NAME` and `DOTFILES_GIT_EMAIL`. The file is only created when missing; edit
it directly to change the identity.

Day to day: edits to linked files show up in `git status`; `mise dot status` checks a machine against the repo;
rerun `mise dot apply` after files were added or removed.

mise links every file separately and never a whole folder, and it ignores files an application creates in those
folders (new fish functions, omp's `models.yml`, ...). `mise run new-file-check` lists them, and files whose link was
replaced by a real file. Runtime files that a `.gitignore` in the repo already ignores (omp sessions, caches,
`fish_variables`) are skipped; add anything else to `scripts/new-file-check.ignore`. Move a reported file into the
matching group folder, `git add` it, and run `mise dot apply`.

## Moving a machine over from stow

mise refuses to replace a link with a folder, so remove the folder links stow made first (`--force` would also
do it). Create `mise.local.toml` as described above. Stop all omp instances, then, from this directory (fish):

```shell
rm ~/.shell ~/.config/fish ~/.config/fence ~/.omp/agent
# keep omp's state: move the old agent folder into place, minus the files mise links
mv ~/workspace/nidomiro.de/dotfiles/omp/.omp/agent ~/.omp/agent
for f in (git ls-files omp/.omp/agent | string replace omp/ '')
    rm ~/$f
end
mise trust
mise dot apply --prompt-secrets
```

Drop `~/.config/worktrunk`, `~/.config/ghostty` and `~/.config/herdr` from the `rm` if they are real folders
(`ls -ld` shows a link only when stow folded them). The other stow links are replaced without further steps.

`~/.shell/secrets.sh` is no longer in the repo: create it directly in `~/.shell/`.

# Secret scanning (gitleaks)

Staged changes are scanned for secrets by a git pre-commit hook, and CI scans the full history
(`.github/workflows/gitleaks.yml`). Tools and tasks are defined in `mise.toml`.

Once per clone (requires [mise](https://mise.jdx.dev)):

```shell
mise trust
mise run setup
```

This installs `gitleaks` and writes `.git/hooks/pre-commit`, which runs `mise run secrets-scan`.
Hooks are not part of the repository, so repeat this on every machine.

Scan the whole history manually:

```shell
mise run secrets-scan-ci
```

Known false positives go into `.gitleaksignore` (one fingerprint per line).
