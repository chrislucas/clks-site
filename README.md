# clks-site

Código do meu blog pessoal, o **lks-blog**, onde escrevo sobre o que aprendo construindo software,
principalmente Android, Kotlin e arquitetura.

O blog tem a aparência de uma IDE aberta:

- a home é um arquivo `Developer.kt`, com um perfil escrito em Kotlin e syntax highlighting;
- os posts ficam na pasta `journal` de uma árvore de projeto;
- a página "sobre" é o `README.md`;
- abas de arquivo, breadcrumb e barra de status acompanham todas as páginas.

O site é estático, bilíngue (português e inglês) e tem modo claro e escuro.

## Prints

> O nome, o cargo e os posts dos prints são conteúdo de exemplo. Os dados reais vêm de
> `lks-blog/data/profile.yaml` e de `lks-blog/content/`.

**Home (`Developer.kt`), modo escuro:** a árvore do projeto à esquerda, as abas e o perfil do autor
escrito em Kotlin.

![Home do blog no modo escuro, com a árvore do projeto e o Code Card em Kotlin](docs/images/home-dark.png)

<table>
  <tr>
    <td width="50%"><img src="docs/images/home-light.png" alt="Home do blog no modo claro"></td>
    <td width="50%"><img src="docs/images/journal-dark.png" alt="Lista de posts (Journal.md) agrupada por ano, no modo escuro"></td>
  </tr>
  <tr>
    <td align="center">Home no modo claro</td>
    <td align="center">Lista de posts (<code>Journal.md</code>), agrupada por ano e com tags</td>
  </tr>
</table>

**Post:** índice, legenda com o nome do arquivo nos blocos de código e o texto em largura de leitura.

![Página de post no modo escuro, com índice e bloco de código](docs/images/post-dark.png)

**Celular:** a árvore do projeto fica recolhida no botão "Projeto" e abre ao tocar.

<table>
  <tr>
    <td align="center"><img src="docs/images/mobile-home-dark.png" alt="Home no celular, modo escuro" width="280"></td>
    <td align="center"><img src="docs/images/mobile-tree-light.png" alt="Post no celular, modo claro, com a árvore do projeto aberta" width="280"></td>
  </tr>
  <tr>
    <td align="center">Home, modo escuro</td>
    <td align="center">Árvore do projeto aberta, modo claro</td>
  </tr>
</table>

## Tecnologias

| Tecnologia | Uso no projeto |
|---|---|
| [Hugo](https://gohugo.io/) 0.170 | Gerador de site estático: templates Go, Markdown, i18n, RSS e sitemap |
| [Hextra](https://github.com/imfing/hextra) v0.13 | Tema base: navbar, busca (FlexSearch), modo claro/escuro, seletor de idioma e SEO |
| Hugo Modules (Go 1.25) | Instala o Hextra e fixa a versão no `go.mod`/`go.sum`, sem copiar o tema para o repositório |
| Chroma | Syntax highlighting feito no build, inclusive o código Kotlin da home |
| CSS puro | Layout IDE com classes `.ide-` e cores em variáveis CSS (`--ide-*`, `--syn-*`), em contraste WCAG AA |
| JavaScript (sem framework) | Só melhorias opcionais (copiar link, sidebar). O site funciona sem JS |
| [JetBrains Mono](https://www.jetbrains.com/lp/mono/) | Fonte monoespaçada, servida pelo próprio site (licença OFL) |
| GitHub Actions | CI que valida o build com `--panicOnWarning` e publica releases versionadas |

O layout IDE fica **por cima** do Hextra: o projeto sobrescreve só alguns templates e não altera o
tema. Os detalhes estão na spec, em [`.kiro/specs/ide-layout/`](.kiro/specs/ide-layout/).

## Estrutura do repositório

```
clks-site/
├── lks-blog/              # o site Hugo
│   ├── content/           # páginas e posts (Markdown, pt-br e en)
│   ├── data/profile.yaml  # dados do autor usados na home
│   ├── layouts/           # templates do layout IDE
│   ├── assets/            # CSS e JS do layout
│   ├── i18n/              # textos da interface em pt-br e en
│   └── hugo.yaml          # configuração do site
├── docs/                  # documentação do projeto (images/ tem os prints deste README)
├── scripts/gitflow.sh     # cria releases e hotfixes
└── .github/workflows/     # CI e release
```

## Executar localmente

```bash
cd lks-blog
hugo server                # http://localhost:1313/
```

Rode o servidor dentro de `lks-blog/` (ou, da raiz, `hugo server -s lks-blog`). Na raiz do
repositório não há `hugo.yaml`, e toda página dá "Página não encontrada".

O passo a passo completo está em [`docs/executar-localmente.md`](docs/executar-localmente.md):

- instalar Hugo e Go;
- ver cada página do blog nos dois idiomas;
- criar um post;
- conferir o build antes de um PR;
- resolver problemas comuns.

## Personalizar

| O quê | Onde |
|---|---|
| Nome, cargo, bio e o código da home | `lks-blog/data/profile.yaml` |
| Textos da interface (pt-br e en) | `lks-blog/i18n/pt-br.yaml`, `lks-blog/i18n/en.yaml` |
| Abas, link do Markdown no GitHub, branch da barra de status | `params.ide` em `lks-blog/hugo.yaml` |
| Cores (modos claro e escuro) | tokens `--ide-*` e `--syn-*` em `lks-blog/assets/css/custom.css` |
| Página "sobre" | `lks-blog/content/about.md` e `about.en.md` |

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
existem com o mesmo nome. A lista está em "Arquitetura de arquivos" no
[design](.kiro/specs/ide-layout/design.md).

## Branches, CI e releases

O projeto usa um gitflow com `main`, `develop`, epics e releases versionadas. O documento explica:

- de onde sai cada branch e qual tipo de merge usar;
- quando a CI roda;
- como gerar uma release.

Leia em [`docs/gitflow.md`](docs/gitflow.md).
