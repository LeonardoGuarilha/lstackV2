#!/usr/bin/env bash
# Desinstala o LStack do Claude Code e do Codex. No PowerShell ou no cmd, use uninstall.cmd.
#
# Uso:
#   ./uninstall.sh [--project <repo>]... [--purge] [--yes]
#
#   (sem --yes)        só mostra o que seria removido, sem alterar nada
#   --yes              remove de verdade
#   --project <repo>   remove também do projeto (pode repetir)
#   --purge            apaga também o que o LStack gerou em cada projeto: .claude/lstack/ (models.md e
#                      project.md), skills verify-<app>, .lstack/ (andamento e evidências) e os
#                      worktrees dentro dela. Não dá para desfazer o que não está no git.
#   -h, --help         mostra esta ajuda
#
# A instalação de usuário sempre entra na remoção. Para tirar só de um projeto ou só de uma
# ferramenta, use ./install-local.sh [--codex] [--project <repo>] --remove.
# CLAUDE_CONFIG_DIR e CODEX_HOME, se definidos, substituem ~/.claude e ~/.codex.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

fail() { echo "erro: $*" >&2; exit 1; }
usage() { sed -n '/^# Uso:/,/^set /p' "$SRC/uninstall.sh" | sed -e '/^set /d' -e 's/^# \{0,1\}//'; }
exists() { [ -e "$1" ] || [ -L "$1" ]; }
real_dir() { (cd "$1" 2>/dev/null && pwd -P) || true; }

yes=0 purge=0 nprojects=0
projects=()
while [ $# -gt 0 ]; do
  case "$1" in
    --yes) yes=1 ;;
    --purge) purge=1 ;;
    --project)
      [ -n "${2:-}" ] || fail "--project precisa do caminho do repositório"
      [ -d "$2" ] || fail "projeto não encontrado: $2 (no Git Bash, use /c/pasta ou 'C:\\pasta' entre aspas)"
      p="$(cd "$2" && pwd -P)"
      [ "$p" != "$SRC" ] || fail "o projeto é o próprio LStack"
      projects[nprojects]="$p"; nprojects=$((nprojects + 1)); shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "erro: opção desconhecida: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done
[ "$purge" = 0 ] || [ "$nprojects" -gt 0 ] ||
  echo "aviso: --purge só age em projetos; sem --project, não há nada gerado para apagar"

# --- plano: nada é removido até ele estar completo ---------------------------

nplan=0 nworktrees=0 nkept=0
plan=() worktrees=() worktree_repos=() kept=()

planned() {
  local i
  for ((i = 0; i < nplan; i++)); do [ "${plan[i]}" != "$1" ] || return 0; done
  return 1
}
add() {
  if ! exists "$1" || planned "$1"; then return 0; fi
  plan[nplan]="$1"; nplan=$((nplan + 1))
}
keep() { kept[nkept]="$1"; nkept=$((nkept + 1)); }

# Uma pasta que é link para este clone faria a remoção apagar os arquivos dele.
guard() {
  case "$(real_dir "$1")/" in
    "$SRC"/*) fail "$1 é um link para este clone; apague o link e rode de novo. Nada foi alterado" ;;
  esac
}

# setup-lstack presente indica que as skills de mesmo nome são do LStack.
plan_skills() {
  local s
  guard "$1"
  if exists "$1/setup-lstack"; then
    for s in "$SRC"/.claude/skills/*/; do
      s="$(basename "$s")"
      [ "$s" = setup-lstack ] || add "$1/$s"
    done
    # Por último: se a remoção parar no meio, a próxima ainda reconhece a instalação.
    add "$1/setup-lstack"
  fi
}

plan_agents() { # pasta, extensão
  local a
  guard "$1"
  for a in "$SRC"/.claude/agents/lstack-*.md; do add "$1/$(basename "$a" .md).$2"; done
}

plan_config() {
  if cmp -s "$SRC/.codex/config.toml" "$1"; then add "$1"; fi
}

# Skills verify-<app> criadas pelo LStack: têm casos ou gravam evidência em .lstack/.
plan_verify() {
  local v
  for v in "$1"/verify-*; do
    exists "$v" || continue
    if [ -d "$v/cases" ] || grep -qsF '.lstack/' "$v/SKILL.md"; then
      add "$v"
    else
      keep "$v (não parece criada pelo LStack)"
    fi
  done
}

# Instalação antiga: .agents/skills é um link para .claude/skills. No Windows, pode ser uma
# junção ou, sem suporte a link, um arquivo de texto com o destino.
is_legacy_link() {
  local target
  if [ -L "$1" ]; then
    target="$(readlink "$1")"
  elif [ -f "$1" ]; then
    target="$(cat "$1")"
  else
    target=""
  fi
  [ "$target" = "../.claude/skills" ] ||
    { [ -d "$1" ] && [ "$(real_dir "$1")" = "$(real_dir "$2")" ]; }
}

plan_legacy_link() {
  local s
  for s in "$2"/*; do
    if exists "$s" && ! planned "$s"; then
      keep "$1 (link para .claude/skills, que ainda tem outras skills)"
      return 0
    fi
  done
  add "$1"
}

plan_worktrees() {
  local line wt first=1
  while IFS= read -r line; do
    line="${line%$'\r'}"
    case "$line" in "worktree "*) wt="${line#worktree }" ;; *) continue ;; esac
    # O primeiro da lista é o checkout principal.
    if [ "$first" = 1 ]; then first=0; continue; fi
    case "$(real_dir "$wt")" in
      "$1/.lstack/"*)
        worktrees[nworktrees]="$wt"; worktree_repos[nworktrees]="$1"
        nworktrees=$((nworktrees + 1)) ;;
      "$1") ;;
      *) keep "$wt (worktree fora de .lstack/; se for sobra do LStack, use git worktree remove)" ;;
    esac
  done < <(git -C "$1" worktree list --porcelain 2>/dev/null || true)
}

claude_home="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
codex_home="${CODEX_HOME:-$HOME/.codex}"
plan_skills "$claude_home/skills"
plan_agents "$claude_home/agents" md
plan_skills "$HOME/.agents/skills"
plan_agents "$codex_home/agents" toml
plan_config "$codex_home/config.toml"

for ((i = 0; i < nprojects; i++)); do
  p="${projects[i]}"
  for ((j = 0; j < i; j++)); do [ "${projects[j]}" != "$p" ] || continue 2; done

  plan_skills "$p/.claude/skills"
  plan_agents "$p/.claude/agents" md
  if [ "$purge" = 1 ]; then plan_verify "$p/.claude/skills"; fi
  if is_legacy_link "$p/.agents/skills" "$p/.claude/skills"; then
    guard "$p/.agents/skills"
    plan_legacy_link "$p/.agents/skills" "$p/.claude/skills"
  else
    plan_skills "$p/.agents/skills"
    if [ "$purge" = 1 ]; then plan_verify "$p/.agents/skills"; fi
  fi
  plan_agents "$p/.codex/agents" toml
  plan_config "$p/.codex/config.toml"

  if [ "$purge" = 1 ]; then
    guard "$p/.claude"
    plan_worktrees "$p"
    add "$p/.claude/lstack"
    add "$p/.lstack"
  else
    for d in "$p/.claude/lstack" "$p/.lstack"; do
      if exists "$d"; then keep "$d (gerado pelo LStack; --purge apaga)"; fi
    done
  fi
done

# --- mostrar e remover -------------------------------------------------------

if [ "$nkept" -gt 0 ]; then
  echo "fica:"
  printf '  %s\n' "${kept[@]}"
fi
if [ $((nplan + nworktrees)) = 0 ]; then
  echo "nada do LStack para remover"
  exit 0
fi

if [ "$yes" = 1 ]; then echo "removendo:"; else echo "seria removido:"; fi
for ((i = 0; i < nworktrees; i++)); do echo "  ${worktrees[i]} (worktree)"; done
for ((i = 0; i < nplan; i++)); do echo "  ${plan[i]}"; done

if [ "$yes" = 0 ]; then
  echo
  [ "$purge" = 0 ] || echo "atenção: com --purge, o que não está no git se perde."
  echo "nada foi alterado. Para remover, rode o mesmo comando com --yes."
  exit 0
fi

errors=0
for ((i = 0; i < nworktrees; i++)); do
  # --force duas vezes remove também worktree travado ou com mudança sem commit.
  git -C "${worktree_repos[i]}" worktree remove --force --force "${worktrees[i]}" || errors=$((errors + 1))
done
for ((i = 0; i < nplan; i++)); do
  rm -rf "${plan[i]}" || errors=$((errors + 1))
done
for ((i = 0; i < nprojects; i++)); do
  p="${projects[i]}"
  for d in .claude/skills .claude/agents .claude .agents/skills .agents .codex/agents .codex; do
    # Só pastas que ficaram vazias.
    [ -L "$p/$d" ] || rmdir "$p/$d" 2>/dev/null || true
  done
done

[ "$errors" = 0 ] || fail "$errors item(ns) não puderam ser removidos; veja as mensagens acima e rode de novo"
echo "pronto."
