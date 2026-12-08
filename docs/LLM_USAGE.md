# fin 앱에서 사용하는 LLM·AI API 정리

이 문서는 `run_this.py`(Streamlit 앱 "핀테크 개요")가 호출하는 언어 모델, 임베딩 모델, 외부 AI API를 정리한 것입니다. 줄 번호는 이 문서를 작성한 시점의 `run_this.py` 기준입니다.

## 한눈에 보기

| 구분 | 모델 / 서비스 | 설정 위치 | 용도 |
|---|---|---|---|
| 채팅 생성 LLM | OpenAI `gpt-4` | `run_this.py:321` (`model = 'gpt-4'`) | 검색된 단서를 바탕으로 한국어 답변을 스트리밍 생성 (`run_this.py:214-224`) |
| 임베딩 모델 | OpenAI `text-embedding-3-large` | `run_this.py:47` (`EMBEDDING_MODEL`) | 사용자 질문을 벡터로 변환해 사전 색인과 비교 (`run_this.py:74-75`) |
| 웹 검색 API | Tavily Search (`tavily-python==0.3.3`) | `run_this.py:109-110` | 사이드바 "웹 검색" 체크 시 최신 웹 자료를 단서로 추가 |
| 사전 계산된 임베딩 | `embeddings.pkz` (zip 안의 `vectors.pkl`) | `run_this.py:35-44`, `run_this.py:183` | 핀테크 자료 텍스트와 임베딩 벡터 (`text`, `embedding` 열) |

SDK 버전은 `requirements.txt` 기준 `openai==1.23.6`, `tavily-python==0.3.3`입니다.

## 1. OpenAI 채팅 모델: `gpt-4`

- **설정**: `run_this.py:321`의 전역 변수 `model = 'gpt-4'`.
- **호출**: `generate_response()` 안의 `chat_state['openai_client'].chat.completions.create(...)` (`run_this.py:214-224`).
- **파라미터** (`run_this.py:321-327`):
  - `temperature = 0.4`
  - `stream=True`, `n=1`
  - 시스템 프롬프트: `"당신은 {tone}하는 {expertise} {language} 원어민 전문가입니다."` (`run_this.py:209`)
  - `expertise = '최신지식'`, `tone = '사실을 적절히 반영하여 응답'`, `language = 'Korean'`
- **입력 구성**: 임베딩 검색 단서(최대 `top_n = 10`건) + (선택) Tavily 웹 검색 결과 + (있으면) `addendum.txt` 내용 + 이전 질문 목록 + 현재 질문.
- 응답 텍스트의 `~` 문자는 `-`로 바뀌어 표시됩니다.

## 2. OpenAI 임베딩 모델: `text-embedding-3-large`

- **설정**: `run_this.py:47`의 `EMBEDDING_MODEL = "text-embedding-3-large"`.
- **호출**: `compute_embedding()`의 `embeddings.create(input=[segment], model=model)` (`run_this.py:74-75`).
- **용도**: `related_strings()`(`run_this.py:77-88`)에서 "현재 질문 + 이전 질문들"을 임베딩한 뒤, `embeddings.pkz`의 각 행과 코사인 유사도(`scipy.spatial.distance.cosine`)를 계산해 상위 `top_n`개 텍스트를 단서로 사용합니다.
- **주의**: `embeddings.pkz`의 벡터는 질문 임베딩과 같은 모델로 만들어져야 유사도 비교가 의미가 있습니다. 색인을 만든 스크립트는 이 저장소에 없으므로, 임베딩 모델을 바꾸면 색인도 다시 만들어야 합니다.

## 3. Tavily 웹 검색 API

- **활성화**: 사이드바의 "웹 검색" 체크박스 (`run_this.py:175-178`).
- **호출**: `TavilyClient(api_key=os.getenv("TAVILY_API_KEY"))` 후 `search(query=질문 + "(최신자료순)", search_depth="advanced", include_answer=True)` (`run_this.py:109-110`).
- **사용 방식**: 결과의 `results[].content`만 단서로 추가하고 관련도는 0.5로 고정합니다. Tavily가 생성한 `answer` 필드는 주석 처리되어 사용하지 않습니다 (`run_this.py:112-116`).
- 오류가 나면 `st.error()`로 화면에 표시하고 웹 단서 없이 계속 진행합니다.

## API 키 설정

| 환경 변수 | 사용처 | 없을 때 |
|---|---|---|
| `OPENAI_API_KEY` | `run_this.py:61` | 사이드바에 "OpenAI API key" 입력란이 나타남 (`run_this.py:63`) |
| `TAVILY_API_KEY` | `run_this.py:109` | 입력란이 없음. 웹 검색을 켜면 오류 메시지가 표시됨 |

## 참고 사항

- 모델 이름은 코드에 직접 적혀 있습니다. 다른 모델(예: 최신 GPT 모델)로 바꾸려면 `run_this.py:321`의 `model` 값과, 필요하면 `run_this.py:47`의 `EMBEDDING_MODEL` 값을 수정하면 됩니다.
- `query_message()`는 단서가 하나도 없을 때 튜플이 아닌 문자열 하나만 반환합니다 (`run_this.py:130-131`). 호출부(`run_this.py:193`)는 두 값을 받도록 되어 있어 이 경우 오류가 날 수 있습니다. 이 문서 PR에서는 코드를 고치지 않았습니다.
