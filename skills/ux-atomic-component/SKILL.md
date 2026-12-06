---
name: ux-atomic-component
description: Create a basic UI component in the project's frontend framework (React, Vue, Svelte, or Angular), placed and structured according to Brad Frost's atomic design methodology (atoms, molecules, organisms, templates, pages). Use when the user asks to create, scaffold, or add a component, atom, molecule, organism, template, or page, or mentions atomic design.
license: MIT
metadata:
  author: Aftab Hussain Miranda
  version: "1.0.0"
---

# UX atomic component

Create one component in the framework the project already uses, at the right atomic design level, in the right folder, composed only from the levels below it. The result is a small, working, typed component that matches the project's existing conventions. It is a starting point, not a finished feature.

Atomic design is Brad Frost's methodology for building interface design systems as a hierarchy of five stages: atoms, molecules, organisms, templates, and pages. Reference: <https://atomicdesign.bradfrost.com/chapter-2/#the-atomic-design-methodology>.

## The five stages

| Stage | What it is | May compose | Must not |
| --- | --- | --- | --- |
| **Atom** | The smallest useful UI building block: a native element or an element-like control. Button, input, label, icon, heading, avatar, badge. | Nothing from the component tree. Only native elements and design tokens. | Import other components. Hold business logic or fetch data. |
| **Molecule** | A small group of atoms working together as one unit with a single job. Search form (label + input + button), form field (label + input + error), media object. | Atoms. | Import organisms, templates, or pages. Fetch data. |
| **Organism** | A relatively complex, distinct section of an interface. Site header, product card grid, comment list, footer. | Atoms, molecules, and other organisms. | Import templates or pages. |
| **Template** | A page-level layout that places organisms into a structure and shows the content *skeleton*, not real content. Defines regions (header, main, sidebar, footer) through slots, children, or content projection. | Organisms (and molecules/atoms where needed for layout). | Contain real content or fetch data. Know which page it is used for. |
| **Page** | A specific instance of a template with real, representative content. Where real data, state, and edge cases (long names, empty lists, errors) are tested. | A template, filled with real content and data. | Be reused as a building block by other components. |

Rules that follow from the hierarchy:

- **Dependencies point down only.** A component may import from its own level or lower, never higher. Same-level imports are only allowed for organisms (and templates nesting layouts).
- **Single responsibility.** A molecule does one thing. If it does two, it is probably an organism, or two molecules.
- **Presentational below pages.** Atoms, molecules, organisms, and templates receive data through props/inputs and report actions through events/outputs. Data fetching, routing, and global state belong to pages (or the framework's route/loader layer next to them).
- **Context-agnostic names.** Name atoms, molecules, and organisms by what they are (`ProductCard`, `SearchForm`), not by where they appear (`HomepageThing`). Templates are named by layout (`TwoColumnTemplate`), pages by route (`ProductDetailPage`).
- The stages are a mental model, not a strict taxonomy. When the level is genuinely ambiguous, pick one, state why in one line, and move on.

## Process

1. **Get the component.** If the user hasn't said what the component is, ask for its name and purpose in one question. Don't ask anything else first.
2. **Detect the framework.** Read `package.json` and config files. See "Framework detection" below. If no supported framework is found, or more than one app is present (monorepo), ask which one, with a recommendation. Don't guess silently.
3. **Read the project's conventions.** Before writing anything, look at existing components and config. Find:
   - Where components live, and whether atomic folders already exist (`atoms/`, `molecules/`, ...). If they do, use them exactly, including their casing and nesting.
   - File and naming conventions: PascalCase or kebab-case files, folder-per-component or flat, `index.ts` barrels, named or default exports.
   - Language: TypeScript or JavaScript.
   - Styling: CSS modules, Tailwind, SCSS, styled-components, scoped `<style>`, design tokens or CSS variables. Reuse existing tokens instead of hard-coding colours and spacing.
   - Tests and stories: test runner and file pattern (`*.test.tsx`, `*.spec.ts`), Storybook (`*.stories.*`). Only create a test or story file if the project already has that kind of file.
   - Lint and formatter configs, and any `CLAUDE.md`/`AGENTS.md` rules or relevant skills (design system, accessibility, framework guidelines). If local skills could apply (user-level or project skills, wherever your harness keeps them, such as `~/.claude/skills/` or `.agents/skills/`), ask the user in one question which to use, then load each chosen skill the way your harness does (the Skill tool in Claude Code, or by reading its `SKILL.md`) and apply it.
4. **Decide the atomic level.** Use the level the user named. If they didn't, infer it from the table above and the components it needs to compose. If it's unclear between two levels, ask one question with your recommendation and the reason.
5. **Find what to compose.** For molecules and above, search for existing lower-level components to reuse (an existing `Button` atom, an existing `FormField` molecule). Never duplicate one. If a needed lower-level component is missing, tell the user and propose creating it first, as its own atom or molecule. Don't inline it into the higher-level component.
6. **Write the component.** Follow the framework reference (see below) for structure, and the project's conventions over the reference wherever they differ. Keep it basic:
   - A typed props/inputs interface with sensible defaults.
   - Events/outputs for user actions instead of callbacks that reach into app state.
   - Slots, `children`, snippets, or content projection where the component wraps content (always for templates).
   - Accessible by default: semantic elements, labels tied to inputs, keyboard support, `aria-*` only where native semantics aren't enough. Baseline is WCAG 2.2 AA unless the project defines something else.
   - No placeholder business logic, fake API calls, or TODO-filled bodies. Pages may use clearly named sample data if no data source exists yet; say so to the user.
7. **Wire it up.** Add an export to the level's barrel file if the project uses barrels. For pages, register the route the way the framework and project do it (see the reference). Create the test and story files only if the project already uses them.
8. **Verify.** Run the project's type check, linter, and the new component's tests if they exist and are quick. Fix what fails. If you can't run them, say so.
9. **Report.** List the files created or changed, the atomic level and the one-line reason for it, the lower-level components it composes, and anything you couldn't follow or had to assume.

Never overwrite an existing component file. If one with the same name exists, show it to the user and ask whether to extend it, rename the new one, or stop.

## Framework detection

| Framework | Signals | Reference |
| --- | --- | --- |
| React | `react` in dependencies; meta-frameworks: `next`, `@remix-run/*`, `react-router` v7, `vite` + `@vitejs/plugin-react`, `gatsby` | [`references/react.md`](references/react.md) |
| Vue | `vue` in dependencies; `nuxt` | [`references/vue.md`](references/vue.md) |
| Svelte | `svelte` in dependencies; `@sveltejs/kit`, `svelte.config.js` | [`references/svelte.md`](references/svelte.md) |
| Angular | `@angular/core` in dependencies, `angular.json` | [`references/angular.md`](references/angular.md) |

Read only the reference for the detected framework. Check the installed major version, because each reference has version-specific rules (for example Svelte 5 runes versus Svelte 4, Angular standalone components and signals, React Server Components in Next.js).

## Default folder layout

Use this only when the project has no atomic folders yet. Put it under the project's existing components directory (`src/components/`, `src/lib/components/` in SvelteKit, `src/app/` in Angular, `components/` in Nuxt):

```
components/
├── atoms/
├── molecules/
├── organisms/
└── templates/
```

Pages do not go in `components/`. They live where the framework expects routes (`app/` or `pages/` in Next.js, `src/routes/` in SvelteKit, `pages/` in Nuxt, a routed component plus a route entry in Angular and Vue Router apps). When creating the first atomic folder, tell the user the layout you're introducing so they can object.
