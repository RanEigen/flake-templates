# Customize Node.js

The overlay keeps Yarn paired with the selected Node.js package. The shell currently exposes npm, pnpm, and Yarn for upstream flexibility. A project should choose one package manager and commit its matching lock file with `package.json`. Do not mix lock files unless maintaining a deliberate migration. Add TypeScript language tools only when the project needs them.
