# Executar o blog localmente

Este guia mostra como rodar o blog na sua máquina, navegar pelas páginas e conferir o build antes de
abrir um PR. Todos os comandos rodam dentro de `lks-blog/`, onde fica a configuração do Hugo.

## 1. Instalar as ferramentas

| Ferramenta | Versão | Para quê |
|---|---|---|
| [Hugo](https://gohugo.io/installation/) | 0.170.1 (a mesma do CI) | gera o site |
| [Go](https://go.dev/dl/) | 1.25 ou mais nova | o Hugo usa o Go para baixar o tema Hextra (Hugo Modules) |
| [Git](https://git-scm.com/) | qualquer recente | clonar o repositório; o Hugo lê as datas dos commits (`enableGitInfo`) |

No macOS, com Homebrew:

```bash
brew install hugo go git
```

No Linux e no Windows, siga os links da tabela. O CI usa a edição **extended** do Hugo. A edição
padrão também compila este site, porque ele não usa Sass, mas prefira a extended para ficar igual
ao CI.

Confira as versões:

```bash
hugo version    # hugo v0.170.1 ...
go version      # go1.25 ou mais nova
```

## 2. Clonar o repositório

```bash
git clone https://github.com/chrislucas/clks-site.git
cd clks-site/lks-blog
```

Na primeira execução, o Hugo baixa o tema Hextra na versão fixada em `go.sum`. Para isso ele precisa
de internet e do Go instalado. Depois disso o tema fica no cache do Hugo.

## 3. Subir o servidor

Rode o servidor **de dentro de `lks-blog/`**. O `hugo.yaml`, o conteúdo e os templates ficam nessa
pasta. Iniciado na raiz do repositório, o Hugo não encontra o site e toda página dá
"Página não encontrada".

```bash
cd lks-blog        # se ainda não estiver nela
hugo server
```

Para rodar a partir da raiz, indique a pasta do site com `-s`:

```bash
hugo server -s lks-blog
```

Quando aparecer `Web Server is available at http://localhost:1313/`, abra esse endereço no
navegador. O servidor recarrega a página sozinho quando você salva um arquivo. Para parar, use
`Ctrl+C`.

Opções úteis:

| Comando | O que faz |
|---|---|
| `hugo server -D` | mostra também os rascunhos (`draft: true`) |
| `hugo server --port 1314` | usa outra porta, se a 1313 estiver ocupada |
| `hugo server --disableFastRender` | reconstrói o site inteiro a cada mudança (use se algo parecer desatualizado) |
| `hugo server --bind 0.0.0.0 --baseURL http://<ip-do-computador>:1313/` | abre o blog no celular, na mesma rede Wi-Fi |

## 4. Páginas do blog

Com o servidor rodando, estas são as páginas para conferir. O português fica na raiz e o inglês
em `/en/`.

| Página | Português | Inglês |
|---|---|---|
| Home (`Developer.kt`, com o Code Card) | http://localhost:1313/ | http://localhost:1313/en/ |
| Lista de posts (`Journal.md`) | http://localhost:1313/posts/ | http://localhost:1313/en/posts/ |
| Um post | http://localhost:1313/posts/escopo-de-coroutines/ | http://localhost:1313/en/posts/escopo-de-coroutines/ |
| Sobre (`README.md`) | http://localhost:1313/about/ | http://localhost:1313/en/about/ |
| Todos os tópicos | http://localhost:1313/tags/ | http://localhost:1313/en/tags/ |
| Posts de um tópico | http://localhost:1313/tags/kotlin/ | http://localhost:1313/en/tags/kotlin/ |
| RSS | http://localhost:1313/index.xml | http://localhost:1313/en/index.xml |
| Sitemap | http://localhost:1313/sitemap.xml | http://localhost:1313/en/sitemap.xml |

Também vale testar:

- **Modo claro/escuro:** botão de sol/lua na barra superior. O padrão é o escuro.
- **Idioma:** botão de tradução na barra superior. Nas páginas que têm tradução, também aparece o
  link "Read in English" ao lado das abas.
- **Busca:** `Ctrl+K` (ou `⌘K` no Mac), ou a entrada `FindInFiles.kts` na árvore do projeto.
- **Celular:** nas ferramentas de desenvolvedor do navegador, escolha uma largura de 375px. A árvore
  do projeto fica recolhida no botão "Projeto".
- **Rascunhos:** o artigo `criando-um-tema-ide-no-hugo-com-hextra` é um rascunho e só aparece com
  `hugo server -D`.

## 5. Criar um post e vê-lo no navegador

```bash
hugo new posts/meu-post/index.md     # cria com draft: true
hugo server -D
```

Abra http://localhost:1313/posts/meu-post/. Para a versão em inglês, crie
`content/posts/meu-post/index.en.md` com o mesmo `translationKey`. Para publicar, troque
`draft: true` por `draft: false`.

## 6. Conferir o build antes de abrir um PR

PRs para a `develop` e para `epic/*` não rodam CI (ver [gitflow](gitflow.md)). Rode o mesmo build do
CI na sua máquina:

```bash
hugo --gc --minify --panicOnWarning
```

O site gerado fica em `public/`. Para ver exatamente essa versão no navegador, sirva a pasta com
qualquer servidor estático, por exemplo:

```bash
python3 -m http.server 8000 -d public    # http://localhost:8000/
```

Depois, apague o que foi gerado (as duas pastas estão no `.gitignore`, mas ocupam espaço):

```bash
rm -rf public resources
```

## Problemas comuns

| Sintoma | Causa provável | O que fazer |
|---|---|---|
| `localhost:1313` mostra "Página não encontrada" (404) em qualquer endereço | O `hugo server` foi iniciado na raiz do repositório (`clks-site/`), que não tem `hugo.yaml`. O Hugo sobe um site vazio | Pare com `Ctrl+C` e rode `cd lks-blog && hugo server`, ou, da raiz, `hugo server -s lks-blog` |
| Páginas sem o layout IDE ou sem os posts | Você está num branch em que o layout ainda não existe | Rode `git branch --show-current` e mude para o branch que tem o layout |
| Erro ao baixar o módulo `github.com/imfing/hextra` | Go não instalado ou sem internet | Instale o Go (passo 1) e rode de novo com internet |
| Erro de Git ou de `GitInfo` com `--panicOnWarning` | O site está fora de um repositório Git (ex.: pasta copiada) | Rode dentro do clone ou use `hugo --enableGitInfo=false` |
| `port 1313 already in use` | Outro `hugo server` está aberto | Feche o outro ou use `--port 1314` |
| Post novo não aparece | O post é rascunho ou tem data no futuro | Use `hugo server -D`, ou `-F` para posts com data futura |
| Página com estilo antigo | Cache do navegador ou do Fast Render | Recarregue com `Ctrl+Shift+R` ou rode com `--disableFastRender` |
