#!/usr/bin/env bash
# Atualiza o LStack onde ele já está instalado. No PowerShell ou no cmd, use update.cmd.
#
# Uso:
#   ./update.sh [--project <repo>]... [--no-pull] [--force]
#
#   (sem --project)    atualiza a instalação de usuário e os projetos listados em projetos.txt
#   --project <repo>   atualiza só este projeto (pode repetir)
#   --no-pull          não roda git pull antes; usa o clone como está
#   --force            atualiza mesmo com mudança sem commit nos arquivos do LStack no projeto
#   -h, --help         mostra esta ajuda
#
# Em cada destino, atualiza só a ferramenta já instalada (Claude Code, Codex ou as duas) e remove
# as skills e os agentes que saíram do LStack. Não faz commit.
# projetos.txt fica nesta pasta, fora do git: um caminho por linha; # começa um comentário.
# CLAUDE_CONFIG_DIR e CODEX_HOME, se definidos, substituem ~/.claude e ~/.codex.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

fail() { echo "erro: $*" >&2; exit 1; }
usage() { sed -n '/^# Uso:/,/^set /p' "$SRC/update.sh" | sed -e '/^set /d' -e 's/^# \{0,1\}//'; }
exists() { [ -e "$1" ] || [ -L "$1" ]; }

# Nomes que já existiram em $1 (pasta do LStack) e não existem mais.
retired() {
  git -C "$SRC" log --format= --name-only --no-renames -- "$1" |
    sed -n "s|^$1/\([^/]*\).*|\1|p" | sort -u |
    while IFS= read -r n; do exists "$SRC/$1/$n" || echo "$n"; done
}

# Verdadeiro se todo arquivo da pasta $2 é igual a alguma versão que a skill $1 já teve no LStack.
# Sem isso, uma skill do usuário com o nome de uma que saiu seria apagada.
is_ours() {
  local blobs f path hash
  if [ -L "$2" ]; then
    case "$(readlink "$2")" in "$SRC"/*) return 0 ;; *) return 1 ;; esac
  fi
  [ -f "$2/SKILL.md" ] || return 1
  blobs="$(git -C "$SRC" log --format= --raw --no-abbrev --no-renames -- ".claude/skills/$1" | awk '{ print $4 }')"
  while IFS= read -r f; do
    path=".claude/skills/$1/${f#"$2"/}"
    hash="$(git -C "$SRC" hash-object --stdin --path="$path" < "$f")" || return 1
    case "$blobs" in *"$hash"*) ;; *) return 1 ;; esac
  done < <(find "$2" ! -type d ! -name .DS_Store)
}

prune() { # pasta de skills, pasta de agentes, extensão dos agentes
  local s a
  for s in $retired_skills; do
    exists "$1/$s" || continue
    if is_ours "$s" "$1/$s"; then
      rm -rf "${1:?}/$s"
      echo "  removida: $1/$s (saiu do LStack)"
    else
      echo "  mantida: $1/$s (o LStack não tem mais esta skill, mas a sua é diferente; apague se não usar)"
    fi
  done
  for a in $retired_agents; do
    case "$a" in lstack-*.md) a="${a%.md}.$3" ;; *) continue ;; esac
    if exists "$2/$a"; then
      rm -f "$2/$a"
      echo "  removido: $2/$a (saiu do LStack)"
    fi
  done
}

install() { # nome da ferramenta, argumentos do install-local.sh
  local name="$1" out; shift
  if ! out="$("$BASH" "$SRC/install-local.sh" "$@")"; then return 1; fi
  echo "  $name: atualizado"
  # Só o que pede ação; o resto da saída é da primeira instalação.
  printf '%s\n' "$out" | sed -n -e '/^falta em /s/^/  /p' -e '/^aviso: /s/^/  /p'
}

# Mudança sem commit nos arquivos que a atualização troca: seria perdida.
pending() {
  local s paths
  paths=(".claude/agents/lstack-*" ".codex/agents/lstack-*")
  for s in "$SRC"/.claude/skills/*/; do
    s="$(basename "$s")"
    paths+=(".claude/skills/$s" ".agents/skills/$s")
  done
  for s in $retired_skills; do paths+=(".claude/skills/$s" ".agents/skills/$s"); done
  git -C "$1" status --short -- "${paths[@]}" 2>/dev/null || true
}

update_target() { # projeto, ou vazio para o usuário
  local p="$1" claude codex agents changes found=0
  if [ -n "$p" ]; then
    echo "$p"
    if [ ! -d "$p" ]; then echo "  erro: pasta não encontrada" >&2; return 1; fi
    p="$(cd "$p" && pwd -P)"
    claude="$p/.claude" codex="$p/.codex" agents="$p/.agents"
    set -- --project "$p"
  else
    echo "usuário"
    claude="${CLAUDE_CONFIG_DIR:-$HOME/.claude}" codex="${CODEX_HOME:-$HOME/.codex}" agents="$HOME/.agents"
    set --
  fi

  if [ -n "$p" ] && [ "$force" = 0 ]; then
    changes="$(pending "$p")"
    if [ -n "$changes" ]; then
      echo "  erro: há mudança sem commit nos arquivos do LStack; faça commit ou use --force:" >&2
      printf '%s\n' "$changes" | sed 's/^/    /' >&2
      return 1
    fi
  fi

  if exists "$claude/skills/setup-lstack"; then
    found=1
    install "Claude Code" "$@" || return 1
    prune "$claude/skills" "$claude/agents" md
  fi
  if exists "$agents/skills/setup-lstack"; then
    found=1
    install "Codex" --codex "$@" || return 1
    prune "$agents/skills" "$codex/agents" toml
  fi

  if [ "$found" = 0 ]; then
    if [ -z "$p" ]; then echo "  não instalado"; return 0; fi
    echo "  erro: o LStack não está instalado aqui; use ./install-local.sh --project" >&2
    return 1
  fi
  if [ -n "$p" ] && git -C "$p" rev-parse --git-dir >/dev/null 2>&1; then
    changes="$(pending "$p")"
    if [ -n "$changes" ]; then
      echo "  mudou (revise com git diff e faça commit):"
      printf '%s\n' "$changes" | sed 's/^/    /'
    else
      echo "  nenhuma diferença"
    fi
  fi
}

main() {
  local pull=1 nprojects=0 errors=0 line i before
  local projects=() args=("$@")
  force=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --no-pull) pull=0 ;;
      --force) force=1 ;;
      --project)
        [ -n "${2:-}" ] || fail "--project precisa do caminho do repositório"
        projects[nprojects]="$2"; nprojects=$((nprojects + 1)); shift ;;
      -h|--help) usage; exit 0 ;;
      *) echo "erro: opção desconhecida: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
  done

  if [ "$pull" = 1 ]; then
    before="$(git -C "$SRC" rev-parse HEAD)"
    git -C "$SRC" pull --ff-only || fail "git pull falhou; resolva ou use --no-pull. Nada foi atualizado"
    if [ "$before" != "$(git -C "$SRC" rev-parse HEAD)" ]; then
      # O pull pode ter trocado este script: continua na versão nova.
      exec "$BASH" "$SRC/update.sh" --no-pull ${args[@]+"${args[@]}"}
    fi
  fi
  echo "LStack: $(git -C "$SRC" log -1 --format='%h %s') ($(git -C "$SRC" rev-parse --abbrev-ref HEAD))"

  retired_skills="$(retired .claude/skills)"
  retired_agents="$(retired .claude/agents)"

  if [ "$nprojects" = 0 ]; then
    update_target "" || errors=$((errors + 1))
    if [ -f "$SRC/projetos.txt" ]; then
      while IFS= read -r line || [ -n "$line" ]; do
        line="$(printf '%s' "$line" | sed -e 's/[[:space:]]*$//' -e 's/^[[:space:]]*//')"
        case "$line" in
          ''|'#'*) continue ;;
          '~/'*) line="$HOME/${line#??}" ;;
        esac
        projects[nprojects]="$line"; nprojects=$((nprojects + 1))
      done < "$SRC/projetos.txt"
    else
      echo "sem projetos.txt: nenhum projeto atualizado (crie o arquivo ou use --project)"
    fi
  fi
  for ((i = 0; i < nprojects; i++)); do
    update_target "${projects[i]}" || errors=$((errors + 1))
  done

  [ "$errors" = 0 ] || fail "$errors destino(s) não foram atualizados; veja as mensagens acima"
  echo "pronto. Reinicie as sessões abertas do Claude Code e do Codex."
}

main "$@"
exit
