# Design Document: Layout estilo IDE para o lks-blog

## Visão geral

O layout fica **por cima** do Hextra, não no lugar dele. O Hextra continua cuidando de `<head>`, SEO,
Open Graph, `hreflang`, busca, toggle claro/escuro, seletor de idioma, RSS e sitemap. O projeto
sobrescreve só três templates de página (home, lista e post do tipo `blog`) e coloca tudo o que é
"IDE" em partials próprios, com prefixo `ide/`, e numa folha de estilo própria, com prefixo `.ide-`.

```
┌──────────────────────────── navbar do Hextra (busca · tema · idioma) ───────────────────────────┐
├───────────────┬─────────────────────────────────────────────────────────────────────────────────┤
│ PROJECT       │ [Developer.kt] [Journal.md] [README.md]                     ← barra de abas     │
│ ▾ lks-blog    │ app › src › main › kotlin › Developer.kt                    ← breadcrumb        │
│   ▾ app       ├─────────────────────────────────────────────────────────────────────────────────┤
│     ▾ src/... │                                                                                 │
│ ▾ journal [N] │                  conteúdo da página (Code Card, lista, post)                    │
│   post-a.md   │                                                                                 │
│   post-b.md   │                                                                                 │
│ FindInFiles   │                                                                                 │
│ topics        │                                                                                 │
│ rss.xml       │                                                                                 │
├───────────────┴─────────────────────────────────────────────────────────────────────────────────┤
│ ⎇ main ✓                                     Ln 13, Col 1   UTF-8   Kotlin                       │ ← barra de status
└─────────────────────────────────────────────────────────────────────────────────────────────────┘
```

### Decisão: manter a navbar do Hextra, IDE Shell dentro do `<main>`

| Opção | Prós | Contras |
|---|---|---|
| **A. Shell dentro do `<main>` (escolhida)** | Não sobrescreve o `baseof` do Hextra. Busca, tema e idioma continuam funcionando, e atualizar o tema é seguro. | A navbar do Hextra fica acima da "janela" da IDE (dá para estilizar como barra de título). |
| B. Sobrescrever `baseof.html` | A tela inteira vira IDE, como no original. | Acopla ao HTML interno do Hextra e quebra a cada atualização do tema. Seria preciso reimplementar busca e toggles. |

Se depois de pronto a navbar destoar, dá para reduzir a navbar via CSS (altura, cores `--ide-*`)
antes de considerar a opção B.

---

## Arquitetura de arquivos

Todos os caminhos são relativos a `lks-blog/`.

```
lks-blog/
├── go.mod / go.sum                      # Hugo Module (Hextra)
├── hugo.yaml                            # config, idiomas, menus, markup
├── archetypes/posts.md                  # hugo new posts/<slug>/index.md
├── assets/
│   ├── css/custom.css                   # carregado automaticamente pelo Hextra: tokens + componentes .ide-*
│   └── js/ide.js                        # progressive enhancement: copiar link, sidebar mobile
├── content/
│   ├── _index.md / _index.en.md         # home
│   ├── about.md / about.en.md           # layout: readme (aba README.md)
│   └── posts/
│       ├── _index.md / _index.en.md     # cascade: type: blog
│       └── <slug>/index.md, index.en.md # page bundles (imagens junto do post)
├── data/profile.yaml                    # fonte do Code Card e do bloco de perfil
├── i18n/pt-br.yaml, en.yaml             # todos os rótulos do layout
├── layouts/
│   ├── home.html                        # override da home
│   ├── blog/list.html                   # override da lista (tipo blog)
│   ├── blog/single.html                 # override do post
│   ├── term.html                        # /tags/<tag>/ reaproveitando a lista
│   ├── taxonomy.html                    # /tags/ (entrada "topics" da árvore)
│   ├── readme.html                      # páginas com `layout: readme` (/about/)
│   └── _partials/
│       ├── custom/head-end.html         # hook do Hextra: hreflang + preload da fonte
│       ├── custom/footer.html           # hook do Hextra: carrega ide.js
│       └── ide/
│           ├── shell.html               # monta sidebar + tabs + breadcrumb + slot + statusbar
│           ├── sidebar.html
│           ├── tabs.html                # abas + link para a tradução
│           ├── breadcrumb.html
│           ├── statusbar.html
│           ├── home-body.html           # corpo da home
│           ├── code-card.html
│           ├── developer-source.html    # gera a string Kotlin a partir de data/profile.yaml
│           ├── profile.html
│           ├── latest-entry.html
│           ├── post-row.html            # item de lista (home e /posts/)
│           ├── journal-body.html        # corpo de /posts/ e /tags/<tag>/
│           ├── topic-line.html          # linha #tag do topo da lista
│           ├── topics-body.html         # corpo de /tags/
│           ├── post-body.html           # corpo do post
│           ├── post-header.html
│           ├── toc.html
│           ├── share.html
│           ├── related.html             # relacionados + entrada anterior/próxima
│           ├── readme-body.html         # corpo de /about/
│           ├── tag-list.html            # tags de uma página (#tag)
│           ├── date.html / month.html   # data localizada ("02 dez 2026")
│           └── localized.html           # campo {pt-br, en} do profile.yaml
└── static/fonts/JetBrainsMono-{Regular,Bold}.woff2 + JetBrainsMono-OFL.txt
```

> **Verificado no Hextra v0.13.0 (tarefa 1.3, 2026-12-02):** os caminhos acima sobrescrevem os do
> tema. O Hextra tem `layouts/home.html`, `blog/list.html`, `blog/single.html`, `term.html` e os hooks
> vazios `_partials/custom/{head-end,footer,page-begin,page-end,content-begin,content-end,banner,navbar-title}.html`.
> Detalhes que afetam o design:
> - O `baseof.html` define o bloco `main`, e o skip link "Skip to content" aponta para `#content`.
>   **Todo override precisa ter `<main id="content">`.**
> - O CSS do tema é Tailwind com prefixo `hx:` (ex.: `hx:flex`), compilado só com as classes do tema.
> - O `head.html` concatena `variables.css` + `compiled/main.css` + `custom.css`, nessa ordem.
> - O modo de cor é a classe `light`/`dark` no `<html>`, com padrão em `params.theme.default` (`light|dark|system`).
> - No Hugo ≥ 0.156, use `hugo.Data` em vez de `site.Data` (descontinuado). No Hugo ≥ 0.158, use
>   `Language.Locale` em vez de `LanguageCode`. Na config de idiomas, use `label`/`locale`.
> - i18n: o Hextra só traz `pt.yaml` (pt-PT). O `i18n/pt-br.yaml` redefine todas as chaves do tema. A
>   chave `close` (diálogo de busca) falta nos arquivos do próprio Hextra. Use `hugo --printI18nWarnings`
>   para achar chaves sem tradução (sem `--panicOnWarning`, porque essas mensagens viram WARN).
> - O Hextra **não** gera `<link rel="alternate" hreflang>`. O projeto gera em `_partials/custom/head-end.html`.
> - O seletor de idioma aparece no footer só quando a página usa a sidebar do Hextra. Para não depender
>   disso, ele também está na navbar (`menus.main` com `params.type: language-switch`).
> - `enableGitInfo: true` + `--panicOnWarning` falha fora de um repositório Git. Em cópias soltas do
>   site, use `--enableGitInfo=false`.
> - Para inspecionar o tema: `hugo mod vendor`, ler `_vendor/github.com/imfing/hextra/`, depois apagar `_vendor/`.
>   Os módulos ficam no cache do Hugo (`hugo config | grep cachedir`), não no `GOMODCACHE`.

### Como o shell é usado pelos templates

Go templates não têm "slots". O padrão será: cada página renderiza seu conteúdo num `partial` próprio
e passa o resultado para o shell num dicionário.

```go-html-template
{{/* layouts/home.html */}}
{{ define "main" }}
  {{ $body := partial "ide/home-body.html" . }}
  {{ partial "ide/shell.html" (dict
      "page" .
      "activeTab" "developer"
      "file" "Developer.kt"
      "path" (slice "app" "src" "main" "kotlin" "Developer.kt")
      "fileType" "Kotlin"
      "body" $body) }}
{{ end }}
```

`shell.html` monta `sidebar`, `tabs`, `breadcrumb`, `<main id="content">{{ .body }}</main>` e `statusbar`.
O `id="content"` é obrigatório porque o skip link do `baseof` do Hextra aponta para ele.

---

## Modelo de dados

### `data/profile.yaml`

```yaml
package: com.seunome            # aparece no topo do código e no bloco de perfil
name: Seu Nome
role:
  pt-br: Engenheiro de Software
  en: Software Engineer
bio:
  pt-br: Escrevo sobre o que aprendo construindo software.
  en: I write about what I learn while building software.
platform: Android
language: Kotlin
focus: [Clarity, Reliability, Maintainability]   # vira Architecture.Clarity, ...
topics: [Compose, Coroutines]
tags: [Android, Kotlin, Compose, Architecture]    # chips do bloco de perfil
links:
  github: https://github.com/seu-usuario
  linkedin: ""
```

Acesso via `hugo.Data.profile` (não `site.Data`, descontinuado no Hugo 0.156). Campos traduzíveis são
mapas `{pt-br, en}`, lidos com `index .role site.Language.Lang`.

### Front matter de post

```yaml
title: "Título"
description: "Uma ou duas frases para a lista e para o OG."
date: 2026-12-02
tags: [kotlin, compose]
draft: true
translationKey: slug-estavel   # liga pt-br e en quando os slugs diferem
```

A tag principal mostrada na lista é a primeira de `tags`. O tempo de leitura vem de `.ReadingTime`.

---

## Componentes

### Code Card (`ide/code-card.html` + `ide/developer-source.html`)

1. `developer-source.html` monta a string Kotlin com `printf`/`delimit`, usando `profile.yaml` e
   os comentários KDoc vindos de `i18n` (`codeCardDoc1`, `codeCardDoc2`, `codeCardJourney`).
   Formato do código (placeholders, estrutura equivalente à da referência, texto próprio):

   ```kotlin
   package com.seunome

   import engineering.Architecture
   import kotlin.time.Lifetime

   /**
    * Construir com cuidado. Aprender sempre.
    * Compartilhar o que descubro pelo caminho.
    */
   @Composable
   fun Developer() {
       val name = "Seu Nome"
       val role = "Engenheiro de Software"

       Engineering(
           platform = "Android",
           language = "Kotlin",
           focus = listOf(
               Architecture.Clarity,
               Architecture.Reliability,
               Architecture.Maintainability,
           ),
       )

       // Notas da jornada de engenharia.
       Journal(
           topics = listOf("Compose", "Coroutines"),
           learning = Lifetime.ONGOING,
       )
   }
   ```

2. `code-card.html` chama `transform.Highlight $src "kotlin" "lineNos=table,lineNumbersInTable=true"`
   e envolve o resultado em `.ide-card` com cabeçalho e rodapé (`Design Preview` / `Up to date`).
3. Os números de linha recebem `aria-hidden="true"`, aplicado no wrapper da coluna de linhas via CSS e
   atributo. Antes do card vai um `<p class="sr-only">` com nome e cargo.

### Sidebar (`ide/sidebar.html`)

- `<nav aria-label="Project">` com listas aninhadas. As pastas usam `<details open>`, que recolhem sem JS.
- Para a pasta `journal`, `where site.RegularPages "Section" "posts"`, ordenados por data. O rótulo é
  `{{ .File.ContentBaseName }}.md`, ou o slug no caso de page bundle.
- Entradas fixas: `FindInFiles.kts` (abre a busca do Hextra; ver tarefa 4.2), `topics` (`/tags/`) e
  `rss.xml` (`.OutputFormats.Get "rss"`).
- Mobile (<768px): a sidebar inteira fica dentro de um `<details class="ide-sidebar-toggle">`.

### Abas, breadcrumb e status bar

- Abas: lista fixa vinda de `hugo.yaml` (`params.ide.tabs`), com `name`, `url` e `key`. A aba ativa
  recebe `aria-current="page"`.
- Breadcrumb: recebe `path` do template. No post, usa `journal › <slug>.md`.
- Status bar: `⎇ main ✓`, versão do site (`v{{ site.Params.version }}`), `.GitInfo.AbbreviatedHash` quando houver, `UTF-8` e `fileType`. O
  `Ln, Col` é decorativo e estático.

### Lista de posts (`blog/list.html`, `term.html`, `ide/post-row.html`)

- Agrupamento: `.Pages.GroupByDate "2006"`. Cabeçalho do grupo: `2026 · N entries` (via i18n com plural).
- Linha de tags no topo: `site.Taxonomies.tags`.
- `post-row.html` é usado na home (formato compacto: dia, mês, tag, título, tempo, seta) e na lista
  (formato completo: data, tempo, título, descrição, tags), controlado por um parâmetro `variant`.
- Paginação: `.Paginate` com `pagination.pagerSize: 50`.

### Página de post (`blog/single.html`)

Ordem: `← Journal.md` · H1 · descrição · byline · tags · TOC (`.TableOfContents`, só quando
`.Fragments.Headings` tiver 2 ou mais itens) · corpo · share · relacionados · próxima entrada.

- Legenda de arquivo em blocos de código: o Hextra já aceita ```` ```kotlin {filename="Snippet.kt"} ````.
  Reaproveitar e só reestilizar.
- Share: links `https://www.linkedin.com/sharing/share-offsite/?url=` e `https://x.com/intent/post?url=`.
  "Copiar link" é um `<button>` que só aparece se `ide.js` carregar. Link "Markdown" para o
  arquivo fonte no GitHub (`params.ide.repoURL` + caminho do arquivo).
- Relacionados: `site.RegularPages.Related .` limitado a 3. Configurar `related` em `hugo.yaml` com
  índices `tags` (peso 100) e `date` (peso 10).
- Próxima entrada: `.PrevInSection` / `.NextInSection` (atenção: no Hugo, "Next" é o mais **novo**).

---

## Tema visual

### Tokens (`assets/css/custom.css`)

O Hextra coloca a classe `light` ou `dark` no `<html>` (verificado na v0.13.0). Os tokens usam `:root` para light
e `html.dark` para dark.

**Calibrado na tarefa 6.1 (2026-12-11).** As cores computadas da referência (Playwright, só valores
de cor) são a paleta IntelliJ New UI Dark: fundo `#1e1f22`, painel `#2b2d30`, borda `#393b40`,
seleção `#2e436e`, texto `#bcbec4`, muted `#868a91` e as mesmas cores de sintaxe da proposta. A
referência não tem modo claro. Onde o valor do IntelliJ reprova no WCAG AA (4.5:1), o token foi
ajustado (marcado com *). Todos os pares abaixo passam AA contra `--ide-bg`, `--ide-panel` e
`--ide-hover`.

| Token | Dark | Light | Uso |
|---|---|---|---|
| `--ide-page` | `#131416` | `#f0f1f4` | fundo da página em volta da janela |
| `--ide-bg` | `#1e1f22` | `#ffffff` | fundo do editor |
| `--ide-panel` | `#2b2d30` | `#f7f8fa` | sidebar, abas, status bar, cards |
| `--ide-border` | `#393b40` | `#ebecf0` | divisórias |
| `--ide-fg` | `#bcbec4` | `#1e1f22` | texto |
| `--ide-muted` | `#9da0a8`* | `#5f6370`* | metadados, números de linha (IntelliJ: `#868a91` / `#6c707e`) |
| `--ide-accent` | `#3574f0` | `#3574f0` | aba ativa, borda da TOC, foco (só elementos não textuais) |
| `--ide-link` | `#6e9ef8`* | `#2f5fd0`* | links (o accent como texto fica em 3.9:1 / 4.3:1) |
| `--ide-hover` | `#303236` | `#ebecf0` | hover de linhas, abas e árvore |
| `--ide-selected` | `#2e436e` | `#d4e2ff` | arquivo atual na árvore |
| `--ide-ok` | `#6aab73` | `#067d17` | ✓ da status bar e do card |
| `--ide-code-bg` | `#2b2d30` | `#f7f8fa` | blocos de código e `code` inline nos posts |
| `--syn-keyword` | `#cf8e6d` | `#0033b3` | `fun`, `val`, `package` |
| `--syn-string` | `#6aab73` | `#067d17` | strings |
| `--syn-number` | `#2aacb8` | `#1750eb` | números |
| `--syn-comment` | `#9a9ea5`* | `#6b6f77`* | comentários/KDoc (IntelliJ: `#7a7e85` / `#8c8c8c`) |
| `--syn-annotation` | `#b3ae60` | `#7a6a0a`* | `@Composable`, tags (IntelliJ light: `#9e880d`) |
| `--syn-function` | `#56a8f5` | `#00627a` | chamadas/declarações |
| `--syn-type` | `#bcbec4` | `#1e1f22` | demais tokens |

As classes do Chroma (`.chroma .k`, `.s`, `.c`, `.nd`, `.nf`…) são mapeadas para os tokens
`--syn-*`, com escopo em `.ide-syntax` (Code Card e corpo dos posts). Assim o mesmo CSS serve aos
dois modos sem gerar duas folhas Chroma.

**Especificidade:** o Hextra pinta o código com `.dark .highlight .chroma .k` (4 classes). Os
seletores do projeto também têm 4 (`.ide-syntax .highlight .chroma .k`) e vencem por virem depois.
Um reset `.ide-syntax .highlight .chroma [class]` (o seletor de atributo conta como classe) apaga as
cores do tema que não foram mapeadas.

### Tipografia

- Mono (UI, código, títulos de lista): **JetBrains Mono** 400/700, em woff2 local, com `font-display: swap`
  e preload no `custom/head-end.html`.
- Corpo do post: a fonte sans padrão do Hextra, porque texto longo em mono cansa. Se quiser
  fidelidade total à referência, troque para mono via token `--ide-font-body`.
- Largura do corpo do post: `max-width: 72ch`.

### Regras de CSS

- Todas as classes novas usam o prefixo `.ide-` e são escritas em CSS puro. O CSS do Hextra é compilado
  com Tailwind (prefixo `hx:`), e só existem as classes que o próprio tema usa. Utilitários Tailwind arbitrários
  num template novo **não vão funcionar**.
- `@media (prefers-reduced-motion: reduce)` zera transições.
- Foco: `:focus-visible { outline: 2px solid var(--ide-accent); outline-offset: 2px; }`.

---

## Configuração (`hugo.yaml`, trecho-alvo)

```yaml
baseURL: https://SEU-DOMINIO/
title: lks-blog
enableGitInfo: true
defaultContentLanguage: pt-br
defaultContentLanguageInSubdir: false

module:
  imports:
    - path: github.com/imfing/hextra

languages:
  pt-br:
    label: Português     # Hugo 0.170: label/locale (languageName/languageCode descontinuados)
    locale: pt-BR
    weight: 1
  en:
    label: English
    locale: en-US
    weight: 2

taxonomies:
  tag: tags              # sem categories
capitalizeListTitles: false   # #kotlin, não #Kotlin

outputs:
  section: [html]        # ver "Notas da implementação": RSS

markup:
  highlight:
    noClasses: false
  goldmark:
    renderer:
      unsafe: true   # só se for usar HTML nos posts

pagination:
  pagerSize: 50

related:
  includeNewer: true
  indices:
    - { name: tags, weight: 100 }
    - { name: date, weight: 10 }

params:
  theme:
    default: dark
    displayToggle: true
  ide:
    repoURL: https://github.com/chrislucas/clks-site/blob/main/lks-blog/content
    branch: main
    tabs:
      - { key: developer, name: Developer.kt, url: / }
      - { key: journal,   name: Journal.md,   url: /posts/ }
      - { key: readme,    name: README.md,    url: /about/ }
```

As chaves de `params` do Hextra (tema, navbar, seletor de idioma, footer) devem ser conferidas na
documentação da versão instalada (tarefa 1.3). Os links "Journal" e "Sobre" da navbar estão em
`menus.main` com `identifier: journal|about`: o Hextra traduz o rótulo com `T .Identifier`.

---

## Notas da implementação (2026-12-11)

Decisões tomadas ao implementar, que não estavam no desenho original:

- **Menu mobile do Hextra.** O `menu.js` do tema procura `.hextra-sidebar-container` e quebra sem
  ele. O `shell.html` inclui `partial "sidebar.html"` com `disableSidebar: true` e
  `displayPlaceholder: false`: no desktop ele some, no mobile vira a gaveta do hamburger. O tema
  esconde a gaveta fechada com `aria-hidden`, mas deixa os links focáveis; o `ide.js` sincroniza
  `inert` com esse `aria-hidden`.
- **Sidebar sem JS.** A árvore inteira fica num `<details class="ide-sidebar">` sem `open`. No
  desktop, `::details-content { content-visibility: visible }` mostra o conteúdo e o `<summary>`
  some. O `ide.js` também abre o `<details>` no desktop, para navegadores sem `::details-content`.
- **RSS.** O `list.rss.xml` do Hextra filtra o feed de seção por `Type == nome da seção`. Como os
  posts são `type: blog` e a seção é `posts`, `/posts/index.xml` sairia vazio. O feed da home
  (`/index.xml`, `/en/index.xml`) traz as páginas de `params.rss.sections` (padrão `blog`), ou seja,
  os posts. Os links `rss.xml` e "RSS" apontam para ele, e a seção não gera RSS (`outputs.section`).
- **Página sobre.** `about.md` usa `layout: readme` → `layouts/readme.html`, para a aba
  `README.md` ficar ativa dentro do shell.
- **`/tags/`.** `layouts/taxonomy.html` também usa o shell (destino da entrada `topics`).
- **Datas.** O locale pt-BR abrevia o mês com ponto (`dez.`). `ide/month.html` tira o ponto para
  chegar em `02 dez 2026`.
- **Compartilhar.** Não passe `.Permalink` por `urlquery` dentro de `href`: o `html/template` já
  codifica valores na query string, e o resultado sairia duplo (`%253A`).
- **Code Card.** A área rolável é `.ide-card-code` (`tabindex="0"`, `role="region"`), e os `<pre>`
  do Chroma perdem o `tabindex`. A 1ª `<td>` (números de linha) recebe `aria-hidden="true"`.
- **Aviso de i18n vazio.** Com links comuns em `menus.main` (Journal, Sobre), o
  `hugo --printI18nWarnings` mostra `MISSING_TRANSLATION|pt-BR|` com chave vazia. Vem do Hextra
  v0.13.0 (some ao tirar os links do menu; as chaves `journal` e `about` existem). Não afeta o
  `--panicOnWarning`, porque o CI não usa `--printI18nWarnings`. Ignore essa linha ao procurar chaves
  faltando.
- **Landmarks.** A barra de abas inteira é o `<nav>` (inclui o link de idioma), a status bar é uma
  `<section>` com rótulo e o `<nav id="TableOfContents">` do Hugo recebe `aria-labelledby`.

---

## CI e releases

Ver `docs/gitflow.md` (fonte da verdade). Resumo do que afeta esta epic:

- PRs para `epic/site-final` (squash) **não rodam CI**. Valide localmente antes de abrir o PR:
  `cd lks-blog && hugo --gc --minify --panicOnWarning`.
- O build roda no PR `release/X.Y.Z` → `main` (checks obrigatórios `build` e `release-policy`) e no
  push na `main`. Detalhes do job `build`: `working-directory: lks-blog`, checkout com
  `fetch-depth: 0`, Hugo `0.170.1` fixado, cache do `HUGO_CACHEDIR` com chave no `go.sum`,
  `--panicOnWarning`.
- A versão do site fica em `params.version` (`# x-release-version`) no `hugo.yaml`. A barra de status
  mostra essa versão. A epic fecha com merge commit na `develop` e sai como `release major` (v1.0.0).

---

## Testes e validação

Hugo não tem testes unitários de template. A validação é feita assim (resultados de 2026-12-11 na
coluna da direita):

| Verificação | Como | Resultado |
|---|---|---|
| Build limpo | `hugo --gc --minify --panicOnWarning` local e no CI | OK |
| Links internos | `htmltest` (ou `lychee --offline`) em `public/`, como passo opcional do CI | 843 links internos, 0 quebrados (script local; CI ainda sem o passo) |
| Visual | Checklist em 375px, 768px e 1280px, nos modos dark e light, em pt-br e en | OK; sem rolagem horizontal em nenhuma combinação (Playwright) |
| Acessibilidade | Lighthouse (Accessibility ≥ 95) na home, na lista e num post | 100 / 100 / 100; axe-core sem violações em 9 páginas × 2 modos × 2 larguras |
| Contraste | Conferir os pares texto/fundo de todos os tokens num verificador WCAG | Todos ≥ 4.5:1 (ver tabela de tokens) |
| Sem JS | Desativar JS e conferir que a navegação, a sidebar (via `<details>`) e o conteúdo funcionam | OK; "Copiar link" some sem JS |

O Lighthouse ainda aponta `label-content-name-mismatch` (informativo, fora da nota) nos seletores de
idioma e tema do rodapé do Hextra. É do tema, não do layout.

---

## Riscos e pontos em aberto

1. **Cores da referência:** extraídas na tarefa 6.1 (só valores de cor). Os tokens que reprovavam
   no contraste AA foram ajustados e estão marcados na tabela.
2. **Nomes de templates e hooks do Hextra variam entre versões.** Verificados na v0.13.0. Ao rodar
   `hugo mod get -u`, repita a inspeção (`hugo mod vendor`) antes de aceitar a atualização.
3. **Originalidade.** A estrutura (IDE, Code Card, Journal) é inspiração. Textos, nome, pacote,
   logos e imagens do ardakazanci.com não devem ser copiados. Todo o conteúdo inicial é placeholder próprio.
4. **"Copiar link"** depende de `navigator.clipboard`, que exige HTTPS. Sem JS, o botão não aparece.
