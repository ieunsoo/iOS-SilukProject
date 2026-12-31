<h1 align="center">실룩 (Siluk)</h1>

<p align="center">
  <strong>ARKit 기반의 얼굴 스트레칭 가이드 앱</strong>
  <br>
  <sub>A facial stretching app powered by ARKit.</sub>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-26.0-000000?style=flat&logo=apple&logoColor=white">
  <img src="https://img.shields.io/badge/SwiftUI-007AFF?style=flat&logo=swift&logoColor=white">
  <img src="https://img.shields.io/badge/ARKit-5856D6?style=flat&logo=apple&logoColor=white">
  <img src="https://img.shields.io/badge/SceneKit-AF52DE?style=flat&logo=apple&logoColor=white">
  <img src="https://img.shields.io/badge/Status-In_Development-34A853?style=flat">
</p>

<p align="center">
  <a href="#overview">Overview</a>
  &nbsp;·&nbsp;
  <a href="#how-it-works">How It Works</a>
  &nbsp;·&nbsp;
  <a href="#exercises">Exercises</a>
  &nbsp;·&nbsp;
  <a href="#architecture">Architecture</a>
  &nbsp;·&nbsp;
  <a href="#tech-stack">Tech Stack</a>
  &nbsp;·&nbsp;
  <a href="#requirements">Requirements</a>
</p>

<br>

## 스크린샷 · Screenshots

<p align="center">
  <img width="30%" alt="Siluk Screenshot 1" src="https://github.com/user-attachments/assets/c4eb06f5-8868-4d28-9518-6a6db8f5babb" />
  &nbsp;
  <img width="30%" alt="Siluk Screenshot 2" src="https://github.com/user-attachments/assets/a6b5a194-eda8-4a71-b1f5-56ffdf4e9f9b" />
  &nbsp;
  <img width="30%" alt="Siluk Screenshot 3" src="https://github.com/user-attachments/assets/b1383681-02c2-45ae-80ae-f8835c902bf3" />
</p>

<br>

<a name="overview"></a>

## 소개 · Overview

**실룩은 ARKit 기반의 얼굴 스트레칭 가이드 앱입니다.**

TrueDepth 카메라로 사용자의 표정을 실시간으로 추적하여, 정해진 루틴에 따라 얼굴 근육을 스트레칭하도록 안내합니다. 각 동작이 올바르게 수행되었는지 인식하고, 한 세트가 끝나면 자동으로 다음 동작으로 넘어갑니다.

표정 짓기가 어색하거나 표정 근육이 점점 굳어가는 걸 느끼는 사람들을 위해 시작한 개인 프로젝트이며, 원래는 Swift Student Challenge 제출용으로 만들었다가 이후 앱스토어 배포를 목표로 개인 사이드 프로젝트로 이어가고 있습니다.

<br>

**Siluk is a facial stretching app powered by ARKit.**

Using the iPhone's TrueDepth camera, Siluk tracks facial expressions in real time and guides users through a series of facial exercises. It recognizes each movement, counts repetitions, and automatically advances to the next exercise once a set is complete.

I started this project for people who feel awkward making facial expressions or notice their facial muscles becoming stiff over time. Originally developed for the Swift Student Challenge, Siluk is now an ongoing personal project that I'm preparing for release on the App Store.

> [!TIP]
> **왜 실룩인가요? · Why Siluk?**
>
> '실룩'은 웃음을 참을 때 입꼬리가 살짝 움직이는 것처럼, 신체의 일부분이 가볍게 움직이는 모양을 표현하는 한국어 의태어입니다.
>
> "Siluk" (실룩) is a Korean mimetic word that describes a small, sudden movement, like the subtle twitch at the corner of your mouth when you're trying not to smile.

<br>

<a name="how-it-works"></a>

## 동작 방식 · How It Works

### 01. 운동 루틴 · Exercise Routine

앱은 총 **12가지 얼굴 운동**으로 구성된 루틴을 진행합니다.

각 운동은 특정 표정을 지었다가 풀어야 1회로 카운트되며, **5회**를 채우면 자동으로 다음 운동으로 넘어갑니다.

The routine consists of **12 facial exercises**.

Each repetition is counted when the user makes a facial expression, holds it briefly, and releases it. After **5 repetitions**, the app automatically moves on to the next exercise.

<br>

### 02. 실시간 피드백 · Real-Time Feedback

카메라 화면 위에는 목표 동작을 보여주는 가이드 이미지가 겹쳐 표시됩니다.

사용자가 동작을 올바르게 수행하면 가이드 이미지가 초록색으로 바뀌고 살짝 커지면서 피드백을 줍니다. 화면 상단의 원형 진행바는 전체 단계 중 현재 몇 번째 단계인지를 보여줍니다.

A visual guide is displayed over the live camera feed to demonstrate the target expression.

When the app recognizes the target expression, the guide turns green and slightly increases in size. A circular progress indicator at the top of the screen shows the user's current position in the routine.

<br>

### 03. 세부 동작 인식 · Multi-Step Recognition

일부 운동은 세부 단계(Sub-step)로 나뉘어 있습니다.

예를 들어 윙크 운동은 왼쪽 눈과 오른쪽 눈을 번갈아 감아야 하고, 입 옆으로 움직이기 운동은 좌우를 번갈아 수행해야 합니다.

이런 운동은 필요한 Blend Shape 앵커와 함께 제외되어야 할 앵커까지 함께 확인해서 각 방향을 독립적으로 인식합니다.

Some exercises are divided into multiple sub-steps.

For example, the winking exercise requires users to alternate between their left and right eyes, while the mouth movement exercise requires alternating between the left and right sides.

To distinguish these movements, the app checks both the required and excluded blend shape coefficients for each direction.

<br>

<a name="exercises"></a>

## 운동 목록 · Exercises

| No. | 운동 | Exercise | 인식 방식 · Detection |
|:---:|---|---|---|
| 01 | 윙크 (좌우 번갈아) | Alternating Winks | `eyeBlinkLeft` / `eyeBlinkRight`¹ |
| 02 | 입 옆으로 움직이기 | Side-to-Side Mouth Movement | `mouthLeft` / `mouthRight` |
| 03 | 입 크게 벌리기 | Open Mouth Wide | `jawOpen` |
| 04 | 눈 크게 뜨기 | Open Eyes Wide | `eyeWideLeft` + `eyeWideRight` |
| 05 | 볼 부풀리기 | Puff Cheeks | `cheekPuff` |
| 06 | 혀 내밀기 | Stick Out Tongue | `tongueOut` |
| 07 | 미소 짓기 | Smile | `mouthSmileLeft` + `mouthSmileRight` |
| 08 | 입꼬리 내리기 | Frown | `mouthFrownLeft` + `mouthFrownRight` |
| 09 | 입술 오므리기 | Pucker Lips | `mouthPucker` / `mouthFunnel` |
| 10 | 눈 위로 굴리기 | Look Up | `eyeLookUpLeft` + `eyeLookUpRight` |
| 11 | 눈 아래로 굴리기 | Look Down | `eyeLookDownLeft` + `eyeLookDownRight` |
| 12 | 눈썹 올리기 | Raise Eyebrows | `browInnerUp` + `browOuterUpLeft` + `browOuterUpRight` |

<sub>¹ 윙크는 반대쪽 눈이 감기지 않았는지 함께 확인합니다.</sub>
<br>
<sub>¹ Wink detection also checks that the opposite eye remains open.</sub>

<br>

<a name="architecture"></a>

## 아키텍처 · Architecture

얼굴 추적 로직과 UI 레이어를 분리한 **MVVM** 구조를 따릅니다.

Siluk follows the **MVVM architecture**, separating facial tracking logic from the user interface.

### 데이터 흐름 · Data Flow

```mermaid
flowchart TD
    A["ARSession"] --> B["FaceSessionDelegate"]
    B -->|Blend Shape Data| C["FaceTrackingViewModel"]
    D["FaceAction"] -->|Recognition Rules| C
    C -->|Routine State| E["SwiftUI Views"]

    style A fill:#E8F1FF,stroke:#007AFF,color:#174EA6
    style B fill:#E8F1FF,stroke:#007AFF,color:#174EA6
    style C fill:#EDE9FE,stroke:#7C3AED,color:#5B21B6
    style D fill:#FFF3DE,stroke:#D97706,color:#92400E
    style E fill:#DCFCE7,stroke:#16A34A,color:#166534
```

<br>

### ViewModel

`FaceTrackingViewModel`이 ARKit 세션을 소유하고, `FaceSessionDelegate`로부터 받은 Blend Shape 데이터를 처리하며, 루틴 진행 상태를 관리합니다.

인식은 엣지 트리거 방식으로 동작합니다. 표정을 유지하는 동안이 아니라 **풀었을 때** 1회로 카운트되며, 이를 통해 의도치 않은 중복 카운트를 방지합니다.

`FaceTrackingViewModel` manages the ARKit session, processes blend shape data received from `FaceSessionDelegate`, and tracks the progress of the exercise routine.

Repetition counting uses an edge-triggered approach. A repetition is counted **when the expression is released** after a sufficient hold, preventing a sustained expression from being counted multiple times.

<br>

### Model

`FaceAction`은 각 운동에 필요한 앵커, 인식 모드(`all` / `any`), 그리고 선택적인 세부 단계를 정의합니다.

세부 단계를 이용하면 하나의 운동이 반복마다 다른 앵커 조합을 순환하도록 만들 수 있습니다.

`FaceAction` defines the required blend shapes, detection mode (`all` / `any`), and optional sub-steps for each exercise.

Sub-steps allow an exercise to cycle through different combinations of blend shapes, supporting movements such as alternating left and right winks.

<br>

### View

뷰 레이어는 전부 SwiftUI로 작성되었고, AR 카메라 화면은 `UIViewRepresentable`을 통해 `ARCameraView`로 연결됩니다.

The interface is built with SwiftUI. The AR camera feed is integrated into SwiftUI through `ARCameraView` using `UIViewRepresentable`.

<br>

<a name="tech-stack"></a>

## 기술 스택 · Tech Stack

| Category | Technology | Usage |
|---|---|---|
| Language | <img src="https://img.shields.io/badge/Swift-F05138?style=flat-square&logo=swift&logoColor=white"> | 앱 개발 · Application development |
| UI Framework | <img src="https://img.shields.io/badge/SwiftUI-007AFF?style=flat-square&logo=swift&logoColor=white"> | 사용자 인터페이스 · User interface |
| Face Tracking | <img src="https://img.shields.io/badge/ARKit-5856D6?style=flat-square&logo=apple&logoColor=white"> | 실시간 표정 추적 · Real-time facial tracking |
| Rendering | <img src="https://img.shields.io/badge/SceneKit-AF52DE?style=flat-square&logo=apple&logoColor=white"> | AR 카메라 화면 · AR camera rendering |
| Architecture | <img src="https://img.shields.io/badge/MVVM-0F766E?style=flat-square"> | 화면과 로직 분리 · Separation of UI and logic |

<br>

<a name="requirements"></a>

## 요구 사항 · Requirements

| 항목 · Category | 요구 사항 · Requirements |
|---|---|
| Device | TrueDepth 카메라가 탑재된 iPhone (iPhone X 이상) |
| Camera | TrueDepth Camera |
| Deployment Target | iOS 26.0 |

A TrueDepth-equipped iPhone is required for facial tracking. The device must also support the project's current deployment target.

> [!NOTE]
> 현재 프로젝트의 배포 타깃은 iOS 26.0으로 설정되어 있습니다. 실제 앱스토어 배포 전 지원 기기 범위를 고려해 조정이 필요할 수 있습니다.
>
> The current deployment target is iOS 26.0. This may be adjusted before the App Store release to support a wider range of devices.

<br>

## 개발 상태 · Development Status

<img src="https://img.shields.io/badge/Development-In_Progress-34A853?style=flat-square">

개인 개발 중이며, 앱스토어 배포를 목표로 하고 있습니다.

Siluk is currently under active development as a personal project, with an App Store release planned.

<br>

---

<p align="center">
  <sub>Designed & Developed by <a href="https://github.com/ieunsoo">Eunsoo Lee</a></sub>
</p>
