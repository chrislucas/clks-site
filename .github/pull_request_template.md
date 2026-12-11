## O que muda

<!-- Uma ou duas frases. -->

## Destino e tipo de merge

<!-- Confira antes de clicar em merge. Tabela completa em docs/gitflow.md. -->

| De → Para | Merge |
|---|---|
| `feat/*`, `fix/*`, `docs/*`, `chore/*` → `epic/*` ou `develop` | **Squash and merge** |
| `epic/*` → `develop` | **Create a merge commit** |
| `release/*`, `hotfix/*` → `main` | **Create a merge commit** |
| `main` → `develop` (back-merge) | **Create a merge commit** |
