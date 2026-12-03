# Angular

Standalone components with signals and TypeScript. Follow the project's conventions where they differ from these examples.

## Version notes

- **Angular 17+:** use standalone components, built-in control flow (`@if`, `@for`), and `ChangeDetectionStrategy.OnPush`.
- **Angular 17.1+ / 17.3+:** use `input()`, `input.required()`, and `output()` instead of `@Input()`/`@Output()` decorators. Use `model()` for two-way binding on form atoms.
- **Angular 19+:** `standalone: true` is the default and can be left out. On 17/18, add it.
- **Older or NgModule-based projects:** match them: decorators, declare the component in the existing module.
- Check `angular.json` (`schematics`) for the component prefix, style language, and whether `.spec.ts` files are skipped. Prefer `ng generate component <path> --dry-run` to confirm naming, then write the files by hand so the content follows atomic rules.

## Atom

Use an attribute selector on the native element for atoms that wrap one (`button[appButton]`), so native semantics, attributes, and events need no re-implementation.

```ts
// src/app/components/atoms/button/button.component.ts
import { ChangeDetectionStrategy, Component, input } from '@angular/core';

@Component({
  selector: 'button[appButton]',
  template: '<ng-content />',
  styleUrl: './button.component.css',
  changeDetection: ChangeDetectionStrategy.OnPush,
  host: {
    class: 'button',
    '[class.button--primary]': "variant() === 'primary'",
    '[class.button--secondary]': "variant() === 'secondary'",
  },
})
export class ButtonComponent {
  readonly variant = input<'primary' | 'secondary'>('primary');
}
```

Used as `<button appButton type="submit">Search</button>`.

## Molecule

Compose atoms through `imports`. Report actions through `output()`.

```ts
// src/app/components/molecules/search-form/search-form.component.ts
import { ChangeDetectionStrategy, Component, input, output, signal } from '@angular/core';
import { ButtonComponent } from '../../atoms/button/button.component';
import { InputComponent } from '../../atoms/input/input.component';
import { LabelComponent } from '../../atoms/label/label.component';

let nextId = 0;

@Component({
  selector: 'app-search-form',
  imports: [ButtonComponent, InputComponent, LabelComponent],
  template: `
    <form role="search" (submit)="submit($event)">
      <label appLabel [for]="id">{{ label() }}</label>
      <input appInput [id]="id" type="search" [value]="query()" (input)="query.set($any($event.target).value)" />
      <button appButton type="submit">{{ label() }}</button>
    </form>
  `,
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class SearchFormComponent {
  readonly label = input('Search');
  readonly search = output<string>();

  protected readonly id = `search-form-${nextId++}`;
  protected readonly query = signal('');

  protected submit(event: Event): void {
    event.preventDefault();
    this.search.emit(this.query());
  }
}
```

If the project uses reactive forms, use a `FormControl` instead of the signal, and implement `ControlValueAccessor` on form atoms.

## Organism

Same shape as a molecule, composed of molecules and atoms. Takes data through `input()`, reports actions through `output()`, and doesn't inject data services.

## Template

Layout only. Expose regions with multi-slot content projection.

```ts
// src/app/components/templates/sidebar-template/sidebar-template.component.ts
import { ChangeDetectionStrategy, Component } from '@angular/core';

@Component({
  selector: 'app-sidebar-template',
  template: `
    <div class="layout">
      <header class="layout__header"><ng-content select="[templateHeader]" /></header>
      <aside class="layout__sidebar"><ng-content select="[templateSidebar]" /></aside>
      <main class="layout__main"><ng-content /></main>
      <footer class="layout__footer"><ng-content select="[templateFooter]" /></footer>
    </div>
  `,
  styleUrl: './sidebar-template.component.css',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class SidebarTemplateComponent {}
```

## Page

A routed component that fills a template with real content and data. Put it in `src/app/pages/<name>/<name>.page.ts` (or the project's routes folder), register it in `app.routes.ts` (lazy-load with `loadComponent` if the project does), and get data from an injected service, a resolver, or route input binding. This is the only level that injects data services.

## Files

Folder-per-component with kebab-case names: `button.component.ts`, `button.component.html` (or an inline template, matching the project), `button.component.css`/`.scss`. On Angular 20+ projects that follow the new style guide, names drop the `.component` suffix (`button.ts`); match what exists. Add `*.spec.ts` only if the project doesn't skip tests in its schematics, and `*.stories.ts` only if it already uses Storybook.
