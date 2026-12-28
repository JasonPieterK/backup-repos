<p align="center"><img src="assets/hero.svg" width="840" alt="backup-repos: Every GitHub repository you own, in one dated folder."></p>

<p align="center">
<img src="assets/skill.svg" alt="Claude Skill"> <img src="assets/license.svg" alt="License: MIT"> <img src="assets/dated.svg" alt="Dated folders"> <img src="assets/gate.svg" alt="Every clone checked">
</p>

<p align="center"><a href="#flow">Flow</a> · <a href="#install">Install</a> · <a href="#use">Use</a> · <a href="#example">Worked example</a> · <a href="#rules">Rules</a> · <a href="#files">Files</a> · <a href="#license">License</a></p>

**Your code should not live only on GitHub.** This skill asks for a folder, clones every repository you own into it, and checks each clone against GitHub. For Claude Code.

> [!NOTE]
> A clone holds code, branches, tags and history. It does not hold issues, pull requests, release files or secrets.

<table>
<tr>
<td align="center" width="25%"><img src="assets/icons/c1.svg" width="40" height="40" alt=""><br><b>Ask</b><br>Which folder</td>
<td align="center" width="25%"><img src="assets/icons/c2.svg" width="40" height="40" alt=""><br><b>Clone</b><br>4 at a time</td>
<td align="center" width="25%"><img src="assets/icons/c3.svg" width="40" height="40" alt=""><br><b>Check</b><br>Branches and tags</td>
<td align="center" width="25%"><img src="assets/icons/c4.svg" width="40" height="40" alt=""><br><b>Report</b><br>Failures and size</td>
</tr>
</table>

<a name="flow"></a>

## <img src="assets/icons/flow.svg" width="24" height="24" alt=""> Flow

```mermaid
flowchart TD
    A["/backup-repos"] --> B[Ask for the folder]
    B --> C[List your repositories]
    C --> D{Already cloned today?}
    D -- No --> E[Clone it]
    D -- Yes --> F{Matches GitHub?}
    E --> F
    F -- Yes --> G[Keep it]
    F -- Clone is behind --> H[Update it]
    F -- Damaged --> I[Report FAIL]
    G --> J[Report]
    H --> J
    I --> J
    classDef ask fill:#dbeafe,stroke:#2563eb,color:#172554,stroke-width:2px
    class A,B ask
    classDef work fill:#ede9fe,stroke:#7c3aed,color:#2e1065,stroke-width:2px
    class C,E,H work
    classDef gate fill:#fef3c7,stroke:#d97706,color:#451a03,stroke-width:2px
    class D,F gate
    classDef stop fill:#fee2e2,stroke:#dc2626,color:#450a0a,stroke-width:2px
    class I stop
    classDef done fill:#dcfce7,stroke:#16a34a,color:#052e16,stroke-width:2px
    class G,J done
```

<a name="install"></a>

## <img src="assets/icons/install.svg" width="24" height="24" alt=""> Install

You need the [GitHub CLI](https://cli.github.com), Git, and Bash 4 or later with GNU tools. Tested on Windows 11 with Git Bash.

```bash
gh auth login
git clone https://github.com/JasonPieterK/backup-repos ~/.claude/skills/backup-repos
```

<a name="use"></a>

## <img src="assets/icons/use.svg" width="24" height="24" alt=""> Use

```text
/backup-repos
```

Or run the script without Claude. Add repository names to limit the run:

```bash
bash ~/.claude/skills/backup-repos/backup.sh '/path/to/folder'
bash ~/.claude/skills/backup-repos/backup.sh '/path/to/folder' first-repo second-repo
```

| It prints | Meaning |
|---|---|
| `CLONED` | New clone. All branches and tags match GitHub |
| `KEPT` | A good clone from today was already there |
| `UPDATED` | Today's clone was behind GitHub, so it was updated |
| `FAIL` | The line shows the reason. The exit code is 1 |

<a name="example"></a>

## <img src="assets/icons/example.svg" width="24" height="24" alt=""> Worked example

A made-up case, to show the shape.

```mermaid
%%{init: {'themeVariables': {'actorBkg':'#ede9fe','actorBorder':'#7c3aed','actorTextColor':'#2e1065'}}}%%
sequenceDiagram
    participant You
    participant Claude
    participant GitHub
    rect rgba(37,99,235,0.14)
    You->>Claude: /backup-repos
    Claude->>You: Which folder should the backup go in?
    You->>Claude: D:\Backup
    end
    rect rgba(124,58,237,0.14)
    Claude->>GitHub: List and clone
    Claude->>GitHub: Compare branches and tags
    end
    rect rgba(22,163,74,0.16)
    Claude->>You: 3 cloned, 0 failed, 42M
    end
```

```text
D:\Backup\2026-12-28\
  blog\
  notes-app\
  weather-bot\
```

<a name="rules"></a>

## <img src="assets/icons/rules.svg" width="24" height="24" alt=""> Rules

- **Never deletes** an old backup. Each new date makes a full copy.
- **Never overwrites** a folder that is not a clone of the same repository.
- **Never prints your token.** The GitHub CLI handles sign-in.
- **A damaged clone** stays in place. Delete that folder, then run the script again.
- **Only repositories your account owns,** up to 1000.

<a name="files"></a>

## <img src="assets/icons/files.svg" width="24" height="24" alt=""> Files

```text
SKILL.md      the skill
backup.sh     clones and checks
assets/       banner, badges, icons
```

<a name="license"></a>

## <img src="assets/icons/license.svg" width="24" height="24" alt=""> License

[MIT](LICENSE). Icons: [Phosphor Icons](https://phosphoricons.com), MIT, see [assets/icons/LICENSE](assets/icons/LICENSE).
