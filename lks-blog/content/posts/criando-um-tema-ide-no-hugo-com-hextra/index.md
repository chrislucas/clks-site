---
title: "Criando um tema para o Hugo: um layout de IDE em cima do Hextra"
description: "Como transformar o Hextra num tema com cara de editor de código, sem fazer fork: Hugo Modules, ordem de templates, hooks, CSS próprio e CI."
date: 2026-12-02
tags: [hugo, hextra, css, github-actions]
draft: true
translationKey: criando-um-tema-ide-hugo-hextra
---

Este blog nasceu com uma ideia visual: em vez de parecer um blog, ele parece uma IDE aberta. Tem
árvore de projeto na lateral, abas de arquivo e um card de código Kotlin com syntax highlighting na
home. A inspiração veio do [ardakazanci.com](https://ardakazanci.com/), que usa a moldura de editor
em todas as páginas.

Neste primeiro post eu mostro a base desse tema. Os posts seguintes da série tratam da lista de
posts, da página de post e do suporte a dois idiomas.

> **Versões usadas:** Hugo v0.170.1 extended, Go 1.25 e Hextra v0.13.0. O Hextra muda a estrutura
> de templates entre versões, então confira os caminhos na versão que você instalar (seção 3).

## 1. Criar um tema do zero ou estender um existente?

O Hugo oferece dois caminhos:

| Caminho | Quando faz sentido |
|---|---|
| `hugo new theme meu-tema` | Quando você quer controle total e aceita reimplementar busca, SEO, dark mode, RSS, i18n etc. |
| **Camada sobre um tema existente** | Quando o tema já resolve o "encanamento" e você quer mudar só a aparência e algumas páginas. |

Eu escolhi o segundo. O [Hextra](https://github.com/imfing/hextra) já entrega busca, modo
claro/escuro, multilíngue, Open Graph e sitemap. O que eu quero mudar é a casca.

Isso funciona por causa de uma regra do Hugo: **os arquivos do projeto têm prioridade sobre os do
tema**. Se o tema tem `layouts/home.html` e eu crio `layouts/home.html` no meu projeto, vale o meu.
Isso vale também para `assets/`, `i18n/`, `data/` e `static/`. Não é preciso fork nem cópia do tema
inteiro, só sobrescrever o que muda.

## 2. Instalando o Hextra como Hugo Module

Hugo Modules usam o sistema de módulos do Go. Por isso o Go precisa estar instalado, mesmo que você
nunca escreva uma linha de Go. A vantagem é que o tema fica versionado no `go.mod`, e atualizar vira
um comando só.

Dentro da pasta do site:

```bash
hugo mod init github.com/<seu-usuario>/<seu-repo>
```

Depois, declare o tema no `hugo.yaml`:

```yaml {filename="hugo.yaml"}
module:
  imports:
    - path: github.com/imfing/hextra
```

E baixe a versão mais recente:

```bash
hugo mod get github.com/imfing/hextra@latest
```

Isso gera um `go.mod` com a versão fixada (aqui, `v0.13.0`) e um `go.sum`. **Os dois vão para o
Git.** Para atualizar o tema no futuro:

```bash
hugo mod get -u
```

Comparando com a outra opção comum, o git submodule em `themes/hextra`: ele dispensa o Go, mas
atualizar exige entrar no submodule, e o CI precisa de `submodules: true` no checkout. Com módulo,
a versão do tema aparece num diff de uma linha.

## 3. Leia o tema antes de sobrescrever

Antes de mexer em qualquer template, eu quis ver exatamente o que o Hextra tem. O comando abaixo
copia todos os módulos para uma pasta `_vendor/` local:

```bash
hugo mod vendor
find _vendor/github.com/imfing/hextra/layouts -type f | sort
rm -rf _vendor   # depois de ler, apague: com _vendor presente, o Hugo usa essa cópia
```

Na v0.13.0, estes são os arquivos que interessam:

```text
layouts/
├── baseof.html          # esqueleto de todas as páginas
├── home.html            # home
├── blog/list.html       # lista de posts (type: blog)
├── blog/single.html     # página de post
├── term.html            # /tags/<tag>/
└── _partials/
    ├── custom/head-end.html      # hooks vazios, feitos para você sobrescrever
    ├── custom/footer.html
    ├── custom/page-begin.html
    ├── custom/page-end.html
    ├── custom/content-begin.html
    └── custom/content-end.html
```

Repare em `_partials/` com underscore: o Hextra já usa o sistema de templates novo do Hugo
(v0.146+). Em tutoriais antigos você vai ver `layouts/partials/`.

O `baseof.html` resume a página inteira:

```go-html-template {filename="baseof.html (Hextra, resumido)"}
<body>
  <a href="#content" class="hx:sr-only ...">Skip to content</a>
  {{- partial "navbar.html" . -}}
  {{- block "main" . }}{{ end -}}
  {{ partial "footer.html" . }}
  {{ partial "scripts.html" . }}
</body>
```

Duas lições saíram daqui:

1. **Toda página define o bloco `main`.** Meus overrides fazem o mesmo e mantêm navbar, busca,
   footer e scripts do tema.
2. **O link "Pular para o conteúdo" aponta para `#content`.** Se eu sobrescrever a home e esquecer
   de colocar `id="content"` no meu `<main>`, quebro a acessibilidade sem perceber.

## 4. Os pontos de extensão que o Hextra oferece

### CSS: `assets/css/custom.css`

O `head.html` do Hextra concatena três arquivos: as variáveis, o CSS compilado do tema e o
`custom.css`. O `custom.css` do tema é vazio. Ao criar `assets/css/custom.css` no projeto, o meu
arquivo entra no lugar dele, **por último**, e pode sobrescrever qualquer estilo.

### Cuidado com o Tailwind

O CSS do Hextra é gerado com Tailwind e com um prefixo próprio: `hx:`, como em `hx:flex` ou
`hx:dark:text-slate-100`. O arquivo compilado só contém as classes que o próprio tema usa.
Então isto **não funciona** num template seu:

```html
<div class="hx:grid hx:grid-cols-[240px_1fr]">  <!-- essa classe não existe no CSS compilado -->
```

Por isso eu escrevo CSS puro com um prefixo meu, `.ide-`, e nunca dependo de utilitários do tema.

### Modo claro/escuro

O script do Hextra coloca a classe `light` ou `dark` no `<html>`. O padrão vem de
`params.theme.default` e pode ser `light`, `dark` ou `system`. Então basta definir as cores como
variáveis CSS e trocar o conjunto conforme a classe:

```css {filename="assets/css/custom.css"}
:root {
  --ide-bg: #ffffff; --ide-panel: #f7f8fa; --ide-border: #ebecf0;
  --ide-fg: #1e1f22; --ide-muted: #6c707e;
  --syn-keyword: #0033b3; --syn-string: #067d17; --syn-comment: #8c8c8c;
  --syn-annotation: #9e880d; --syn-function: #00627a;
}
html.dark {
  --ide-bg: #1e1f22; --ide-panel: #2b2d30; --ide-border: #393b40;
  --ide-fg: #dfe1e5; --ide-muted: #868a91;
  --syn-keyword: #cf8e6d; --syn-string: #6aab73; --syn-comment: #7a7e85;
  --syn-annotation: #b3ae60; --syn-function: #56a8f5;
}
```

```yaml {filename="hugo.yaml"}
params:
  theme:
    default: dark
```

## 5. Primeiro override: o card de código na home

O card da home é um trecho de Kotlin que descreve o autor. Eu não queria digitar esse código no
template, porque cada mudança de cargo ou de tópico viraria uma edição de HTML. Então os dados
ficam num YAML:

```yaml {filename="data/profile.yaml"}
package: com.seunome
name: Seu Nome
role: Engenheiro de Software
platform: Android
language: Kotlin
focus: [Clarity, Reliability, Maintainability]
topics: [Compose, Coroutines]
```

Um partial monta a string Kotlin e entrega para o Chroma, o highlighter embutido no Hugo. Tudo
acontece no build, sem nenhum JavaScript no navegador:

```go-html-template {filename="layouts/_partials/ide/code-card.html"}
{{- $p := hugo.Data.profile -}}
{{- $focus := slice -}}
{{- range $p.focus }}{{ $focus = $focus | append (printf "            Architecture.%s," .) }}{{ end -}}
{{- $topics := slice -}}
{{- range $p.topics }}{{ $topics = $topics | append (printf "%q" .) }}{{ end -}}
{{- $src := printf `package %s

import engineering.Architecture
import kotlin.time.Lifetime

@Composable
fun Developer() {
    val name = %q
    val role = %q

    Engineering(
        platform = %q,
        language = %q,
        focus = listOf(
%s
        ),
    )

    Journal(
        topics = listOf(%s),
        learning = Lifetime.ONGOING,
    )
}` $p.package $p.name $p.role $p.platform $p.language (delimit $focus "\n") (delimit $topics ", ") -}}
<figure class="ide-card">
  <figcaption class="ide-card__header">Developer.kt · {{ $p.language }}</figcaption>
  <p class="ide-sr-only">{{ $p.name }}, {{ $p.role }}</p>
  {{ transform.Highlight $src "kotlin" "lineNos=table,noClasses=false" }}
</figure>
```

Alguns detalhes:

- **Strings com crase** (`` `...` ``) podem ocupar várias linhas em Go templates. É assim que o
  código Kotlin fica legível dentro do template.
- **`%q`** coloca aspas e escapa o valor. Se o nome tiver aspas, o Kotlin gerado continua válido.
- **`hugo.Data` em vez de `site.Data`.** O `site.Data` foi descontinuado no Hugo v0.156.0. Se você
  usa `--panicOnWarning` no CI (seção 7), um aviso de descontinuação pode derrubar o build.
- **`noClasses=false`** faz o Chroma gerar classes (`.k`, `.s`, `.nd`…) em vez de cores inline. As
  cores ficam no meu CSS e respondem ao modo escuro.
- **`ide-sr-only`** dá aos leitores de tela um resumo em texto. A tabela com números de linha não
  faz sentido lida em voz alta.

A home sobrescrita define o bloco `main` e não esquece o `id="content"`:

```go-html-template {filename="layouts/home.html"}
{{ define "main" }}
  <div class="ide-page">
    <main id="content" class="ide-editor">
      {{ partial "ide/code-card.html" . }}
      <div class="content">{{ .Content }}</div>
    </main>
  </div>
{{ end }}
```

Falta ligar as classes do Chroma às variáveis de cor:

```css {filename="assets/css/custom.css (continuação)"}
.ide-page { max-width: var(--hextra-max-page-width); margin: 0 auto; padding: 1.5rem; }

.ide-card {
  background: var(--ide-bg); color: var(--ide-fg);
  border: 1px solid var(--ide-border); border-radius: 8px;
  overflow-x: auto;                       /* código longo rola, não quebra */
  font-family: "JetBrains Mono", ui-monospace, monospace;
}
.ide-card__header {
  background: var(--ide-panel); color: var(--ide-muted);
  padding: .5rem 1rem; font-size: .8rem; border-bottom: 1px solid var(--ide-border);
}
.ide-card .chroma { background: transparent; color: var(--ide-fg); }
.ide-card .chroma .lnt { color: var(--ide-muted); }               /* números de linha */
.ide-card .chroma .k  { color: var(--syn-keyword); }              /* package, fun, val */
.ide-card .chroma .s2 { color: var(--syn-string); }
.ide-card .chroma .nd { color: var(--syn-annotation); }           /* @Composable */
.ide-card .chroma .nf { color: var(--syn-function); }             /* Developer */

.ide-sr-only {
  position: absolute; width: 1px; height: 1px;
  overflow: hidden; clip: rect(0 0 0 0); white-space: nowrap;
}
```

Para descobrir quais classes o Chroma gera para cada linguagem, rode `hugo` e procure no HTML de
`public/index.html`. Para Kotlin aparecem `k` (palavras-chave), `nd` (anotações), `nf` (nome de
função) e `s2` (strings), entre outras.

Depois de `hugo server`, a home mostra:

```kotlin {filename="Developer.kt (renderizado)"}
package com.seunome

import engineering.Architecture
import kotlin.time.Lifetime

@Composable
fun Developer() {
    val name = "Seu Nome"
    val role = "Engenheiro de Software"
    ...
}
```

Mudou de cargo? Edite uma linha no YAML.

## 6. Por que não sobrescrevi o `baseof.html`

Seria o jeito mais rápido de fazer a tela inteira parecer uma IDE. O custo é alto: o `baseof` é o
arquivo que mais muda entre versões do Hextra. Ele carrega busca, scripts, banner e footer, e cada
atualização do tema viraria um merge manual.

Por isso a moldura da IDE (sidebar, abas, barra de status) fica **dentro** do `<main>`, num partial
próprio. Navbar, busca, troca de tema e troca de idioma continuam sendo do Hextra. É a regra que
vale para qualquer tema estendido: **sobrescreva as folhas, não a raiz**.

## 7. CI: garantir que o tema não quebra

Um tema montado em cima de outro pode quebrar em silêncio quando o tema base atualiza: um partial
muda de nome, um parâmetro some. O CI precisa pegar isso. A base do workflow deste blog (a versão
final também tem uma checagem de release, assunto de um post sobre o gitflow do site):

```yaml {filename=".github/workflows/ci.yml"}
name: CI - Validação do Blog

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-latest
    env:
      HUGO_VERSION: '0.170.1'
      HUGO_CACHEDIR: ${{ github.workspace }}/.hugo_cache
    defaults:
      run:
        working-directory: lks-blog
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - uses: actions/setup-go@v5
        with:
          go-version: '1.25'
          cache: false
      - uses: peaceiris/actions-hugo@v3
        with:
          hugo-version: ${{ env.HUGO_VERSION }}
          extended: true
      - uses: actions/cache@v4
        with:
          path: ${{ env.HUGO_CACHEDIR }}
          key: hugo-${{ runner.os }}-${{ hashFiles('lks-blog/go.sum') }}
          restore-keys: |
            hugo-${{ runner.os }}-
      - run: hugo --gc --minify --panicOnWarning
```

Cada linha tem um motivo, e várias vieram de erros que eu cometi na primeira versão:

- **`pull_request` no mesmo nível de `push`.** Na primeira versão ele estava indentado dentro de
  `push`. Para o YAML está tudo certo, mas para o GitHub Actions `pull_request` não é uma chave
  válida dentro de `push`, então o gatilho de PR não funcionava.
- **`actions/checkout@v4`.** Eu usava a `v2`, que roda num runtime de Node que o GitHub já desativou.
- **`working-directory: lks-blog`.** O site não fica na raiz do repositório. Sem isso, o `hugo`
  roda numa pasta sem `hugo.yaml`.
- **`fetch-depth: 0`.** Eu tinha escrito `fetcj-depth`. O Actions não falha com isso: só registra
  um aviso de "Unexpected input", que ninguém lê, e faz o checkout raso. O histórico completo é
  necessário para `enableGitInfo` (data da última modificação).
- **Versão do Hugo fixada.** Com `latest`, uma versão nova do Hugo pode quebrar o build num dia
  qualquer sem nenhum commit seu.
- **`setup-go` com `cache: false` + `actions/cache` no `HUGO_CACHEDIR`.** O Hugo baixa os módulos
  para o diretório de cache dele, não para o cache do Go. Então o cache que importa é o do Hugo,
  com chave no `go.sum`: quando a versão do tema muda, o cache muda junto.
- **`--panicOnWarning`.** Um template ausente ou uma API descontinuada vira erro, não um aviso
  perdido no log.

Uma dica: o [actionlint](https://github.com/rhysd/actionlint) roda localmente
(`brew install actionlint && actionlint`). Rodando contra a minha primeira versão, ele apontou o
`pull_request` fora do lugar e o `checkout@v2` antigo. O `fetcj-depth`, porém, passou: ferramenta
não substitui reler os nomes das chaves.

## Resumo

1. **Estenda, não faça fork:** os arquivos do projeto sobrescrevem os do tema, arquivo por arquivo.
2. **Instale o tema como Hugo Module:** a versão fica no `go.mod`, e atualizar é `hugo mod get -u`.
3. **Leia o tema antes:** `hugo mod vendor` mostra os templates, os hooks e as armadilhas, como o
   `id="content"`.
4. **Use CSS próprio com prefixo:** o Tailwind compilado do tema não tem as classes que você inventar.
5. **Use variáveis CSS presas a `html.dark`:** o modo escuro vem de graça.
6. **Gere conteúdo a partir de dados:** `data/*.yaml` + `transform.Highlight` em vez de HTML fixo.
7. **Deixe o CI rígido:** versão fixada e `--panicOnWarning`.

No próximo post: a moldura completa da IDE, com árvore de projeto gerada a partir dos posts, abas
e barra de status, e como ela se comporta no celular.
