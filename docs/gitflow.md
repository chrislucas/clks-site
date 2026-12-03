# Gitflow do site

Como o código anda entre os branches, qual tipo de merge usar em cada caso, quando a CI roda e como
sai uma release.

```mermaid
gitGraph
  commit id: "v0.0.0"
  branch develop
  checkout develop
  branch epic/site-final
  checkout epic/site-final
  commit id: "feat: hextra (squash)"
  commit id: "feat: shell IDE (squash)"
  checkout develop
  merge epic/site-final id: "merge commit"
  branch release/1.0.0
  checkout release/1.0.0
  commit id: "release: v1.0.0"
  checkout main
  merge release/1.0.0 tag: "v1.0.0"
  checkout develop
  merge main id: "back-merge"
```

## Branches

| Branch | Sai de | Vai para | Merge | CI |
|---|---|---|---|---|
| `main` | — | — | — | push (se `lks-blog/` ou `ci.yml` mudar) |
| `develop` | `main` (uma vez) | — | — | não roda |
| `epic/<nome>` | `develop` | `develop` | **merge commit** | não roda |
| `feat/*`, `fix/*`, `docs/*`, `chore/*` | `epic/*` ou `develop` | o branch de onde saiu | **squash** | não roda |
| `release/X.Y.Z` | `develop` | `main` | **merge commit** | build + `release-policy` no PR |
| `hotfix/X.Y.Z` | `main` | `main` | **merge commit** | build + `release-policy` no PR |
| back-merge | `main` | `develop` | **merge commit** | não roda |

### Por que squash em uns e merge commit em outros

- **Squash para trabalho do dia a dia** (`feat/*` → `epic/*`/`develop`): os commits de "wip" e
  "corrigindo typo" viram **um** commit por PR, com o título do PR. O histórico da develop fica
  legível e cada mudança pode ser revertida inteira.
- **Merge commit entre branches de longa duração** (`epic` → `develop`, `release` → `main`,
  `main` → `develop`): o histórico dos dois lados é preservado. Se uma release fosse feita com squash
  na main, a main teria um commit que a develop não tem. No back-merge, o Git veria tudo como
  conflito, e a próxima release traria de novo mudanças já publicadas.
- **Rebase merge fica desativado** no repositório: ele reescreve os SHAs e cria o mesmo problema de
  divergência.

## Fluxo do dia a dia

### Feature dentro de uma epic (agora: `epic/site-final`)

```bash
git switch epic/site-final && git pull
git switch -c feat/nome-curto
# ... commits ...
git push -u origin feat/nome-curto
gh pr create --base epic/site-final --fill
```

Merge: **Squash and merge**. O branch é apagado automaticamente depois do merge.

### Fechar a epic

Quando a epic estiver pronta, abra um PR `epic/site-final` → `develop`:

```bash
gh pr create --base develop --head epic/site-final --title "epic: site final"
```

Merge: **Create a merge commit**.

### Feature fora de epic

Mesmo fluxo da feature, mas saindo da `develop` e com PR para a `develop` (**squash**).

## Release

Rode localmente (não gasta CI):

```bash
scripts/gitflow.sh release minor    # ou major / patch
```

O script:

1. lê a versão atual da `origin/develop` (`params.version` em `lks-blog/hugo.yaml`);
2. cria `release/X.Y.Z` a partir da `develop` e grava a nova versão num commit `release: vX.Y.Z`;
3. faz push e abre o PR `release/X.Y.Z` → `main`.

No PR, a CI roda dois checks obrigatórios:

- **`release-policy`**: o branch é `release/*` ou `hotfix/*`, o nome bate com a versão do
  `hugo.yaml`, a tag ainda não existe e a versão é maior que a última release;
- **`build`**: `hugo --gc --minify --panicOnWarning`.

Correções de última hora podem ser commitadas direto no `release/X.Y.Z`. Merge: **Create a merge commit**.

Depois do merge, a Action **Release** (`.github/workflows/release.yml`):

1. cria a tag `vX.Y.Z` e o GitHub Release, com notas geradas a partir dos PRs;
2. abre o PR `main` → `develop` (back-merge). Merge: **Create a merge commit**.

Com o back-merge, a develop passa a ter a versão nova. A versão na develop é sempre a da última
release publicada.

### Qual parte da versão aumentar (SemVer)

| Mudança | Comando |
|---|---|
| Correção visual, texto, ajuste pequeno | `release patch` |
| Página, seção ou recurso novo; posts novos | `release minor` |
| Redesenho, mudança de URLs, troca de tema | `release major` |

O site fica em `0.x` até a `epic/site-final` ser publicada. Essa release é a `1.0.0`
(`release major`).

## Hotfix

Para algo quebrado em produção que não pode esperar a próxima release:

```bash
scripts/gitflow.sh hotfix           # main -> hotfix/X.Y.(Z+1), PR draft para a main
# commite a correção no hotfix/X.Y.Z, faça push e marque o PR como "Ready for review"
```

A CI não roda enquanto o PR estiver em draft. Merge: **Create a merge commit**. Tag, release e
back-merge são automáticos, como numa release.

## Versão

- Fica em `lks-blog/hugo.yaml`, na linha marcada:

  ```yaml
  params:
    version: 1.2.3 # x-release-version
  ```

- Não edite à mão: o `scripts/gitflow.sh` altera, e a CI e a Action leem essa linha pelo marcador
  `# x-release-version`.
- Nos templates: `{{ site.Params.version }}`, por exemplo na barra de status da IDE.
- `scripts/gitflow.sh version` mostra a versão de `develop`, de `main` e a última tag.

## Regras de CI (custo)

| Evento | O que roda | Por quê |
|---|---|---|
| PR para `main` (não draft) | `release-policy` + `build` | São checks obrigatórios. Sem filtro de caminho, porque um check obrigatório filtrado ficaria pendente para sempre. |
| Push na `main` | `build`, só se `lks-blog/**` ou `ci.yml` mudar; `Release` (segundos, sem build) | Confirma o que foi para produção e publica a versão. |
| PR para `develop`/`epic/*` | nada | Trabalho do dia a dia não gasta minutos. Rode `hugo --panicOnWarning` localmente. |
| Qualquer execução | `concurrency` cancela a anterior do mesmo branch; `timeout-minutes` limita jobs travados | |

Antes de abrir um PR para a epic ou a develop, valide localmente:

```bash
cd lks-blog && hugo --gc --minify --panicOnWarning && rm -rf public resources
```

## Regras no GitHub (rulesets)

Configuradas em *Settings → Rules → Rulesets*:

| Ruleset | Alvo | Regras |
|---|---|---|
| `main` | `main` | PR obrigatório, só **merge commit**, checks `release-policy` e `build` obrigatórios, sem force-push, sem apagar |
| `develop` | `develop` | PR obrigatório, **squash** ou **merge commit**, sem force-push, sem apagar |
| `epic` | `epic/**` | PR obrigatório, só **squash**, sem force-push |

Configurações do repositório: rebase merge desativado, branch apagado depois do merge, título do
commit de squash/merge = título do PR. Actions podem criar PRs, necessário para o back-merge.

**Limite:** o GitHub não permite definir o tipo de merge pelo branch de **origem**, só pelo de
destino. Na `develop` os dois tipos ficam liberados: **squash** para `feat/*`, **merge commit** para
`epic/*` e para o back-merge da `main`. O template de PR lembra qual usar.
