# AWS 데모 배포 (EC2 한 대)

Vue 정적 파일, Tomcat 9의 Spring WAR, MySQL을 한 EC2 인스턴스의 Docker Compose로 실행합니다. DB와 업로드 이미지는 Docker named volume에 저장하며, 브라우저의 `/api`, `/ws`, `/uploads` 요청은 Nginx가 백엔드로 전달합니다.

## 비용과 보안 주의사항

- AWS 신규 계정 Free plan은 최대 6개월 또는 최대 $200 크레딧 소진 시까지이며, 상시 무료가 아닙니다. 계정 상태와 서비스별 무료 범위는 [AWS Free Tier](https://aws.amazon.com/free/)에서 확인하세요. Free plan에서는 서비스가 중지될 수 있고, 계속 사용하려면 유료 플랜 전환이 필요할 수 있습니다.
- 유료 플랜으로 전환하지 않고 EC2, EBS, 데이터 전송 등 예상 비용을 확인하세요. 리전별 요금이 다르므로 AWS 요금 계산기와 결제 콘솔을 확인하고, 이 안내의 구성을 실제 서비스에 그대로 사용하기 전에 예상 비용을 검토하세요.
- HTTPS와 도메인 설정이 없는 HTTP 데모 구성입니다. 실제 사용자 정보, 금융 정보, 운영용 비밀번호를 입력받지 마세요. 운영 공개 전 HTTPS, 백업, 보안 그룹, 비밀값 저장 방식을 별도로 준비해야 합니다.
- OpenAI API 키가 필요한 기능은 AWS 크레딧과 별도로 과금될 수 있습니다. 키를 입력하지 않으면 해당 외부 연동 기능은 사용할 수 없습니다.
- 데이터베이스 포트 3306은 외부에 열지 마세요. SSH 22번 포트는 본인 IP만 허용하고, HTTP 80번만 웹 공개에 사용하세요.

## 1. AWS 계정과 EC2 준비

1. AWS 콘솔에서 **Free plan** 계정 상태와 남은 크레딧을 확인합니다. 유료 플랜으로 업그레이드하지 않은 상태로 시작하세요.
2. 리전을 선택하고 EC2 인스턴스를 생성합니다. 인스턴스 유형은 해당 계정의 Free Tier 적격 여부와 메모리 요구량을 확인하세요. Docker 이미지 빌드와 MySQL을 함께 실행하므로 메모리가 너무 작은 인스턴스는 빌드 또는 실행 중 중단될 수 있습니다.
3. EBS는 필요한 최소 크기로 설정하고, 보안 그룹 인바운드 규칙은 SSH 22번(내 IP), HTTP 80번으로 제한합니다. 443번을 열어도 이 구성은 HTTPS를 제공하지 않습니다.
4. 인스턴스의 퍼블릭 IPv4 주소를 기록합니다. 고정 IP, 로드 밸런서, NAT Gateway, RDS 등 별도 과금 가능성이 있는 리소스는 생성하지 않습니다.

## 2. Docker 설치 및 저장소 준비

Ubuntu EC2에 접속한 뒤 Docker Engine과 Compose 플러그인을 설치합니다. 공식 [Ubuntu 설치 안내](https://docs.docker.com/engine/install/ubuntu/)를 사용하세요. 그 다음 저장소를 가져옵니다.

```bash
git clone <저장소 URL>
cd Youngly
```

`git clone` 대신 배포할 브랜치의 코드를 서버에 올려도 됩니다. 서버에는 공개 저장소에 올리지 않은 `application.properties`가 필요하지 않습니다. 이 프로젝트의 Docker 빌드는 해당 로컬 파일을 `.dockerignore`로 제외하고, 배포 프로필을 별도 파일로 마운트합니다.

## 3. 배포 환경값 설정

```bash
cd deploy/aws
cp .env.example .env
```

`.env`에서 아래 값을 설정하세요. 비밀번호와 JWT 시크릿은 각각 별개로 생성하고, `.env` 파일은 공유하거나 Git에 추가하지 마세요.

```bash
openssl rand -hex 32
```

- `DB_PASSWORD`, `MYSQL_ROOT_PASSWORD`: 위 명령으로 생성한 서로 다른 값
- `JWT_SECRET`: 최소 32바이트의 임의 값(위 명령 결과 사용)
- `PUBLIC_ORIGIN`: `http://`와 EC2 퍼블릭 IPv4를 합친 주소. 예: `http://203.0.113.10`
- `OPENAI_API_KEY`, `FSS_MARKET_AUTH_KEY`: 해당 연동을 사용할 때만 설정

애플리케이션 설정 파일 `application-prod.properties`는 비밀값 자체를 담지 않고, `.env` 환경 변수에서 값을 읽습니다. EC2의 Docker 이미지에는 개발용 `application.properties`를 복사하지 않습니다.

## 4. 실행 및 확인

`deploy/aws` 디렉터리에서 실행합니다.

```bash
docker compose --env-file .env -f compose.yaml up -d --build
docker compose --env-file .env -f compose.yaml ps
docker compose --env-file .env -f compose.yaml logs --tail=100 backend
```

프론트엔드 접속 주소는 `http://<EC2 퍼블릭 IPv4>`입니다. MySQL 데이터베이스와 테이블은 처음 시작할 때 생성됩니다. 추가 테스트 데이터는 자동으로 적재하지 않습니다.

새 버전을 배포할 때 저장소 코드를 갱신한 뒤 위 `up -d --build` 명령을 다시 실행하세요. 앱 로그는 다음 명령으로 확인할 수 있습니다.

```bash
docker compose --env-file .env -f compose.yaml logs --tail=100
```

## 테스트 계좌 연결 (선택)

배포 DB에는 온보딩 관심사와 목업 계좌가 자동으로 들어가지 않습니다. 테스트 계좌 `younglytest06c1bb90`에 가상의 입출금·연금 계좌를 연결하려면 EC2에서 저장소를 갱신한 뒤 아래 SQL을 한 번 실행하세요. 이 스크립트는 온보딩에서 쓰는 관심사 20개를 추가하고, 해당 테스트 계정의 이름과 생년월일을 목업 데이터와 일치시키며, 가상의 KB 계좌 두 개를 추가합니다. 전체 `data.sql`은 가져오지 않습니다.

```bash
cd Youngly/deploy/aws
git pull
set -a
. ./.env
set +a
docker compose --env-file .env -f compose.yaml exec -T db mysql -u root -p"$MYSQL_ROOT_PASSWORD" "$DB_NAME" < mock-account-seed.sql
```

실행 후 로그인 화면을 새로고침하면 온보딩의 관심사와 대표 입출금 통장 목록을 사용할 수 있습니다. 이 계좌는 테스트 데이터이며 실제 금융기관 계좌와 연결되지 않습니다. `mysql_data` 볼륨은 유지하세요.

`docker compose down`은 컨테이너를 멈추지만 named volume은 유지합니다. `down -v`는 DB와 업로드 파일을 삭제하므로 실행하지 마세요. EC2 종료·삭제 전에는 DB 및 업로드 파일을 별도로 백업하세요.

## 자주 확인할 항목

- 웹 접속이 안 되면 EC2 보안 그룹의 HTTP 80번 규칙과 `docker compose ps`를 확인합니다.
- 백엔드가 DB에 연결되지 않으면 `docker compose logs db backend`를 확인합니다. DB 포트는 외부에 공개하지 않습니다.
- EC2 퍼블릭 IP가 바뀌면 `.env`의 `PUBLIC_ORIGIN`을 수정하고 백엔드를 다시 생성합니다.

  ```bash
  docker compose --env-file .env -f compose.yaml up -d --force-recreate backend
  ```

- 무료 크레딧, Free plan 종료일, 서비스 상태를 AWS 결제 콘솔에서 정기적으로 확인합니다. Free plan 종료 시 리소스가 정지될 수 있으므로 필요한 데이터를 미리 백업하세요.
