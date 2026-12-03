# Svelte

Svelte 5 with runes and TypeScript. Follow the project's conventions where they differ from these examples.

## Version notes

- **Svelte 5:** use `$props()`, `$state()`, `$derived()`, snippets and `{@render}`, and event attributes (`onclick`) with callback props. Don't use `export let`, `<slot>`, `createEventDispatcher`, or `on:click`.
- **Svelte 4:** if the project is still on Svelte 4 (or Svelte 5 in legacy mode throughout), match it: `export let`, `<slot>`, `createEventDispatcher`, `on:` directives.
- **SvelteKit:** components go in `src/lib/components/` and are imported via `$lib`.

## Atom

Spread the remaining props onto the native element so native attributes and event handlers pass through.

```svelte
<!-- src/lib/components/atoms/Button.svelte -->
<script lang="ts">
  import type { Snippet } from 'svelte';
  import type { HTMLButtonAttributes } from 'svelte/elements';

  type Props = HTMLButtonAttributes & {
    variant?: 'primary' | 'secondary';
    children: Snippet;
  };

  let { variant = 'primary', type = 'button', children, ...rest }: Props = $props();
</script>

<button {type} class="button button--{variant}" {...rest}>
  {@render children()}
</button>

<style>
  .button { /* use the project's design tokens */ }
</style>
```

## Molecule

Report actions through callback props named `on<event>`.

```svelte
<!-- src/lib/components/molecules/SearchForm.svelte -->
<script lang="ts">
  import Button from '$lib/components/atoms/Button.svelte';
  import Input from '$lib/components/atoms/Input.svelte';
  import Label from '$lib/components/atoms/Label.svelte';

  type Props = {
    label?: string;
    onsearch: (query: string) => void;
  };

  let { label = 'Search', onsearch }: Props = $props();
  const id = $props.id();
  let query = $state('');

  function handleSubmit(event: SubmitEvent) {
    event.preventDefault();
    onsearch(query);
  }
</script>

<form role="search" onsubmit={handleSubmit}>
  <Label for={id}>{label}</Label>
  <Input {id} type="search" bind:value={query} />
  <Button type="submit">{label}</Button>
</form>
```

`$props.id()` needs Svelte 5.20+. On older versions, take the id as a prop. `bind:value` on a child component requires the child to declare that prop with `$bindable()`.

## Organism

Same shape as a molecule, composed of molecules and atoms. Takes data through props, never fetches.

## Template

Layout only. Expose each region as a snippet prop.

```svelte
<!-- src/lib/components/templates/SidebarTemplate.svelte -->
<script lang="ts">
  import type { Snippet } from 'svelte';

  type Props = {
    header: Snippet;
    sidebar: Snippet;
    children: Snippet;
    footer?: Snippet;
  };

  let { header, sidebar, children, footer }: Props = $props();
</script>

<div class="layout">
  <header class="layout__header">{@render header()}</header>
  <aside class="layout__sidebar">{@render sidebar()}</aside>
  <main class="layout__main">{@render children()}</main>
  {#if footer}
    <footer class="layout__footer">{@render footer()}</footer>
  {/if}
</div>
```

## Page

Fill a template with real content and data.

- **SvelteKit:** `src/routes/<route>/+page.svelte`, with data loaded in `+page.ts` or `+page.server.ts` and received through `let { data } = $props()`. SvelteKit's `+layout.svelte` is for shared app chrome; a template is still a component in `src/lib/components/templates/` that pages fill in.
- **Plain Svelte + Vite:** `src/pages/<Name>Page.svelte`, registered in the project's existing router.

## Files

One `.svelte` file per component, flat in each level folder, PascalCase names. Add `*.test.ts` (Vitest + Testing Library) and `*.stories.svelte`/`*.stories.ts` only if the project already has those kinds of files.
