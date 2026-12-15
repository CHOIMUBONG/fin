#!/usr/bin/env bash
# SessionStart hook: claude-mem 와 graphify 를 설치한다.
# 클라우드(웹) 세션 컨테이너는 매번 새로 만들어지므로, 세션이 시작될 때마다
# 빠진 도구만 골라서 다시 설치한다. 이미 설치되어 있으면 아무것도 하지 않는다.
#
# 기본값으로 클라우드 세션(CLAUDE_CODE_REMOTE=true)에서만 동작한다.
# 로컬에서도 실행하려면 FIN_INSTALL_TOOLS=1 을 설정한다.
# 설치가 실패해도 세션 시작을 막지 않도록 항상 exit 0 으로 끝난다.

set -u

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ] && [ "${FIN_INSTALL_TOOLS:-}" != "1" ]; then
  exit 0
fi

log() { echo "[install-tools] $*" >&2; }

# ---- graphify (PyPI 패키지 이름: graphifyy) ----
if ! command -v graphify >/dev/null 2>&1; then
  if ! command -v uv >/dev/null 2>&1; then
    log "uv 설치 중"
    pip install -q uv >/dev/null 2>&1 || python3 -m pip install -q uv >/dev/null 2>&1 || true
  fi
  export PATH="$HOME/.local/bin:$PATH"
  if command -v uv >/dev/null 2>&1; then
    log "graphify 설치 중"
    uv tool install -q graphifyy </dev/null >/dev/null 2>&1 || log "graphify 설치 실패"
  else
    log "uv 를 찾을 수 없어 pip 로 graphify 설치"
    pip install -q graphifyy </dev/null >/dev/null 2>&1 || log "graphify 설치 실패"
  fi
fi
if command -v graphify >/dev/null 2>&1 && [ ! -e "$HOME/.claude/skills/graphify" ]; then
  log "graphify 를 Claude Code 에 등록 중"
  graphify install </dev/null >/dev/null 2>&1 || log "graphify install 실패"
fi

# ---- claude-mem ----
if [ ! -d "$HOME/.claude-mem" ] && ! grep -qs "claude-mem" "$HOME/.claude/settings.json" "$HOME/.claude/plugins/installed_plugins.json"; then
  if command -v npx >/dev/null 2>&1; then
    log "claude-mem 설치 중"
    timeout 240 npx -y claude-mem install </dev/null >/dev/null 2>&1 || log "claude-mem 설치 실패"
  else
    log "npx 가 없어 claude-mem 을 건너뜀"
  fi
fi

exit 0
