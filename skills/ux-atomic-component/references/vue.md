# Vue

Vue 3 single-file components with `<script setup lang="ts">`. Follow the project's conventions where they differ from these examples. If the project is on Vue 2 or uses the Options API throughout, match that instead.

## Version notes

- **Vue 3.5+:** destructure props with defaults directly from `defineProps`. On 3.3/3.4, use `withDefaults(defineProps<...>(), { ... })`.
- **Vue 3.4+:** use `defineModel()` for `v-model` support on form atoms.
- **Nuxt:** components in `components/` are auto-imported with a path-based name (`components/atoms/Button.vue` becomes `<AtomsButton>`). Check `nuxt.config` for `components: { pathPrefix: false }`, and import explicitly if the project does.

## Atom

```vue
<!-- components/atoms/BaseButton.vue -->
<script setup lang="ts">
const { variant = 'primary', type = 'button' } = defineProps<{
  variant?: 'primary' | 'secondary';
  type?: 'button' | 'submit' | 'reset';
}>();
</script>

<template>
  <button :type="type" :class="['button', `button--${variant}`]">
    <slot />
  </button>
</template>

<style scoped>
.button { /* use the project's design tokens */ }
</style>
```

Attributes and listeners not declared as props fall through to the root element, so native attributes like `disabled` and `@click` work without extra code. Vue's style guide recommends multi-word component names (`BaseButton`, `BaseInput`) so they never clash with HTML elements; follow the project if it does otherwise.

## Molecule

```vue
<!-- components/molecules/SearchForm.vue -->
<script setup lang="ts">
import { ref, useId } from 'vue';
import BaseButton from '../atoms/BaseButton.vue';
import BaseInput from '../atoms/BaseInput.vue';
import BaseLabel from '../atoms/BaseLabel.vue';

const { label = 'Search' } = defineProps<{ label?: string }>();
const emit = defineEmits<{ search: [query: string] }>();

const id = useId();
const query = ref('');
</script>

<template>
  <form role="search" @submit.prevent="emit('search', query)">
    <BaseLabel :for="id">{{ label }}</BaseLabel>
    <BaseInput :id="id" v-model="query" type="search" />
    <BaseButton type="submit">{{ label }}</BaseButton>
  </form>
</template>
```

`useId` needs Vue 3.5+. On older versions, take the id as a prop.

## Organism

Same shape as a molecule, composed of molecules and atoms. Takes data through props, reports actions through `defineEmits`, never fetches.

## Template

Layout only. Expose each region as a named slot.

```vue
<!-- components/templates/SidebarTemplate.vue -->
<template>
  <div class="layout">
    <header class="layout__header"><slot name="header" /></header>
    <aside class="layout__sidebar"><slot name="sidebar" /></aside>
    <main class="layout__main"><slot /></main>
    <footer v-if="$slots.footer" class="layout__footer"><slot name="footer" /></footer>
  </div>
</template>
```

## Page

Fill a template's slots with real content and data.

- **Nuxt:** `pages/<route>.vue`, data from `useFetch`/`useAsyncData`. Nuxt also has `layouts/`; if the project uses them, a template may belong there instead. Ask if unclear.
- **Vue Router:** `src/pages/<Name>Page.vue` (or `src/views/` if the project uses that), registered in the router config, data loaded in the page.

## Files

Single-file components, flat in each level folder, PascalCase file names. Add `*.spec.ts` (Vitest + Vue Test Utils) and `*.stories.ts` only if the project already has those kinds of files.
