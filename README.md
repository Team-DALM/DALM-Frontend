<p align="center">
  <a href="https://shinhanseo.github.io/dalm-intro/"><img src="./docs/images/cover.jpg" width="100%" alt="사진 한 장이 엽서로 돌아오면 · DALM의 홈과 닮은 순간 목록" /></a>
</p>

<h1 align="center">닮 · DALM</h1>
<p align="center">
  <strong>하루 한 장, 나와 닮은 풍경을 찍은 사람과 주고받는 익명 엽서</strong>
</p>
<p align="center">
  오늘 남긴 사진과 닮은 장면을 AI가 최대 7일 동안 찾아요.<br />
  두 사진을 나란히 보고, 같은 곳에 눈길이 머문 이유를 엽서로 나눠 보세요.
</p>
<p align="center">
  <a href="https://apps.apple.com/kr/app/id6845113881"><img alt="App Store 다운로드" src="https://img.shields.io/badge/App_Store-14171D?style=for-the-badge&amp;logo=apple&amp;logoColor=white" /></a>
  <a href="https://shinhanseo.github.io/dalm-intro/"><img alt="서비스 소개" src="https://img.shields.io/badge/Website-526B63?style=for-the-badge" /></a>
  <a href="https://shinhanseo.github.io/dalm-screen-gallery/"><img alt="앱 화면과 영상" src="https://img.shields.io/badge/Screen_Gallery-626E91?style=for-the-badge" /></a>
</p>

## 사진 한 장에서 시작하는 편지

> “저도 골목 끝에 다리가 보이길래 멈췄어요. 그쪽도 바람이 많이 불었나요?”

서로 다른 동네를 걷던 두 사람이 비슷한 장면 앞에서 걸음을 멈췄다면 어떨까요? 닮에서는 두 사람이 찍은 사진이 첫 대화의 소재가 됩니다.

| 오늘의 사진 | 닮은 순간 | 닮은 이유 | 첫 엽서 |
| :---: | :---: | :---: | :---: |
| <img src="./docs/images/1.jpg" alt="홈에서 오늘의 사진과 탐색 중인 사진 확인" width="210" /> | <img src="./docs/images/9.jpg" alt="서로 닮은 두 사진을 나란히 보여주는 발견 목록" width="210" /> | <img src="./docs/images/23.jpg" alt="두 장면의 공통점과 특성 그래프" width="210" /> | <img src="./docs/images/25.jpg" alt="두 사진을 보며 익명 엽서 작성" width="210" /> |

- **기록과 탐색** · 하루 한 장을 남기면 사진마다 남은 탐색 기간을 확인할 수 있습니다. 7일 안에 짝을 찾지 못한 사진도 ‘지나간 순간’에 남습니다.
- **발견과 답장** · 두 장면이 닮은 이유를 읽고, 사진을 먼저 올린 사람이 첫 엽서를 보냅니다. 이후에는 한 장씩 번갈아 답장을 씁니다.

## 엽서함과 이달의 시선

| 엽서함 | 주고받은 엽서 | 기록 달력 | 자주 담은 장면 |
| :---: | :---: | :---: | :---: |
| <img src="./docs/images/11.jpg" alt="답장할 차례와 기다리는 중인 엽서" width="210" /> | <img src="./docs/images/12.jpg" alt="한 쌍의 사진에서 시작된 엽서 목록" width="210" /> | <img src="./docs/images/15.jpg" alt="날짜별 사진과 연속 기록 일수" width="210" /> | <img src="./docs/images/16.jpg" alt="한 달 동안 자주 담은 분위기와 기록 시간대" width="210" /> |

- **엽서함** · 사진 한 쌍을 고르면 주고받은 엽서를 시간순으로 다시 읽을 수 있습니다. 한국어·영어·일본어 UI와 엽서 번역을 지원합니다.
- **월별 회고** · 사진 달력에서 기록한 날과 가장 길게 이어진 기록을 확인하고, 자주 담은 분위기와 시간대, 요일을 돌아봅니다.

[화면 갤러리에서 온보딩, 매칭, 엽서 작성 영상 보기 ↗](https://shinhanseo.github.io/dalm-screen-gallery/)

---

## Flutter 클라이언트

위 화면은 배포 앱의 사용 흐름을 보여줍니다. 이 저장소의 `main`에는 초기 프로젝트 구조와 테마가 있으며, 기능 개발은 [develop 브랜치](https://github.com/Team-DALM/DALM-Frontend/tree/develop)에서 진행합니다.

| 영역 | 구성 |
| --- | --- |
| 개발 환경 | Flutter 3.47.1 · Dart 3.13.1 · Android / iOS |
| 상태 관리 · 의존성 주입 | Riverpod |
| 라우팅 · 통신 · 알림 (`develop`) | GoRouter · Dio · Firebase Cloud Messaging |
| 앱 식별자 | `com.goodshot.dalm` |

### 프로젝트 구조

기능별로 폴더를 나누고, 각 기능 안에서 데이터 처리와 비즈니스 규칙, 화면 상태를 분리합니다.

```text
lib/
├── main.dart
├── app/          # 앱 설정, 라우팅, 테마
├── core/         # 네트워크, 저장소, 오류 처리, 공통 위젯
└── features/     # photo, match, postcard 등
    └── photo/    # 기능별 구성 예시
        ├── data/          # 데이터 소스, DTO, 매퍼, 저장소 구현
        ├── domain/        # 엔티티, 유스케이스, 저장소 인터페이스
        └── presentation/  # View, ViewModel, 화면 상태
```

[아키텍처와 의존성 규칙](./docs/architecture.md) · [팀 개발 가이드와 PR 체크리스트](./docs/development.md)

### 로컬 실행

[.fvmrc](./.fvmrc)에 지정된 Flutter 버전을 사용합니다. 아래 명령은 기본 브랜치를 실행합니다.

```bash
git clone https://github.com/Team-DALM/DALM-Frontend.git
cd DALM-Frontend
flutter --version
flutter pub get
flutter run
```

### 변경 사항 검증

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```
