# Tickatch Service Infrastructure

Tickatch 마이크로서비스의 Docker 배포 환경입니다.

PostgreSQL(pgvector)과 10개의 Spring Boot 마이크로서비스를 Docker Compose로 통합 관리합니다.

---

## 아키텍처 개요

```
┌──────────────────────────────────────────────────────────────────────────────────────┐
│                              Service Host (Mini PC)                                  │
│  ┌────────────────────────────────────────────────────────────────────────────────┐  │
│  │                            Docker Network (tickatch-network)                   │  │
│  │                                                                                │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │  │
│  │  │ auth-service │  │ user-service │  │product-service│ │ file-service │       │  │
│  │  │    :8081     │  │    :8082     │  │    :8083     │  │    :8080     │       │  │
│  │  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘       │  │
│  │                                                                                │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │  │
│  │  │reservation-  │  │ticket-service│  │arthall-service│ │reservation-  │       │  │
│  │  │seat-service  │  │    :8085     │  │    :8086     │  │  service     │       │  │
│  │  │    :8084     │  └──────────────┘  └──────────────┘  │    :8087     │       │  │
│  │  └──────────────┘                                      └──────────────┘       │  │
│  │                                                                                │  │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────────────────┐     │  │
│  │  │payment-      │  │ log-service  │  │      PostgreSQL (pgvector)       │     │  │
│  │  │  service     │  │    :8089     │  │             :5433                │     │  │
│  │  │    :8088     │  └──────────────┘  └──────────────────────────────────┘     │  │
│  │  └──────────────┘                                                             │  │
│  └────────────────────────────────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────────────────────────────────┘
                                           │
                                           ▼
                    ┌─────────────────────────────────────┐
                    │      External Infrastructure        │
                    │  (Eureka, Config, Kafka, RabbitMQ)  │
                    └─────────────────────────────────────┘
```

### 외부 인프라 연동

| 구성 요소 | 용도 |
|-----------|------|
| Eureka Server | 서비스 디스커버리 (HA 구성) |
| Config Server | 중앙 설정 관리 |
| Kafka | 이벤트 메시징 |
| RabbitMQ | 메시지 큐 |
| Zipkin | 분산 트레이싱 |
| Logstash | 로그 수집 |

---

## 서비스 구성

### 서비스 목록

| 서비스 | 포트 | Context Path | 설명 |
|--------|------|--------------|------|
| **PostgreSQL** | 5433 | - | pgvector 지원 데이터베이스 |
| **file-service** | 8080 | `/file` | 파일 업로드/다운로드 |
| **auth-service** | 8081 | `/auth` | 인증/인가 (JWT, OAuth) |
| **user-service** | 8082 | `/user` | 사용자 관리 (Customer, Seller, Admin) |
| **product-service** | 8083 | `/product` | 상품(공연) 관리 |
| **reservation-seat-service** | 8084 | `/reservation-seat` | 좌석 예약 상태 관리 |
| **ticket-service** | 8085 | `/ticket` | 티켓 발권/관리 |
| **arthall-service** | 8086 | `/arthall` | 공연장/무대/좌석 관리 |
| **reservation-service** | 8087 | `/reservation` | 예매 처리 |
| **payment-service** | 8088 | `/payment` | 결제 처리 (Toss Payments) |
| **log-service** | 8089 | `/log` | 로그 조회 서비스 |

### Docker 이미지

| 서비스 | 이미지 |
|--------|--------|
| PostgreSQL | `pgvector/pgvector:pg16` |
| 마이크로서비스 | `ghcr.io/tickatch/{service-name}:latest` |

---

## 디렉토리 구조

```
service-infrastructure/
├── README.md
├── .gitignore
├── docker-compose.yml              # 통합 Docker Compose
│
├── config/
│   └── logback-spring.xml          # 공통 로그백 설정
│
├── postgres/
│   └── init.sql                    # DB 초기화 스크립트
│
├── data/                           # 데이터 볼륨 (gitignore)
│   ├── postgres/                   # PostgreSQL 데이터
│   ├── keys/                       # JWT 키 파일
│   └── files/                      # 파일 서비스 저장소
│
├── auth-service/
│   └── .env.example
│
├── user-service/
│   └── .env.example
│
├── product-service/
│   └── .env.example
│
├── reservation-seat-service/
│   └── .env.example
│
├── ticket-service/
│   └── .env.example
│
├── arthall-service/
│   └── .env.example
│
├── reservation-service/
│   └── .env.example
│
├── payment-service/
│   └── .env.example
│
├── log-service/
│   └── .env.example
│
└── file-service/
    └── .env.example
```

---

## 빠른 시작

### 1. 사전 준비

```bash
# 저장소 클론
git clone https://github.com/Tickatch/service-infrastructure.git
cd service-infrastructure

# Docker 및 Docker Compose 설치 확인
docker --version
docker compose version
```

### 2. 환경변수 설정

```bash
# 각 서비스별 .env 파일 생성
cp auth-service/.env.example auth-service/.env
cp user-service/.env.example user-service/.env
cp product-service/.env.example product-service/.env
cp reservation-seat-service/.env.example reservation-seat-service/.env
cp ticket-service/.env.example ticket-service/.env
cp arthall-service/.env.example arthall-service/.env
cp reservation-service/.env.example reservation-service/.env
cp payment-service/.env.example payment-service/.env
cp log-service/.env.example log-service/.env
cp file-service/.env.example file-service/.env

# 각 .env 파일을 열어 실제 값으로 수정
```

### 3. JWT 키 파일 배치

```bash
# JWT 키 파일을 data/keys/ 폴더에 배치
mkdir -p data/keys
# private.pem, public.pem 파일 복사
```

### 4. 서비스 시작

```bash
# 순차적 실행 (권장)
# 1. PostgreSQL 먼저 실행
docker compose up -d postgres

# DB 준비 대기 (약 30초)
sleep 30

# 2. 나머지 서비스 실행
docker compose up -d
```

### 5. 상태 확인

```bash
# 모든 컨테이너 상태 확인
docker compose ps

# 헬스체크
curl http://localhost:8081/auth/actuator/health
curl http://localhost:8082/user/actuator/health
```

---

## 환경변수 설정

### 공통 환경변수

모든 Spring 서비스에 적용되는 공통 설정:

```yaml
environment:
  - SERVER_PORT=8080
  - SPRING_DOCKER_COMPOSE_ENABLED=false
  - TZ=Asia/Seoul
  - JAVA_OPTS=-Xms128m -Xmx256m -XX:+UseG1GC -XX:MaxGCPauseMillis=100
  - LOGGING_CONFIG=/app/config/logback-spring.xml
```

### 서비스별 .env 구조

```env
# ===== Context Path =====
# SERVER_SERVLET_CONTEXT_PATH=/service-name

# ===== 애플리케이션 기본 설정 =====
APP_NAME=service-name
APP_PROFILE=default
APP_VERSION=1.0.0
SERVER_PORT=8080

# ===== 환경 식별 =====
ENVIRONMENT=production

# ===== Eureka 설정 =====
EUREKA_DEFAULT_ZONE=http://your-eureka-host/eureka1/eureka/,http://your-eureka-host/eureka2/eureka/
EUREKA_INSTANCE_HOSTNAME=your-domain.com
EUREKA_INSTANCE_SECURE_PORT_ENABLED=true
EUREKA_INSTANCE_SECURE_PORT=443
EUREKA_INSTANCE_NON_SECURE_PORT_ENABLED=false

# ===== Config Server 설정 =====
CONFIG_SERVER_URL=http://your-config-server/config

# ===== Kafka 설정 =====
KAFKA_BOOTSTRAP_SERVERS=your-kafka-host:9094

# ===== RabbitMQ 설정 =====
RABBITMQ_HOST=your-rabbitmq-host
RABBITMQ_PORT=5672
RABBITMQ_USERNAME=your-username
RABBITMQ_PASSWORD=your-password
RABBITMQ_VHOST=/

# ===== 데이터베이스 설정 =====
DB_HOST=tickatch-postgres
DB_PORT=5432
DB_NAME=tickatch
DB_SCHEMA=service_schema
DB_USERNAME=your-db-username
DB_PASSWORD=your-db-password

# ===== JPA 설정 =====
JPA_DDL_AUTO=validate
JPA_SHOW_SQL=false

# ===== 트레이싱 설정 =====
TRACING_PROBABILITY=0.1
ZIPKIN_ENDPOINT=http://your-zipkin-host/zipkin/api/v2/spans

# ===== Pushgateway 설정 =====
PUSHGATEWAY_ENDPOINT=your-pushgateway-host
```

---

## 데이터베이스 스키마

### 스키마 목록

| 스키마 | 서비스 | 주요 테이블 |
|--------|--------|-------------|
| `auth_service` | auth-service | auths, auth_providers, refresh_tokens |
| `user_service` | user-service | customers, sellers, admins |
| `file_service` | file-service | - |
| `product_service` | product-service | p_product, p_product_seat_grade |
| `reservation_seat` | reservation-seat-service | p_reservation_seat |
| `arthall_service` | arthall-service | p_arthall, p_stage, p_stageseat |
| `reservation_service` | reservation-service | p_reservation |
| `payment_service` | payment-service | p_payment, p_payment_detail |
| `ticket_service` | ticket-service | p_ticket |
| `log_service` | log-service | 각 서비스별 로그 테이블 |

### pgvector 사용

`arthall_service.p_stageseat` 테이블에서 좌석 위치를 벡터로 저장:

```sql
CREATE TABLE p_stageseat (
    ...
    vector VECTOR(2) NOT NULL,  -- 2D 좌석 위치
    ...
);

-- IVFFlat 인덱스
CREATE INDEX idx_stageseat_vector ON p_stageseat 
    USING ivfflat (vector vector_l2_ops) WITH (lists = 100);
```

---

## 리소스 설정

### JVM 메모리 설정

```
-Xms128m -Xmx256m -XX:+UseG1GC -XX:MaxGCPauseMillis=100
```

| 옵션 | 설명 |
|------|------|
| `-Xms128m` | 초기 힙 메모리 128MB |
| `-Xmx256m` | 최대 힙 메모리 256MB |
| `-XX:+UseG1GC` | G1 가비지 컬렉터 사용 |
| `-XX:MaxGCPauseMillis=100` | GC 일시정지 최대 100ms |

### Docker 리소스 제한

```yaml
deploy:
  resources:
    limits:
      memory: 512M
    reservations:
      memory: 300M
```

### 예상 메모리 사용량

| 구성 요소 | 메모리 |
|-----------|--------|
| PostgreSQL | ~512MB |
| Spring 서비스 10개 | 10 × 400MB = 4GB |
| **총합** | **~4.5GB** |

---

## 운영 가이드

### 로그 확인

```bash
# 특정 서비스 로그
docker compose logs -f ticket-service

# 전체 로그
docker compose logs -f

# 최근 100줄만
docker compose logs --tail=100 ticket-service
```

### 서비스 관리

```bash
# 상태 확인
docker compose ps

# 특정 서비스 재시작
docker compose restart ticket-service

# 전체 중지
docker compose down

# 전체 중지 + 볼륨 삭제 (주의: DB 데이터 삭제)
docker compose down -v
```

### 이미지 업데이트

```bash
# 특정 서비스 이미지 새로 받기
docker compose pull ticket-service
docker compose up -d ticket-service

# 전체 이미지 업데이트
docker compose pull
docker compose up -d
```

### 헬스 체크

```bash
curl http://localhost:8080/file/actuator/health
curl http://localhost:8081/auth/actuator/health
curl http://localhost:8082/user/actuator/health
curl http://localhost:8083/product/actuator/health
curl http://localhost:8084/reservation-seat/actuator/health
curl http://localhost:8085/ticket/actuator/health
curl http://localhost:8086/arthall/actuator/health
curl http://localhost:8087/reservation/actuator/health
curl http://localhost:8088/payment/actuator/health
curl http://localhost:8089/log/actuator/health
```

### 디버깅

```bash
# 컨테이너 내부 접속
docker exec -it ticket-service /bin/sh

# 환경변수 확인
docker exec ticket-service env

# 메모리 사용량 확인
docker stats

# 네트워크 확인
docker network inspect tickatch-network
```

---

## 실행 스크립트

### start-services.sh

```bash
#!/bin/bash
set -e

echo "=== PostgreSQL 시작 ==="
docker compose up -d postgres
echo "DB 준비 대기 중..."
sleep 30

services=(
  "auth-service"
  "user-service"
  "product-service"
  "reservation-seat-service"
  "file-service"
  "ticket-service"
  "arthall-service"
  "reservation-service"
  "payment-service"
  "log-service"
)

for service in "${services[@]}"; do
  echo "=== ${service} 시작 ==="
  docker compose up -d ${service}
  sleep 10
done

echo "=== 모든 서비스 시작 완료 ==="
docker compose ps
```

### stop-services.sh

```bash
#!/bin/bash
echo "=== 모든 서비스 중지 ==="
docker compose down
echo "=== 완료 ==="
```

---

## 문제 해결

### 1. 서비스가 시작되지 않음

```bash
# 로그 확인
docker compose logs ticket-service

# 헬스체크 상태 확인
docker inspect ticket-service | grep -A 10 "Health"
```

### 2. DB 연결 실패

```bash
# PostgreSQL 상태 확인
docker compose ps postgres

# PostgreSQL 로그 확인
docker compose logs postgres

# 직접 연결 테스트
docker exec -it tickatch-postgres psql -U tickatch -d tickatch
```

### 3. Eureka 등록 실패

- `.env` 파일의 Eureka 설정 확인
- `extra_hosts` 설정 확인
- Eureka 서버 상태 확인

### 4. 메모리 부족

```bash
# 메모리 사용량 확인
docker stats

# JVM 힙 덤프
docker exec ticket-service jmap -heap 1
```

### 5. 로그가 Logstash로 전송되지 않음

- Logstash 서버 상태 확인
- `logback-spring.xml` 마운트 확인
- `LOGGING_CONFIG` 환경변수 확인

---

## 주의사항

1. **DB 초기화**: `data/postgres/` 폴더가 비어있을 때만 `init.sql` 실행됨
2. **볼륨 권한**: Linux에서 `data/` 폴더 권한 문제 시 `chmod -R 777 data/` 실행
3. **포트 충돌**: 호스트에서 사용 중인 포트와 충돌 시 포트 변경
4. **이미지 업데이트**: GitHub Container Registry 인증 필요 시 `docker login ghcr.io`
5. **환경변수**: 모든 `.env` 파일은 `.gitignore`에 포함되어 커밋되지 않음

---