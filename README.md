# fin

핀테크 개요 Streamlit 앱입니다.

```
pip3 install -r requirements.txt
streamlit run run_this.py --server.port 9595
```

## Claude Code 도구 (claude-mem, graphify)

Claude Code 클라우드 세션은 매번 새 컨테이너에서 시작하므로, 컨테이너 안에만 설치한 도구는 세션이 끝나면 사라집니다.
그래서 이 저장소는 `.claude/settings.json` 의 **SessionStart 훅**으로 세션이 시작될 때마다 아래 도구를 자동 설치합니다.

- [graphify](https://pypi.org/project/graphifyy/): `uv tool install graphifyy && graphify install`
- [claude-mem](https://docs.claude-mem.ai/installation): `npx claude-mem install`

설치 스크립트는 `.claude/hooks/install-tools.sh` 입니다.

- 이미 설치된 도구는 건너뛰고, 설치가 실패해도 세션은 그대로 시작됩니다.
- 기본값으로 클라우드 세션(`CLAUDE_CODE_REMOTE=true`)에서만 실행됩니다. 로컬 PC에서도 실행하려면 `FIN_INSTALL_TOOLS=1` 을 설정하세요.
- 플러그인/스킬로 등록되는 도구는 설치한 세션이 아니라 다음 세션부터 인식될 수 있습니다.
- API 키 같은 비밀값은 저장소에 넣지 말고 환경 설정(Environment)의 secrets 로 지정하세요.
