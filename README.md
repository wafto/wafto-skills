# wafto-skills

My personal [Claude Code](https://docs.claude.com/en/docs/claude-code) skills, configured globally so they are available in every project.

Claude Code loads user-level skills from `~/.claude/skills/<skill-name>/SKILL.md`. This repository is the source of truth for the skills I write myself; they get linked into that directory.

## Skills

<table>
  <thead>
    <tr>
      <th width="200">Skill</th>
      <th>Description</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><a href="skills/git-commit-message/SKILL.md"><code>git-commit-message</code></a></td>
      <td>Writes commit messages that follow the <a href="https://www.conventionalcommits.org/en/v1.0.0/#specification">Conventional Commits 1.0.0</a> spec, based on the staged diff.</td>
    </tr>
    <tr>
      <td><a href="skills/sdlc-grill-me/SKILL.md"><code>sdlc-grill-me</code></a></td>
      <td>Questions you about a new idea one question at a time, then records the intent in <code>sdlc/&lt;timestamp&gt;-&lt;slug&gt;/intent.md</code> for later planning.</td>
    </tr>
    <tr>
      <td><a href="skills/sdlc-design/SKILL.md"><code>sdlc-design</code></a></td>
      <td>Turns an <code>intent.md</code> from <code>sdlc-grill-me</code> into a requirements and design spec (<code>spec.md</code> in the same folder), checked against brand, security, and UX policies, with conflicts called out.</td>
    </tr>
  </tbody>
</table>

## Layout

```
skills/
└── <skill-name>/
    ├── SKILL.md        # required: YAML frontmatter (name, description) + instructions
    ├── references/     # optional: extra docs loaded on demand
    ├── scripts/        # optional: helper scripts the skill can run
    └── assets/         # optional: templates and files used in the skill's output
```

## Installation

Symlink each skill into the global skills directory:

```sh
git clone https://github.com/wafto/wafto-skills.git ~/Development/wafto/wafto-skills
cd ~/Development/wafto/wafto-skills

for skill in skills/*/; do
  ln -sfn "$PWD/$skill" "$HOME/.claude/skills/$(basename "$skill")"
done
```

Symlinks keep edits in this repo live in Claude Code without copying files around. Restart Claude Code (or start a new session) to pick up newly added skills.

## Adding a skill

1. Create `skills/<skill-name>/SKILL.md` with frontmatter:

   ```markdown
   ---
   name: skill-name
   description: What the skill does and when Claude should use it.
   license: MIT
   metadata:
     author: Aftab Hussain Miranda
     version: "1.0.0"
   ---

   Instructions...
   ```

2. Keep the `description` specific about *when* to trigger — Claude uses it to decide whether to load the skill.
3. Symlink it into `~/.claude/skills/` (see above) and add it to the table in this README.

## Scope

Only skills I author live here. Skills installed by other tools (e.g. the AWS skills managed by the AWS CLI, or Anthropic-synced skills under `~/.claude/skills/synced/`) are intentionally not tracked.

## License

[MIT](LICENSE)
