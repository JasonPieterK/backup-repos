# backup-repos

A Claude Code skill that clones all your GitHub repositories into one dated folder, then checks each clone against GitHub.

```text
<your folder>/2026-12-28/first-repo
<your folder>/2026-12-28/second-repo
```

## Requirements

- [GitHub CLI](https://cli.github.com), signed in with `gh auth login`
- Git and Bash 4 or later, with GNU tools (tested on Windows 11 with Git Bash)

## Install

```bash
git clone https://github.com/JasonPieterK/backup-repos ~/.claude/skills/backup-repos
```

## Use

In Claude Code, type `/backup-repos`. Claude asks which folder to use, then runs the backup.

You can also run the script without Claude. Add repository names to limit the run:

```bash
bash ~/.claude/skills/backup-repos/backup.sh '/path/to/folder'
bash ~/.claude/skills/backup-repos/backup.sh '/path/to/folder' first-repo second-repo
```

| Result | Meaning |
|---|---|
| `CLONED` | New clone. All branches and tags match GitHub. |
| `KEPT` | A good clone from today was already there. |
| `UPDATED` | Today's clone was behind GitHub. The script updated it. |
| `FAIL` | The line shows the reason. The script exits with code 1. |

## Limits

- It backs up only repositories that your own account owns, up to 1000.
- A clone does not include issues, pull requests, release files or secrets.
- Each new date makes a full copy. The script never deletes old backups.
- It does not replace a damaged clone. Delete that folder, then run the script again.

## License

[MIT](LICENSE)
