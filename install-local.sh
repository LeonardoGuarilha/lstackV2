#!/usr/bin/env bash
# Instala o LStack a partir deste clone. No PowerShell ou no cmd, use install-local.cmd.
#
# Uso:
#   ./install-local.sh [--codex] [--project <repo>] [--remove]
#
#   (sem opções)             Claude Code, usuário: symlinks em ~/.claude/skills e ~/.claude/agents
#   --project <repo>         Claude Code, projeto: cópia em <repo>/.claude/skills e <repo>/.claude/agents
#   --codex                  Codex, usuário: symlinks em ~/.agents/skills e agentes TOML gerados em ~/.codex/agents
#   --codex --project <repo> Codex, projeto: cópia em <repo>/.agents/skills e agentes TOML em <repo>/.codex/agents
#   --remove                 desfaz a instalação do alvo escolhido
#   -h, --help               mostra esta ajuda
#
# Rodar de novo atualiza. Se o Windows não permitir symlink, a instalação de usuário vira cópia.
# CLAUDE_CONFIG_DIR e CODEX_HOME, se definidos, substituem ~/.claude e ~/.codex.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

fail() { echo "erro: $*" >&2; exit 1; }
usage() { sed -n '/^# Uso:/,/^set /p' "$SRC/install-local.sh" | sed -e '/^set /d' -e 's/^# \{0,1\}//'; }

codex=0 remove=0 project=""
while [ $# -gt 0 ]; do
  case "$1" in
    --codex) codex=1 ;;
    --remove) remove=1 ;;
    --project)
      [ -n "${2:-}" ] || fail "--project precisa do caminho do repositório"
      project="$2"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "erro: opção desconhecida: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if [ -n "$project" ]; then
  [ -d "$project" ] || fail "projeto não encontrado: $project (no Git Bash, use /c/pasta ou 'C:\\pasta' entre aspas)"
  project="$(cd "$project" && pwd -P)"
  [ "$project" != "$SRC" ] || fail "o destino é o próprio LStack; aqui os comandos já funcionam"
  mode=copy claude_home="$project/.claude" codex_home="$project/.codex" agents_home="$project/.agents"
else
  mode=link
  claude_home="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
  codex_home="${CODEX_HOME:-$HOME/.codex}"
  agents_home="$HOME/.agents"
fi

if [ "$codex" = 1 ]; then
  skills_dir="$agents_home/skills" agents_dir="$codex_home/agents"
else
  skills_dir="$claude_home/skills" agents_dir="$claude_home/agents"
fi

exists() { [ -e "$1" ] || [ -L "$1" ]; }
real_dir() { (cd "$1" 2>/dev/null && pwd -P) || true; }

for d in "$skills_dir" "$agents_dir"; do
  if exists "$d" && [ ! -d "$d" ]; then
    fail "$d existe e não é uma pasta. Se for um link que o git baixou como texto, apague-o e rode de novo"
  fi
  # Sem isto, instalar ou remover apagaria os arquivos deste clone.
  case "$(real_dir "$d")/" in
    "$SRC"/*) fail "$d é um link para este clone; apague o link e rode de novo" ;;
  esac
done

# setup-lstack é a primeira a entrar e a última a sair: a presença dela diz que
# as skills de mesmo nome no destino são do LStack e podem ser trocadas.
skills="setup-lstack"
for s in "$SRC"/.claude/skills/*/; do
  s="$(basename "$s")"
  [ "$s" = setup-lstack ] || skills="$skills $s"
done
installed=0
if exists "$skills_dir/setup-lstack"; then installed=1; fi

# --- remover -----------------------------------------------------------------

if [ "$remove" = 1 ]; then
  if [ "$codex" = 1 ] && [ -n "$project" ] && [ -d "$skills_dir" ] &&
     [ "$(real_dir "$skills_dir")" = "$(real_dir "$claude_home/skills")" ]; then
    # Instalação antiga: .agents/skills é um link para as skills do Claude Code, que ficam.
    rm "$skills_dir"
    echo "removido o link $skills_dir"
  elif [ "$installed" = 1 ]; then
    for s in ${skills#setup-lstack } setup-lstack; do rm -rf "${skills_dir:?}/$s"; done
    echo "skills removidas de $skills_dir"
  else
    echo "nenhuma skill do LStack em $skills_dir"
  fi
  for a in "$SRC"/.claude/agents/lstack-*.md; do
    a="$(basename "$a" .md)"
    if [ "$codex" = 1 ]; then rm -f "$agents_dir/$a.toml"; else rm -f "$agents_dir/$a.md"; fi
  done
  echo "agentes removidos de $agents_dir"
  if [ "$codex" = 1 ] && cmp -s "$SRC/.codex/config.toml" "$codex_home/config.toml"; then
    rm "$codex_home/config.toml"
    echo "removido $codex_home/config.toml"
  fi
  if [ -n "$project" ]; then
    for d in "$skills_dir" "$agents_dir" "$(dirname "$skills_dir")" "$(dirname "$agents_dir")"; do
      rmdir "$d" 2>/dev/null || true
    done
  fi
  exit 0
fi

# --- instalar ----------------------------------------------------------------

if [ "$installed" = 0 ]; then
  conflicts=""
  for s in $skills; do
    if exists "$skills_dir/$s"; then conflicts="$conflicts $s"; fi
  done
  [ -z "$conflicts" ] || fail "já existem em $skills_dir skills com o mesmo nome:$conflicts. Renomeie-as e rode de novo; nada foi alterado"
fi

copied=0
# Instala $1 em $2. No Git Bash, sem o MSYS abaixo, `ln -s` copia em silêncio.
place() {
  rm -rf "$2"
  if [ "$mode" = link ]; then
    if MSYS="${MSYS:+$MSYS }winsymlinks:nativestrict" ln -s "$1" "$2" 2>/dev/null; then return; fi
    copied=1
  fi
  cp -R "$1" "$2"
}

# Gera o agente do Codex: o TOML do repositório, com o conteúdo do .md no lugar da ordem de lê-lo.
# Assim ele não depende de .claude/agents existir no projeto.
codex_agent() {
  awk '
    { sub(/\r$/, "") }
    FNR == 1 { file++ }
    file == 1 && /^---$/ && fences < 2 { fences++; next }
    file == 1 { if (fences == 2) body[++n] = $0; next }
    /^Antes de qualquer outra ação, leia / {
      for (i = 1; i <= n; i++) {
        if (i == 1 && body[i] == "") continue
        gsub(/\\/, "&&", body[i]); gsub(/"""/, "\"\"\\\"", body[i])
        print body[i]
      }
      done = 1; next
    }
    { print }
    END { if (!done || !n) exit 1 }
  ' "$1" "$2"
}

mkdir -p "$skills_dir" "$agents_dir"
for s in $skills; do place "$SRC/.claude/skills/$s" "$skills_dir/$s"; done

for a in "$SRC"/.claude/agents/lstack-*.md; do
  name="$(basename "$a" .md)"
  if [ "$codex" = 1 ]; then
    toml="$(codex_agent "$a" "$SRC/.codex/agents/$name.toml")" || fail "não consegui gerar o agente $name"
    rm -f "$agents_dir/$name.toml"
    printf '%s\n' "$toml" > "$agents_dir/$name.toml"
  else
    place "$a" "$agents_dir/$name.md"
  fi
done

echo "skills: $skills_dir"
echo "agentes: $agents_dir"

if [ "$codex" = 1 ]; then
  config="$codex_home/config.toml"
  if ! exists "$config"; then
    cp "$SRC/.codex/config.toml" "$config"
    echo "config: $config"
  else
    for line in "[features] omit_skill_descriptions = false" "[agents] max_concurrent_threads_per_session = 5"; do
      key="${line#* }"; key="${key%% *}"
      grep -Eq "^[[:space:]]*$key[[:space:]]*=" "$config" || echo "falta em $config: $line"
    done
  fi
fi

if [ "$copied" = 1 ]; then
  echo "aviso: o sistema não permitiu symlink, então copiei. Rode de novo depois de cada git pull."
  echo "       No Windows, o Modo de Desenvolvedor libera os symlinks."
fi

if [ "$codex" = 1 ]; then p='$'; else p='/'; fi
echo "pronto. Em cada projeto, rode ${p}setup-lstack e depois ${p}creator-verification-skill."
