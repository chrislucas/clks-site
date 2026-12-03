# Requirements Document: Layout estilo IDE para o lks-blog

## Introdução

O blog `lks-blog` (Hugo, pasta `lks-blog/` deste repositório) terá um layout inspirado no
[ardakazanci.com](https://ardakazanci.com/). Nesse site, todo o blog fica dentro de uma moldura de
IDE: árvore de projeto, abas de arquivo, breadcrumb, código com números de linha e barra de status.
A base é o tema **Hextra**, instalado como **Hugo Module**. A customização acontece só em `layouts/`,
`assets/`, `data/` e `i18n/` do projeto, e o tema não é alterado.

### Decisões já tomadas

| Tema | Decisão |
|---|---|
| Escopo | Home, lista de posts e página de post no estilo IDE |
| Card de código da home | Kotlin/Compose com placeholders, lidos de `data/profile.yaml` |
| Instalação do Hextra | Hugo Module (`go.mod`). Go 1.25 já está instalado e o CI já configura Go |
| Idiomas | Português (padrão) e inglês |

### Estado atual do projeto (2026-12-02)

- `lks-blog/hugo.yaml` tem só `baseURL: https://example.org/`, `locale` e `title` de exemplo.
- `layouts/`, `assets/`, `content/`, `data/`, `i18n/` e `themes/` estão vazios. Não existe `go.mod`.
- Hugo local: v0.170.1 extended. Go local: 1.25.6.
- `.github/workflows/ci.yml` tinha três defeitos que quebravam ou enfraqueciam o build (ver Requisito 11). Corrigido em 2026-12-02.

### Fora do escopo (pode virar outra spec)

- Comentários (Giscus) e newsletter (beehiiv), que existem no site de referência.
- Busca customizada: usa a busca nativa do Hextra (FlexSearch).
- Deploy/hospedagem. Esta spec cobre só o build no CI.

### Glossário

- **IDE Shell**: a moldura comum às páginas, formada por árvore de projeto, barra de abas, breadcrumb e barra de status.
- **Code Card**: o bloco de código com números de linha e syntax highlighting na home.
- **Journal**: nome de exibição da seção de posts (`content/posts/`).

---

## Requisitos

### Requisito 1: Instalação e configuração do Hextra

**User Story:** Como autor do blog, quero o Hextra instalado como Hugo Module e configurado para o meu
site, para poder atualizar o tema sem mexer nas minhas customizações.

#### Acceptance Criteria

1. THE projeto SHALL ter um `lks-blog/go.mod` com o módulo do site e o Hextra declarado em `module.imports` no `hugo.yaml`.
2. WHEN `hugo server` rodar dentro de `lks-blog/`, THE site SHALL compilar sem erros nem warnings de template.
3. THE `hugo.yaml` SHALL definir `title`, `baseURL` real (ou placeholder documentado), `enableGitInfo` e `markup.highlight` com classes CSS (`noClasses: false`).
4. THE versão do Hextra SHALL ficar fixada no `go.sum`, e a atualização SHALL ser feita só com `hugo mod get -u`.
5. THE projeto SHALL NOT conter cópias de arquivos do Hextra, exceto os layouts deliberadamente sobrescritos e listados no design.

### Requisito 2: Multilíngue (pt-BR e en)

**User Story:** Como leitor, quero ler o blog em português ou em inglês e trocar de idioma em qualquer página.

#### Acceptance Criteria

1. THE site SHALL ter `pt-br` como idioma padrão, servido na raiz (`/`), e `en` servido em `/en/`.
2. THE textos fixos do layout (ex.: "min de leitura", "Todas as entradas", "Índice") SHALL vir de `i18n/pt-br.yaml` e `i18n/en.yaml`, e nenhum texto de interface SHALL ficar fixo em template.
3. WHEN uma página tiver tradução, THE IDE Shell SHALL mostrar um link para a versão no outro idioma.
4. WHEN uma página não tiver tradução, THE seletor de idioma SHALL levar à home do outro idioma.
5. THE Code Card SHALL mostrar os comentários do código (KDoc) no idioma da página.
6. THE datas SHALL ser formatadas conforme o idioma (`02 dez 2026` / `02 Dec 2026`).

### Requisito 3: IDE Shell (moldura comum)

**User Story:** Como leitor, quero navegar pelo blog como se fosse um projeto aberto numa IDE, com
árvore de arquivos, abas e barra de status.

#### Acceptance Criteria

1. THE home, a lista de posts e a página de post SHALL ser renderizadas dentro do IDE Shell.
2. THE IDE Shell SHALL ter uma barra lateral "Project" com a árvore `<site> > app > src/main/kotlin > <pacote>`, uma pasta `journal [N entries]` com um arquivo por post e entradas para busca, tags e RSS.
3. THE IDE Shell SHALL ter uma barra de abas: `Developer.kt` (home), `Journal.md` (lista de posts) e `README.md` (sobre). A aba da página atual SHALL ficar destacada.
4. THE IDE Shell SHALL ter um breadcrumb no formato de caminho de arquivo, derivado da página atual.
5. THE IDE Shell SHALL ter uma barra de status no rodapé com branch/indicador, versão do site (`site.Params.version`), encoding (`UTF-8`) e tipo do arquivo (`Kotlin` ou `Markdown`).
6. WHEN a largura da tela for menor que 768px, THE barra lateral SHALL ficar recolhida atrás de um botão, e o conteúdo SHALL ocupar a largura total sem rolagem horizontal da página.
7. THE N de `journal [N entries]` SHALL ser calculado a partir dos posts publicados no idioma atual.

### Requisito 4: Code Card da home

**User Story:** Como visitante, quero ver um perfil do autor escrito como código Kotlin/Compose, com syntax highlighting.

#### Acceptance Criteria

1. THE home SHALL mostrar um Code Card com cabeçalho (`Developer`, `Illustrative profile · Kotlin`), números de linha e o código com syntax highlighting.
2. THE código SHALL ser gerado a partir de `data/profile.yaml` (nome, cargo, plataforma, linguagem, focos, tópicos), e trocar um valor no YAML SHALL atualizar o card sem editar template.
3. THE valores iniciais SHALL ser placeholders genéricos (ex.: `"Seu Nome"`, `"Software Engineer"`) e SHALL NOT copiar textos, nome ou pacote do site de referência.
4. THE highlighting SHALL ser feito no build pelo Chroma do Hugo (`transform.Highlight`), sem JavaScript.
5. THE Code Card SHALL ter rodapé com os rótulos `Design Preview` e `Up to date` (traduzidos via i18n).
6. WHEN o código for mais largo que o card, THE card SHALL rolar horizontalmente sem quebrar linhas de código.

### Requisito 5: Bloco de perfil e entradas na home

**User Story:** Como visitante, quero ver quem escreve o blog e as últimas publicações logo na home.

#### Acceptance Criteria

1. THE home SHALL mostrar abaixo do Code Card: link "Read the story behind the code" para `/about/`, bloco de perfil (pacote, nome, cargo, bio de uma linha, tags) e link para a página sobre.
2. THE home SHALL mostrar um card "Última entrada" com título, data e link do post mais recente.
3. THE home SHALL listar os 12 posts mais recentes do idioma atual, com dia, mês, tag principal, título, tempo de leitura e seta de link.
4. THE seção Journal SHALL ter links "Todas as entradas" (`/posts/`) e "RSS".
5. IF não houver posts publicados, THEN THE home SHALL mostrar uma mensagem de estado vazio em vez de listas quebradas.

### Requisito 6: Lista de posts (Journal)

**User Story:** Como leitor, quero ver todos os posts numa lista única, agrupada por ano e filtrável por tag.

#### Acceptance Criteria

1. THE página `/posts/` SHALL listar os posts em coluna única (não em grade de cards), agrupados por ano (`2026 · N entries`), do mais recente para o mais antigo.
2. EACH item SHALL mostrar data, tempo de leitura, título, descrição (`description` ou resumo) e tags, e o item inteiro SHALL ser clicável.
3. THE página SHALL mostrar no topo uma linha de tags (`#kotlin`, `#android`…) com link para `/tags/<tag>/`.
4. THE páginas de tag (`/tags/<tag>/`) SHALL usar o mesmo template de lista.
5. WHEN houver mais de 50 posts, THE lista SHALL paginar.

### Requisito 7: Página de post

**User Story:** Como leitor, quero ler o post dentro da moldura IDE com índice, código legível e navegação para o próximo post.

#### Acceptance Criteria

1. THE página de post SHALL ter um link de volta `← Journal.md`, o título H1, a descrição, o byline (autor · cargo · data) e as tags.
2. WHEN o post tiver ao menos dois headings H2/H3, THE página SHALL mostrar o bloco "Structure · Table of Contents" com âncoras.
3. THE blocos de código SHALL aceitar legenda com nome de arquivo (ex.: `Snippet.kt`), via atributo do code fence ou shortcode.
4. THE página SHALL mostrar um bloco de compartilhamento: copiar link, LinkedIn, X e link para o markdown fonte.
5. THE página SHALL mostrar até 3 posts relacionados (`.Site.RegularPages.Related`) e o link "Próxima entrada".
6. THE corpo do post SHALL manter largura de leitura confortável (cerca de 70–80 caracteres por linha).

### Requisito 8: Tema visual (cores, fontes, modos claro/escuro)

**User Story:** Como leitor, quero um visual de editor de código coerente, nos modos escuro e claro.

#### Acceptance Criteria

1. THE cores SHALL ser definidas como CSS custom properties (tokens `--ide-*`) num único arquivo, com um conjunto para dark e outro para light.
2. THE modo padrão SHALL ser dark, e o toggle de tema do Hextra SHALL alternar também os tokens `--ide-*` e as cores do Chroma.
3. THE fonte mono (JetBrains Mono, licença OFL) SHALL ser servida localmente a partir de `static/fonts/`, sem chamadas a Google Fonts.
4. THE contraste de texto SHALL atender WCAG AA (4.5:1 para texto normal) nos dois modos.
5. THE CSS customizado SHALL usar classes próprias com prefixo `ide-` e SHALL NOT depender de utilitários Tailwind que não existam no CSS compilado do Hextra.

### Requisito 9: Acessibilidade e semântica

**User Story:** Como leitor com teclado ou leitor de tela, quero conseguir navegar pelo blog sem depender da aparência de IDE.

#### Acceptance Criteria

1. THE páginas SHALL manter o link "Pular para o conteúdo" do Hextra funcional, e todo template sobrescrito SHALL ter `<main id="content">`.
2. THE árvore de projeto SHALL ser um `<nav>` com rótulo acessível, e as abas SHALL ser links de navegação (não `role="tab"`, porque cada aba é uma página).
3. THE números de linha do Code Card SHALL ser ignorados por leitores de tela, e o card SHALL ter um resumo textual equivalente (nome e cargo).
4. WHEN o usuário tiver `prefers-reduced-motion`, THE site SHALL desativar transições e animações.
5. ALL elementos interativos SHALL ter foco visível.

### Requisito 10: Conteúdo e SEO básicos

**User Story:** Como autor, quero criar posts com um comando e ter metadados corretos para compartilhamento.

#### Acceptance Criteria

1. THE arquétipo `archetypes/posts.md` SHALL gerar front matter com `title`, `date`, `description`, `tags`, `draft: true`.
2. THE site SHALL gerar RSS por idioma e sitemap.
3. EACH página SHALL ter `<title>`, meta description, Open Graph e `hreflang` para a tradução (usando o que o Hextra já fornece, sem duplicar).
4. THE projeto SHALL ter pelo menos 2 posts de exemplo em pt-BR e 1 traduzido para en, para validar o layout.

### Requisito 11: Build no CI

> Os gatilhos e as regras de release estão em `docs/gitflow.md`. Os critérios abaixo valem para o job `build`.

**User Story:** Como autor, quero que o CI falhe quando o site não compilar, para não publicar nada quebrado.

#### Acceptance Criteria

1. THE workflow SHALL rodar o build com `working-directory: lks-blog`, já que a config do Hugo não fica na raiz.
2. THE gatilho `pull_request` SHALL ficar no mesmo nível de `push` (antes estava aninhado dentro de `push`).
3. THE checkout SHALL usar `actions/checkout@v4` com `fetch-depth: 0` (antes: `@v2` e `fetcj-depth`), necessário para `enableGitInfo`.
4. THE versão do Hugo no CI SHALL ser fixada (mesma major/minor usada localmente), em vez de `latest`.
5. THE CI SHALL fazer cache dos módulos do Hugo (`HUGO_CACHEDIR`), com chave derivada do `go.sum`.
6. WHEN o build gerar warnings de template ou links quebrados, THE CI SHALL falhar (`--panicOnWarning`).
