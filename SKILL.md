---
name: backup-repos
description: Use when the user types /backup-repos, or asks to back up, clone, or download all their GitHub repositories to a local folder.
---

# Back up GitHub repositories

## Steps

1. Ask once: "Which folder should the backup go in?" Then wait for the answer.
   - Skip the question if the user already gave a path.
   - Do not guess a folder.
2. Run this command in the background, because a full run takes minutes.
   Keep the single quotes. A path such as `D:\` breaks double quotes.

   ```bash
   bash ~/.claude/skills/backup-repos/backup.sh '<folder>'
   ```

3. If a repository fails, run the script again with only the failed names. Do this one time.

   ```bash
   bash ~/.claude/skills/backup-repos/backup.sh '<folder>' name1 name2
   ```

4. Report these items:
   - The dated folder path.
   - The number cloned, kept, and updated.
   - Each failure with its reason.
   - The total size. After a retry, this size still covers the full dated folder.

## Facts

- The script makes one folder per repository in `<folder>/<YYYY-MM-DD>/`.
- A second run on the same day keeps good clones.
- The skill never deletes old dated backups.
- A clone does not include issues, pull requests, release files, or secrets.
- If `gh` is not signed in, ask the user to run `gh auth login`.
