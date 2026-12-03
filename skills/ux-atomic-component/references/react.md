# React

Function components with TypeScript. Follow the project's conventions where they differ from these examples.

## Version notes

- **React 19 / Next.js App Router:** components are Server Components by default. Atoms, molecules, and organisms that use state, effects, or event handlers need `'use client'` at the top. Keep templates and pages as Server Components when they can be, and pass serialisable props down.
- **React 19:** `ref` is a regular prop. On React 18 and earlier, use `forwardRef` for atoms that wrap a native element.
- Don't add `import React from 'react'` unless the project's JSX transform needs it.

## Atom

Wrap one native element, spread the remaining native props, and forward the ref so the atom can be used anywhere the native element can.

```tsx
// components/atoms/Button/Button.tsx
import type { ComponentPropsWithRef } from 'react';
import styles from './Button.module.css';

type ButtonProps = ComponentPropsWithRef<'button'> & {
  variant?: 'primary' | 'secondary';
};

export function Button({ variant = 'primary', type = 'button', className, ...props }: ButtonProps) {
  return (
    <button
      type={type}
      className={[styles.button, styles[variant], className].filter(Boolean).join(' ')}
      {...props}
    />
  );
}
```

## Molecule

Compose atoms. Own only local UI state. Report actions through callback props named `on<Event>`.

```tsx
// components/molecules/SearchForm/SearchForm.tsx
'use client';
import { useId, useState, type FormEvent } from 'react';
import { Button } from '../../atoms/Button';
import { Input } from '../../atoms/Input';
import { Label } from '../../atoms/Label';

type SearchFormProps = {
  label?: string;
  onSearch: (query: string) => void;
};

export function SearchForm({ label = 'Search', onSearch }: SearchFormProps) {
  const id = useId();
  const [query, setQuery] = useState('');

  function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    onSearch(query);
  }

  return (
    <form role="search" onSubmit={handleSubmit}>
      <Label htmlFor={id}>{label}</Label>
      <Input id={id} type="search" value={query} onChange={(e) => setQuery(e.target.value)} />
      <Button type="submit">{label}</Button>
    </form>
  );
}
```

## Organism

Same shape as a molecule, composed of molecules and atoms. Takes data as props (`items`, `user`), never fetches it.

## Template

Layout only. Expose regions as `ReactNode` props (or `children` for the main region). No real content.

```tsx
// components/templates/SidebarTemplate/SidebarTemplate.tsx
import type { ReactNode } from 'react';
import styles from './SidebarTemplate.module.css';

type SidebarTemplateProps = {
  header: ReactNode;
  sidebar: ReactNode;
  children: ReactNode;
  footer?: ReactNode;
};

export function SidebarTemplate({ header, sidebar, children, footer }: SidebarTemplateProps) {
  return (
    <div className={styles.layout}>
      <header className={styles.header}>{header}</header>
      <aside className={styles.sidebar}>{sidebar}</aside>
      <main className={styles.main}>{children}</main>
      {footer && <footer className={styles.footer}>{footer}</footer>}
    </div>
  );
}
```

## Page

Fill a template with real content and data. Place it where the router expects it:

- **Next.js App Router:** `app/<route>/page.tsx`, default export, fetch data directly in the async Server Component.
- **Next.js Pages Router:** `pages/<route>.tsx`, default export, data from `getServerSideProps`/`getStaticProps`.
- **React Router / Remix:** route module with a `loader` for data, registered in the project's route config.
- **Plain Vite/CRA:** `src/pages/<Name>Page.tsx`, registered in the existing router setup.

## Files

Folder-per-component is the common layout: `Button/Button.tsx`, `Button/Button.module.css`, `Button/index.ts` (`export * from './Button'`). Add `Button.test.tsx` (Testing Library) and `Button.stories.tsx` only if the project already has those kinds of files.
