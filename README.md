# fin: 핀테크 개요 AI 질의응답 앱

OpenAI 임베딩 검색과 Tavily 웹 검색으로 단서를 모아 GPT 모델이 한국어로 답하는 Streamlit 앱입니다.

## 실행

```
pip3 install -r requirements.txt -q
streamlit run run_this.py --server.port 9595
```

`OPENAI_API_KEY`(필수, 없으면 사이드바에서 입력)와 `TAVILY_API_KEY`(웹 검색 사용 시) 환경 변수를 설정하세요.

## 사용 LLM·AI API

채팅 모델 `gpt-4`, 임베딩 모델 `text-embedding-3-large`, Tavily 웹 검색 API를 사용합니다. 설정 위치와 용도는 [docs/LLM_USAGE.md](docs/LLM_USAGE.md)에 정리되어 있습니다.
