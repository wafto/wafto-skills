# wafto-skills

My personal [Agent Skills](https://agentskills.io): folders with a `SKILL.md` that any agent harness supporting the format can load, installed at user level so they are available in every project.

Each harness loads user-level skills from its own folder, as `<skills-dir>/<skill-name>/SKILL.md`. For example, Claude Code uses `~/.claude/skills/`; check your harness's documentation for its folder. This repository is the source of truth for the skills I write myself; they get linked into that folder.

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
    <tr>
      <td><a href="skills/sdlc-build-plan/SKILL.md"><code>sdlc-build-plan</code></a></td>
      <td>Turns an <code>intent.md</code> and <code>spec.md</code> into an implementation plan (<code>plan.md</code> in the same folder) naming the files that change, the order of the work, the risks, and the tests that prove it. Interrogates the plan and iterates until an engineer with no context could implement it from the plan alone.</td>
    </tr>
    <tr>
      <td><a href="skills/sdlc-implement-plan/SKILL.md"><code>sdlc-implement-plan</code></a></td>
      <td>Implements a <code>plan.md</code> step by step with test-driven development ("make it work, make it right, make it fast"), one commit per step. Departures from the plan are recorded in <code>plan.md</code> in the same commit, checked before every commit against the files the plan names.</td>
    </tr>
    <tr>
      <td><a href="skills/ux-atomic-component/SKILL.md"><code>ux-atomic-component</code></a></td>
      <td>Creates a basic component in the project's framework (React, Vue, Svelte, or Angular), placed and composed according to Brad Frost's <a href="https://atomicdesign.bradfrost.com/chapter-2/#the-atomic-design-methodology">atomic design</a> stages: atoms, molecules, organisms, templates, and pages.</td>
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

Set `SKILLS_DIR` to your harness's user-level skills folder, then symlink each skill into it. Repeat with another `SKILLS_DIR` to install into more than one harness.

```sh
git clone https://github.com/wafto/wafto-skills.git ~/Development/wafto/wafto-skills
cd ~/Development/wafto/wafto-skills

SKILLS_DIR="$HOME/.claude/skills"   # Claude Code; use your harness's folder
mkdir -p "$SKILLS_DIR"
for skill in skills/*/; do
  ln -sfn "$PWD/$skill" "$SKILLS_DIR/$(basename "$skill")"
done
```

Symlinks keep edits in this repo live in every harness without copying files around. Start a new session (or restart the harness) to pick up newly added skills.

## Uninstallation

Remove the symlinks from the harness's skills folder. Only symlinks are removed, so the skill files in this repo stay untouched:

```sh
cd ~/Development/wafto/wafto-skills

SKILLS_DIR="$HOME/.claude/skills"   # the folder you installed into
for skill in skills/*/; do
  link="$SKILLS_DIR/$(basename "$skill")"
  [ -L "$link" ] && rm "$link"
done
```

To remove a single skill, delete just its symlink, e.g. `rm "$SKILLS_DIR/git-commit-message"`. Don't add a trailing slash or `-r`: that makes `rm` act on the linked directory in this repo instead of the symlink.

## Adding a skill

1. Create `skills/<skill-name>/SKILL.md` with frontmatter:

   ```markdown
   ---
   name: skill-name
   description: What the skill does and when the agent should use it.
   license: MIT
   metadata:
     author: Aftab Hussain Miranda
     version: "1.0.0"
   ---

   Instructions...
   ```

2. Keep the `description` specific about *when* to trigger — the agent uses it to decide whether to load the skill.
3. Symlink it into your harness's skills folder (see above) and add it to the table in this README.

## Scope

Only skills I author live here. Skills installed by other tools (e.g. the AWS skills managed by the AWS CLI, or skills a harness syncs into its own folder) are intentionally not tracked.

## License

[MIT](LICENSE)
