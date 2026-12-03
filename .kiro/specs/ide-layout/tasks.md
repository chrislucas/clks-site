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

- [ ] 4. Conteúdo de exemplo
  - [ ] 4.1 Criar `archetypes/posts.md` com `title`, `date`, `description`, `tags`, `draft: true`
    - _Requirements: 10.1_
  - [ ] 4.2 Criar `content/_index{,.en}.md`, `content/about{,.en}.md`, `content/posts/_index{,.en}.md` (com `cascade: type: blog`) e 2 posts pt-br (1 traduzido), como page bundles com um bloco de código e 3 headings
    - _Requirements: 10.4, 7.2, 7.3_
  - [ ] 4.3 Criar `data/profile.yaml` com placeholders, sem dados do site de referência
    - _Requirements: 4.2, 4.3_
  - [x] 4.4 Rascunho do artigo "Criando um tema para o Hugo: um layout de IDE em cima do Hextra" em `content/posts/criando-um-tema-ide-no-hugo-com-hextra/index.md` (`draft: true`). Atualizar os trechos de código do artigo se a implementação real divergir (ex.: KDoc i18n no Code Card)
  - [ ] 4.5 Escrever os próximos artigos da série ao fim das Fases 2, 4/5 e do multilíngue

## Fase 2: IDE Shell

- [ ] 5. Tokens e tipografia
  - [ ] 5.1 Baixar JetBrains Mono (woff2 400/700, OFL) para `static/fonts/` e declarar `@font-face` em `assets/css/custom.css`
    - _Requirements: 8.3_
  - [ ] 5.2 Criar `layouts/_partials/custom/head-end.html` com `<link rel="preload">` da fonte
    - _Requirements: 8.3_
  - [ ] 5.3 Definir os tokens `--ide-*` e `--syn-*` para `html` (light) e `html.dark` (dark), com regras de foco visível e `prefers-reduced-motion`
    - _Requirements: 8.1, 8.2, 9.4, 9.5_

- [ ] 6. Partials do shell
  - [ ] 6.1 Tirar screenshots da referência (home, /posts/, um post; dark e light, desktop e mobile) e ajustar a tabela de tokens do design.md. Registrar só valores de cor e espaçamento, sem copiar assets
    - _Requirements: 8.1_
  - [ ] 6.2 `ide/shell.html` com a estrutura grid (sidebar | editor) recebendo `page`, `activeTab`, `path`, `fileType` e `body`, e o link "Pular para o conteúdo"
    - _Requirements: 3.1, 9.1_
  - [ ] 6.3 `ide/sidebar.html` com a árvore em `<details>`, a pasta `journal [N]` gerada dos posts do idioma atual e as entradas de busca, tags e RSS
    - _Requirements: 3.2, 3.7, 9.2_
  - [ ] 6.4 `ide/tabs.html` lendo `params.ide.tabs`, com `aria-current` na aba ativa
    - _Requirements: 3.3, 9.2_
  - [ ] 6.5 `ide/breadcrumb.html` e `ide/statusbar.html` (branch, hash do GitInfo, UTF-8, tipo do arquivo)
    - _Requirements: 3.4, 3.5_
  - [ ] 6.6 Layout responsivo: abaixo de 768px a sidebar fica recolhida e não há scroll horizontal na página
    - _Requirements: 3.6_
  - [ ] 6.7 Checkpoint: renderizar o shell vazio na home e conferir os modos dark/light e os dois idiomas

## Fase 3: Home

- [ ] 7. Code Card
  - [ ] 7.1 `ide/developer-source.html` monta a string Kotlin a partir de `profile.yaml` e do i18n
    - _Requirements: 4.2, 2.5_
  - [ ] 7.2 `ide/code-card.html` com `transform.Highlight` (Kotlin, números de linha em tabela), cabeçalho, rodapé `Design Preview`/`Up to date`, scroll horizontal e `sr-only` com o resumo
    - _Requirements: 4.1, 4.4, 4.5, 4.6, 9.3_
  - [ ] 7.3 Mapear as classes Chroma para os tokens `--syn-*` dentro de `.ide-card`
    - _Requirements: 8.2_

- [ ] 8. Restante da home
  - [ ] 8.1 `ide/profile.html` com pacote, nome, cargo, bio traduzida, tags e link para /about/
    - _Requirements: 5.1_
  - [ ] 8.2 `ide/latest-entry.html` e `ide/post-row.html` (variante `compact`), listando os 12 mais recentes, com links "Todas as entradas" e "RSS"
    - _Requirements: 5.2, 5.3, 5.4_
  - [ ] 8.3 Estado vazio quando não há posts
    - _Requirements: 5.5_
  - [ ] 8.4 `layouts/home.html` juntando tudo no shell (`activeTab: developer`, `fileType: Kotlin`)
    - _Requirements: 3.1_

## Fase 4: Journal (lista de posts)

- [ ] 9. Lista e tags
  - [ ] 9.1 `ide/post-row.html` variante `full` (data, tempo de leitura, título, descrição, tags; item inteiro clicável)
    - _Requirements: 6.2_
  - [ ] 9.2 `layouts/blog/list.html`: linha de tags, agrupamento por ano com contagem, paginação de 50
    - _Requirements: 6.1, 6.3, 6.5_
  - [ ] 9.3 `layouts/term.html` reaproveitando a mesma lista para `/tags/<tag>/`
    - _Requirements: 6.4_

## Fase 5: Página de post

- [ ] 10. Post
  - [ ] 10.1 `ide/post-header.html`: `← Journal.md`, H1, descrição, byline (autor · cargo · data localizada) e tags
    - _Requirements: 7.1, 2.6_
  - [ ] 10.2 `ide/toc.html`, exibido só com 2 ou mais headings
    - _Requirements: 7.2_
  - [ ] 10.3 Estilizar blocos de código e legenda `filename` do Hextra com os tokens `--syn-*`, e limitar o corpo a 72ch
    - _Requirements: 7.3, 7.6_
  - [ ] 10.4 `ide/share.html` (LinkedIn, X, link do markdown no GitHub) e `assets/js/ide.js` com o botão "Copiar link" carregado via `custom/footer.html`
    - _Requirements: 7.4_
  - [ ] 10.5 `ide/related.html` (3 relacionados, configurando `related` no `hugo.yaml`) e link "Próxima entrada"
    - _Requirements: 7.5_
  - [ ] 10.6 `layouts/blog/single.html` juntando tudo no shell (`activeTab: journal`, `fileType: Markdown`)
    - _Requirements: 3.1_

## Fase 6: Validação

- [ ] 11. Qualidade
  - [ ] 11.1 Conferir que SEO, OG, `hreflang`, RSS por idioma e sitemap do Hextra continuam presentes no HTML gerado
    - _Requirements: 10.2, 10.3_
  - [ ] 11.2 Checklist visual em 375, 768 e 1280px × dark/light × pt-br/en
    - _Requirements: 3.6, 8.2_
  - [ ] 11.3 Lighthouse Accessibility ≥ 95 e contraste AA dos tokens
    - _Requirements: 8.4, 9.1–9.5_
  - [ ] 11.4 Navegar com JS desativado
    - _Requirements: 9.2_
  - [ ] 11.5 (Opcional) adicionar `htmltest` ao CI para links quebrados
    - _Requirements: 11.6_
  - [ ] 11.6 Atualizar `README.md` com como rodar (`cd lks-blog && hugo server`), criar post (`hugo new posts/<slug>/index.md`) e atualizar o tema (`hugo mod get -u`)
