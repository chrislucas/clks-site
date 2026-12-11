# clks-site
Meu Blog

O site fica em [`lks-blog/`](lks-blog/): Hugo com o tema [Hextra](https://github.com/imfing/hextra)
(Hugo Module) e um layout próprio no estilo IDE por cima dele. A spec do layout está em
[`.kiro/specs/ide-layout/`](.kiro/specs/ide-layout/).

## Requisitos

- Hugo **extended** 0.170.1 (a mesma versão do CI)
- Go 1.25 ou mais novo (o Hugo usa o Go para baixar os módulos)

## Rodar localmente

```bash
cd lks-blog
hugo server            # http://localhost:1313 (pt-br) e http://localhost:1313/en/
```

Antes de abrir um PR, valide o build como o CI faz:

```bash
cd lks-blog && hugo --gc --minify --panicOnWarning && rm -rf public resources
```

## Escrever um post

Cada post é um page bundle (pasta com `index.md` e as imagens do post):

```bash
cd lks-blog
hugo new posts/meu-post/index.md      # cria com draft: true
hugo server -D                        # mostra rascunhos
```

- Tradução em inglês: `content/posts/meu-post/index.en.md`, com o mesmo `translationKey`.
- Preencha `description` e `tags`: aparecem na lista, no Open Graph e nos posts relacionados.
- Bloco de código com nome de arquivo: ` ```kotlin {filename="Snippet.kt"} `.
- Publicar: troque `draft: true` por `draft: false` (ou apague a linha).

## Personalizar

| O quê | Onde |
|---|---|
| Nome, cargo, bio e o código da home (Code Card) | `lks-blog/data/profile.yaml` |
| Textos da interface (pt-br e en) | `lks-blog/i18n/pt-br.yaml`, `lks-blog/i18n/en.yaml` |
| Abas, link do Markdown no GitHub, branch da barra de status | `params.ide` em `lks-blog/hugo.yaml` |
| Cores (modos claro e escuro) | tokens `--ide-*` e `--syn-*` em `lks-blog/assets/css/custom.css` |
| Página "sobre" (README.md) | `lks-blog/content/about.md` e `about.en.md` |

## Atualizar o tema

```bash
cd lks-blog
hugo mod get -u github.com/imfing/hextra   # atualiza go.mod e go.sum
hugo mod vendor                            # inspecione _vendor/ (templates e hooks mudam entre versões)
rm -rf _vendor
hugo --gc --minify --panicOnWarning
```

O layout sobrescreve `home.html`, `blog/list.html`, `blog/single.html`, `term.html` e `taxonomy.html`
do Hextra. Depois de atualizar, confira se esses templates e os hooks `_partials/custom/*` ainda
existem com o mesmo nome (veja "Arquitetura de arquivos" no
[design](.kiro/specs/ide-layout/design.md)).

## Branches e releases

Fluxo de branches, merges e releases: [`docs/gitflow.md`](docs/gitflow.md).
