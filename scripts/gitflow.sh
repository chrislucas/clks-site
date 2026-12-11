#!/usr/bin/env bash
# Inicia releases e hotfixes do gitflow do site (ver docs/gitflow.md).
#
#   scripts/gitflow.sh release <major|minor|patch>   # develop -> release/X.Y.Z -> PR para main
#   scripts/gitflow.sh hotfix                        # main -> hotfix/X.Y.Z (patch) -> PR draft para main
#   scripts/gitflow.sh version                       # mostra a versão atual de develop e main
#
# DRY_RUN=1 cria o branch e o commit localmente, sem push e sem PR.
# Roda localmente: não gasta minutos de CI.
set -euo pipefail

CONFIG="lks-blog/hugo.yaml"
MARKER="x-release-version"
VERSION_RE='[0-9]+\.[0-9]+\.[0-9]+'

die() { echo "erro: $*" >&2; exit 1; }

usage() {
  sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
}

# Lê a versão marcada com "# x-release-version" de um arquivo (stdin)
read_version() {
  sed -nE "s/^[[:space:]]*version:[[:space:]]*\"?($VERSION_RE)\"?[[:space:]]*#[[:space:]]*$MARKER.*/\1/p"
}

version_at() {
  git show "$1:$CONFIG" 2>/dev/null | read_version
}

set_version() {
  local new="$1"
  # -i.bak funciona no sed do macOS e no GNU sed
  sed -i.bak -E "s/^([[:space:]]*version:[[:space:]]*)\"?$VERSION_RE\"?([[:space:]]*#[[:space:]]*$MARKER)/\1$new\2/" "$CONFIG"
  rm -f "$CONFIG.bak"
  [ "$(read_version < "$CONFIG")" = "$new" ] || die "não consegui gravar a versão $new em $CONFIG"
}

bump() {
  local major minor patch
  IFS=. read -r major minor patch <<< "$1"
  case "$2" in
    major) echo "$((major + 1)).0.0" ;;
    minor) echo "$major.$((minor + 1)).0" ;;
    patch) echo "$major.$minor.$((patch + 1))" ;;
    *) usage ;;
  esac
}

require_clean_tree() {
  if ! git diff --quiet || ! git diff --cached --quiet; then
    die "há mudanças não commitadas; faça commit ou stash antes"
  fi
}

require_gh() {
  [ -n "${DRY_RUN:-}" ] && return
  command -v gh >/dev/null || die "GitHub CLI (gh) não encontrado"
}

# start_branch <tipo> <base> <bump>
start_branch() {
  local kind="$1" base="$2" level="$3"
  require_clean_tree
  require_gh
  git fetch --quiet --tags origin

  local current new branch
  current=$(version_at "origin/$base")
  [ -n "$current" ] || die "origin/$base não tem a linha 'version: X.Y.Z # $MARKER' em $CONFIG"
  new=$(bump "$current" "$level")
  branch="$kind/$new"

  git rev-parse -q --verify "refs/tags/v$new" >/dev/null && die "a tag v$new já existe"
  git ls-remote --exit-code --heads origin "$branch" >/dev/null && die "o branch $branch já existe no remoto"

  echo "→ $base: v$current  →  $branch"
  git switch --no-track -c "$branch" "origin/$base"
  set_version "$new"
  git commit --quiet -m "release: v$new" -- "$CONFIG"

  if [ -n "${DRY_RUN:-}" ]; then
    echo "DRY_RUN: branch $branch criado localmente, sem push e sem PR."
    return
  fi

  git push --quiet -u origin "$branch"

  if [ "$kind" = "release" ]; then
    gh pr create --base main --head "$branch" \
      --title "release: v$new" \
      --body "Release v$new a partir da develop.

- Correções de última hora podem ser commitadas direto neste branch.
- **Merge com _Create a merge commit_** (nunca squash).
- Depois do merge, a Action \`Release\` cria a tag v$new e abre o PR de volta para a develop."
  else
    gh pr create --draft --base main --head "$branch" \
      --title "hotfix: v$new" \
      --body "Hotfix v$new a partir da main.

- Commite a correção neste branch e marque o PR como *Ready for review* (só então a CI roda).
- **Merge com _Create a merge commit_** (nunca squash).
- Depois do merge, a Action \`Release\` cria a tag v$new e abre o PR de volta para a develop."
  fi
}

cmd_version() {
  git fetch --quiet --tags origin
  local b v
  for b in develop main; do
    v=$(version_at "origin/$b" || true)
    printf '%-8s %s\n' "$b" "${v:-(sem versão)}"
  done
  printf '%-8s %s\n' "tag" "$(git tag --list 'v[0-9]*' --sort=-v:refname | head -n1)"
}

cd "$(git rev-parse --show-toplevel)"

case "${1:-}" in
  release)
    [ $# -eq 2 ] && [[ "$2" =~ ^(major|minor|patch)$ ]] || usage
    start_branch release develop "$2"
    ;;
  hotfix)  [ $# -eq 1 ] || usage; start_branch hotfix main patch ;;
  version) cmd_version ;;
  *) usage ;;
esac
