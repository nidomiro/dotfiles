# mise dotfiles: finding local changes

Where a change made in an application shows up, depending on how mise deploys the file
(tested with mise 2026.10.8):

| How the file is deployed | You changed… | Where you see it | How to get it into the repo |
|---|---|---|---|
| `symlink` / `symlink-each` | an existing file | `git status` / `git diff` in the repo. The change is already there because the file *is* the repo file. `mise dot status` still says `applied`. | Commit it |
| `symlink-each` | a **new** file (e.g. `funcsave` in fish) | **Nowhere.** `mise dot status` and `mise dot diff` both ignore it. | `mise dot add --group fish <file>`, but you'd have to notice the file yourself |
| `symlink` on a whole folder | a new file | `git status` shows it as untracked, like stow today | Commit it |
| `copy` | anything | `mise dot status` → `differs`, `mise dot diff` shows the content | `mise dot add --changed` (all changed copies) or `mise dot add <target>` |
| `merge` (e.g. omp `modelRoles`) | a key you manage | `mise dot diff` shows only your keys; keys the app adds never show up | By hand. `mise dot add` refuses: "already managed by [dotfiles] edits" |
| `template` | anything | `mise dot diff` | By hand in the template |
