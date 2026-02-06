# Railway 배포 가이드

Paper2Slides를 Railway에 배포하는 방법을 안내합니다.

## 사전 요구사항

1. [Railway](https://railway.app) 계정
2. GitHub 계정 (레포지토리 연결용)
3. API 키들:
   - `RAG_LLM_API_KEY`: OpenAI 또는 DeepSeek API 키
   - `IMAGE_GEN_API_KEY`: 이미지 생성용 API 키 (OpenRouter/Google)

## 배포 단계

### 1단계: GitHub에 코드 푸시

```bash
cd Paper2Slides
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/YOUR_USERNAME/paper2slides.git
git push -u origin main
```

### 2단계: Railway 프로젝트 생성

1. [Railway Dashboard](https://railway.app/dashboard)에 로그인
2. **New Project** 클릭
3. **Deploy from GitHub repo** 선택
4. Paper2Slides 레포지토리 선택

### 3단계: 백엔드 서비스 설정

1. 프로젝트에서 **New Service** > **GitHub Repo** 선택
2. 같은 레포지토리 선택
3. **Settings** 탭에서:
   - **Root Directory**: `/` (프로젝트 루트)
   - **Dockerfile Path**: `docker/Dockerfile.backend`
4. **Variables** 탭에서 환경 변수 추가:

```env
# LLM API 설정
RAG_LLM_API_KEY=your_api_key_here
RAG_LLM_BASE_URL=https://api.openai.com/v1
RAG_LLM_MAX_TOKENS=16000

# 이미지 생성 설정
IMAGE_GEN_PROVIDER=openrouter
IMAGE_GEN_API_KEY=your_image_gen_api_key
IMAGE_GEN_BASE_URL=https://openrouter.ai/api/v1
IMAGE_GEN_MODEL=google/gemini-3-pro-image-preview

# CORS 설정 (프론트엔드 URL 추가 - 배포 후 설정)
CORS_ORIGINS=https://your-frontend.up.railway.app
```

5. **Deploy** 클릭

### 4단계: 프론트엔드 서비스 설정

1. 프로젝트에서 **New Service** > **GitHub Repo** 선택
2. 같은 레포지토리 선택
3. **Settings** 탭에서:
   - **Root Directory**: `/` (프로젝트 루트)
   - **Dockerfile Path**: `docker/Dockerfile.frontend`
4. **Variables** 탭에서 환경 변수 추가:

```env
# 백엔드 서비스 URL (Railway Private Networking 사용)
BACKEND_URL=http://backend.railway.internal:8000

# 또는 백엔드의 Public URL 사용
# BACKEND_URL=https://your-backend.up.railway.app
```

5. **Deploy** 클릭

### 5단계: 서비스 간 연결

Railway의 Private Networking을 사용하면 서비스 간 내부 통신이 가능합니다:

1. 백엔드 서비스 이름을 `backend`로 설정 (Settings > Service Name)
2. 프론트엔드의 `BACKEND_URL`을 `http://backend.railway.internal:8000`으로 설정

### 6단계: 도메인 설정

1. 프론트엔드 서비스의 **Settings** > **Networking** > **Generate Domain** 클릭
2. 생성된 도메인 (예: `paper2slides-frontend.up.railway.app`)을 확인
3. 백엔드 서비스의 `CORS_ORIGINS` 환경 변수에 프론트엔드 URL 추가

## 환경 변수 정리

### 백엔드 환경 변수

| 변수명 | 설명 | 예시 |
|--------|------|------|
| `RAG_LLM_API_KEY` | LLM API 키 | `sk-...` |
| `RAG_LLM_BASE_URL` | LLM API Base URL | `https://api.openai.com/v1` |
| `RAG_LLM_MAX_TOKENS` | 최대 토큰 수 | `16000` |
| `IMAGE_GEN_PROVIDER` | 이미지 생성 제공자 | `openrouter` 또는 `google` |
| `IMAGE_GEN_API_KEY` | 이미지 생성 API 키 | `sk-or-...` |
| `IMAGE_GEN_BASE_URL` | 이미지 생성 Base URL | `https://openrouter.ai/api/v1` |
| `IMAGE_GEN_MODEL` | 이미지 생성 모델 | `google/gemini-3-pro-image-preview` |
| `CORS_ORIGINS` | 허용할 프론트엔드 URL들 (쉼표 구분) | `https://example.up.railway.app` |

### 프론트엔드 환경 변수

| 변수명 | 설명 | 예시 |
|--------|------|------|
| `BACKEND_URL` | 백엔드 서비스 URL | `http://backend.railway.internal:8000` |
| `PORT` | 서비스 포트 (Railway가 자동 설정) | `80` |

## 배포 확인

1. 프론트엔드 URL에 접속하여 웹 인터페이스 확인
2. 파일 업로드 및 슬라이드 생성 테스트
3. Railway 대시보드에서 로그 확인

## 문제 해결

### 백엔드 연결 실패

1. Private Networking 설정 확인
2. `BACKEND_URL` 환경 변수가 올바른지 확인
3. 백엔드 서비스가 정상 실행 중인지 확인

### CORS 에러

1. 백엔드의 `CORS_ORIGINS`에 프론트엔드 URL이 포함되어 있는지 확인
2. URL에 후행 슬래시가 없는지 확인 (올바름: `https://example.app`, 틀림: `https://example.app/`)

### 이미지 생성 실패

1. `IMAGE_GEN_API_KEY`가 올바른지 확인
2. API 크레딧/할당량 확인
3. 백엔드 로그에서 상세 에러 메시지 확인

## 비용 관리

Railway 무료 티어:
- 월 $5 크레딧 제공
- 512MB RAM
- 실행 시간 제한 있음

프로덕션 사용 시 유료 플랜 고려 권장.

## 대안: Render 배포

Railway 대신 [Render](https://render.com)를 사용할 수도 있습니다. 비슷한 과정으로 배포 가능합니다.

```yaml
# render.yaml 예시
services:
  - type: web
    name: paper2slides-backend
    env: docker
    dockerfilePath: docker/Dockerfile.backend
    envVars:
      - key: RAG_LLM_API_KEY
        sync: false
      # ... 기타 환경 변수

  - type: web
    name: paper2slides-frontend
    env: docker
    dockerfilePath: docker/Dockerfile.frontend
    envVars:
      - key: BACKEND_URL
        value: https://paper2slides-backend.onrender.com
```
