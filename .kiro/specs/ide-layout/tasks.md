# Implementation Plan: Layout estilo IDE para o lks-blog

Ordem pensada para ter algo visível cedo: base, depois shell, home, lista, post e acabamento.
Cada fase termina com `hugo --gc --minify --panicOnWarning` passando dentro de `lks-blog/`.

## Fase 1: Base

- [x] 1. Instalar o Hextra como Hugo Module
  - [x] 1.1 Em `lks-blog/`, rodar `hugo mod init github.com/chrislucas/clks-site/lks-blog` e adicionar `module.imports` com `github.com/imfing/hextra` no `hugo.yaml`
    - _Requirements: 1.1, 1.4_
  - [x] 1.2 Rodar `hugo mod get github.com/imfing/hextra@latest` e conferir que `go.sum` foi gerado. Commitar `go.mod` e `go.sum`
    - _Requirements: 1.4_
  - [x] 1.3 Inspecionar os templates da versão instalada (`hugo mod vendor`, ler `_vendor/`, apagar depois): nome do bloco `main` no `baseof`, caminhos de home, blog list/single e term, hooks `custom/*`, chaves de `params` para tema, idioma e footer. Registrar o resultado no design.md, seção "Arquitetura de arquivos". _Feito com a v0.13.0 numa cópia do site; refazer se a versão instalada for outra_
    - _Requirements: 1.5_
  - [x] 1.4 Escrever o `hugo.yaml` base (title, baseURL, `enableGitInfo`, `markup.highlight.noClasses: false`, `params.theme.default: dark`). _Hextra v0.13.0; `baseURL` segue placeholder até definir o domínio; `locale` fica para a tarefa 2_
    - _Requirements: 1.2, 1.3, 8.2_

- [x] 2. Configurar os dois idiomas
  - [x] 2.1 Adicionar `languages` (pt-br padrão na raiz, en em `/en/`) e `defaultContentLanguage`. _Chaves do Hugo 0.170: `label` e `locale` (`languageName`/`languageCode` estão descontinuados)_
    - _Requirements: 2.1_
  - [x] 2.2 Criar `i18n/pt-br.yaml` e `i18n/en.yaml` com todos os rótulos do layout (abas, "Todas as entradas", "min de leitura", "Índice", "Próxima entrada", KDoc do Code Card, estado vazio, plural de "entries"). _O pt-br.yaml também redefine as chaves do Hextra, porque o tema só traz pt-PT. A chave `close`, que falta no próprio Hextra, foi adicionada aos dois idiomas_
    - _Requirements: 2.2, 2.5_
  - [x] 2.3 Ativar o seletor de idioma do Hextra e conferir que o fallback sem tradução leva à home do outro idioma. _Seletor no `menus.main` (`type: language-switch`), junto com busca e tema. O fallback já vem do `utils/lang-link` do Hextra_
    - _Requirements: 2.3, 2.4_
  - [x] 2.4 Gerar `hreflang` (+ `x-default`) em `_partials/custom/head-end.html`, já que o Hextra v0.13.0 não gera
    - _Requirements: 10.3_

- [x] 3. Corrigir o CI
  - [x] 3.1 Mover `pull_request` para o nível de `push`, corrigir `fetch-depth`, atualizar para `actions/checkout@v4`
    - _Requirements: 11.2, 11.3_
  - [x] 3.2 Adicionar `defaults.run.working-directory: lks-blog`, fixar `HUGO_VERSION: '0.170.1'`, cache do `HUGO_CACHEDIR` com chave no `go.sum`, build com `--panicOnWarning`. _Fica verde só depois da tarefa 1_
    - _Requirements: 11.1, 11.4, 11.5, 11.6_

- [x] 4. Conteúdo de exemplo
  - [x] 4.1 Criar `archetypes/posts.md` com `title`, `date`, `description`, `tags`, `draft: true`. _Também gera `translationKey` com o nome da pasta_
    - _Requirements: 10.1_
  - [x] 4.2 Criar `content/_index{,.en}.md`, `content/about{,.en}.md`, `content/posts/_index{,.en}.md` (com `cascade: type: blog`) e 2 posts pt-br (1 traduzido), como page bundles com um bloco de código e 3 headings. _Posts `escopo-de-coroutines` (pt-br + en) e `estado-no-compose` (pt-br), marcados como exemplo. `about` usa `layout: readme`_
    - _Requirements: 10.4, 7.2, 7.3_
  - [x] 4.3 Criar `data/profile.yaml` com placeholders, sem dados do site de referência
    - _Requirements: 4.2, 4.3_
  - [x] 4.4 Rascunho do artigo "Criando um tema para o Hugo: um layout de IDE em cima do Hextra" em `content/posts/criando-um-tema-ide-no-hugo-com-hextra/index.md` (`draft: true`). Atualizar os trechos de código do artigo se a implementação real divergir (ex.: KDoc i18n no Code Card). _Seções 4 e 5 atualizadas em 2026-12-11: tokens com contraste AA, `profile.yaml` traduzível, `developer-source.html` com `return` e KDoc do i18n, home via `ide/shell.html` e a pegadinha de especificidade do Chroma_
  - [ ] 4.5 Escrever os próximos artigos da série ao fim das Fases 2, 4/5 e do multilíngue. _Pendente: texto autoral. As "Notas da implementação" do design.md servem de roteiro_

## Fase 2: IDE Shell

- [x] 5. Tokens e tipografia
  - [x] 5.1 Baixar JetBrains Mono (woff2 400/700, OFL) para `static/fonts/` e declarar `@font-face` em `assets/css/custom.css`. _JetBrains Mono v2.304; licença em `static/fonts/JetBrainsMono-OFL.txt`_
    - _Requirements: 8.3_
  - [x] 5.2 Criar `layouts/_partials/custom/head-end.html` com `<link rel="preload">` da fonte. _O arquivo já existia (hreflang); o preload foi acrescentado_
    - _Requirements: 8.3_
  - [x] 5.3 Definir os tokens `--ide-*` e `--syn-*` para `html` (light) e `html.dark` (dark), com regras de foco visível e `prefers-reduced-motion`
    - _Requirements: 8.1, 8.2, 9.4, 9.5_

- [x] 6. Partials do shell
  - [x] 6.1 Tirar screenshots da referência (home, /posts/, um post; dark e light, desktop e mobile) e ajustar a tabela de tokens do design.md. Registrar só valores de cor e espaçamento, sem copiar assets. _Cores computadas extraídas com Playwright: é a paleta IntelliJ New UI Dark. `--ide-fg` passou a `#bcbec4`; tokens que reprovavam AA foram ajustados (ver tabela no design.md)_
    - _Requirements: 8.1_
  - [x] 6.2 `ide/shell.html` com a estrutura grid (sidebar | editor) recebendo `page`, `activeTab`, `path`, `fileType` e `body`, e o link "Pular para o conteúdo". _O skip link continua sendo o do `baseof` do Hextra; o shell fornece o `<main id="content">`. O shell também inclui a gaveta mobile do Hextra, exigida pelo `menu.js`_
    - _Requirements: 3.1, 9.1_
  - [x] 6.3 `ide/sidebar.html` com a árvore em `<details>`, a pasta `journal [N]` gerada dos posts do idioma atual e as entradas de busca, tags e RSS. _Também `Journal.md` e `README.md`. `FindInFiles.kts` é um `<button data-search-open>` (abre a busca do Hextra)_
    - _Requirements: 3.2, 3.7, 9.2_
  - [x] 6.4 `ide/tabs.html` lendo `params.ide.tabs`, com `aria-current` na aba ativa. _Inclui o link para a tradução da página (Requisito 2.3)_
    - _Requirements: 3.3, 9.2_
  - [x] 6.5 `ide/breadcrumb.html` e `ide/statusbar.html` (branch, hash do GitInfo, UTF-8, tipo do arquivo). _Branch vem de `params.ide.branch`; versão de `params.version`_
    - _Requirements: 3.4, 3.5_
  - [x] 6.6 Layout responsivo: abaixo de 768px a sidebar fica recolhida e não há scroll horizontal na página. _Conferido com Playwright em 375/768/1280px: `scrollWidth == clientWidth` em todas as páginas_
    - _Requirements: 3.6_
  - [x] 6.7 Checkpoint: renderizar o shell vazio na home e conferir os modos dark/light e os dois idiomas

## Fase 3: Home

- [x] 7. Code Card
  - [x] 7.1 `ide/developer-source.html` monta a string Kotlin a partir de `profile.yaml` e do i18n. _Campos traduzíveis via `ide/localized.html`_
    - _Requirements: 4.2, 2.5_
  - [x] 7.2 `ide/code-card.html` com `transform.Highlight` (Kotlin, números de linha em tabela), cabeçalho, rodapé `Design Preview`/`Up to date`, scroll horizontal e `sr-only` com o resumo
    - _Requirements: 4.1, 4.4, 4.5, 4.6, 9.3_
  - [x] 7.3 Mapear as classes Chroma para os tokens `--syn-*` dentro de `.ide-card`. _Escopo `.ide-syntax` (card e posts), com 4 classes para vencer o CSS do Hextra_
    - _Requirements: 8.2_

- [x] 8. Restante da home
  - [x] 8.1 `ide/profile.html` com pacote, nome, cargo, bio traduzida, tags e link para /about/
    - _Requirements: 5.1_
  - [x] 8.2 `ide/latest-entry.html` e `ide/post-row.html` (variante `compact`), listando os 12 mais recentes, com links "Todas as entradas" e "RSS". _RSS aponta para o feed da home (ver "Notas da implementação" no design.md)_
    - _Requirements: 5.2, 5.3, 5.4_
  - [x] 8.3 Estado vazio quando não há posts
    - _Requirements: 5.5_
  - [x] 8.4 `layouts/home.html` juntando tudo no shell (`activeTab: developer`, `fileType: Kotlin`)
    - _Requirements: 3.1_

## Fase 4: Journal (lista de posts)

- [x] 9. Lista e tags
  - [x] 9.1 `ide/post-row.html` variante `full` (data, tempo de leitura, título, descrição, tags; item inteiro clicável). _Link do título estendido sobre o item (`.ide-stretched`), tags por cima: sem link dentro de link_
    - _Requirements: 6.2_
  - [x] 9.2 `layouts/blog/list.html`: linha de tags, agrupamento por ano com contagem, paginação de 50
    - _Requirements: 6.1, 6.3, 6.5_
  - [x] 9.3 `layouts/term.html` reaproveitando a mesma lista para `/tags/<tag>/`. _E `layouts/taxonomy.html` para `/tags/`_
    - _Requirements: 6.4_

## Fase 5: Página de post

- [x] 10. Post
  - [x] 10.1 `ide/post-header.html`: `← Journal.md`, H1, descrição, byline (autor · cargo · data localizada) e tags
    - _Requirements: 7.1, 2.6_
  - [x] 10.2 `ide/toc.html`, exibido só com 2 ou mais headings
    - _Requirements: 7.2_
  - [x] 10.3 Estilizar blocos de código e legenda `filename` do Hextra com os tokens `--syn-*`, e limitar o corpo a 72ch
    - _Requirements: 7.3, 7.6_
  - [x] 10.4 `ide/share.html` (LinkedIn, X, link do markdown no GitHub) e `assets/js/ide.js` com o botão "Copiar link" carregado via `custom/footer.html`
    - _Requirements: 7.4_
  - [x] 10.5 `ide/related.html` (3 relacionados, configurando `related` no `hugo.yaml`) e link "Próxima entrada". _Mostra também "Entrada anterior"_
    - _Requirements: 7.5_
  - [x] 10.6 `layouts/blog/single.html` juntando tudo no shell (`activeTab: journal`, `fileType: Markdown`)
    - _Requirements: 3.1_

## Fase 6: Validação

- [x] 11. Qualidade
  - [x] 11.1 Conferir que SEO, OG, `hreflang`, RSS por idioma e sitemap do Hextra continuam presentes no HTML gerado
    - _Requirements: 10.2, 10.3_
  - [x] 11.2 Checklist visual em 375, 768 e 1280px × dark/light × pt-br/en
    - _Requirements: 3.6, 8.2_
  - [x] 11.3 Lighthouse Accessibility ≥ 95 e contraste AA dos tokens. _Lighthouse 100 (home, lista, post); axe-core sem violações_
    - _Requirements: 8.4, 9.1–9.5_
  - [x] 11.4 Navegar com JS desativado
    - _Requirements: 9.2_
  - [ ] 11.5 (Opcional) adicionar `htmltest` ao CI para links quebrados. _Não feito: aumenta o tempo do CI. Links internos conferidos localmente (0 quebrados)_
    - _Requirements: 11.6_
  - [x] 11.6 Atualizar `README.md` com como rodar (`cd lks-blog && hugo server`), criar post (`hugo new posts/<slug>/index.md`) e atualizar o tema (`hugo mod get -u`)
