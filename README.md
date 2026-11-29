# Project-MyCalLib

> 덧셈·뺄셈 함수를 정적·공유 라이브러리로 만들고, Makefile 하나로 라이브러리와 앱을 따로 또는 함께 빌드

| 기간 | 인원 · 역할 |
|---|---|
| 2026.11.25 ~ 2026.11.29 | 개인 |

## 1. 프로젝트 개요

수업 실습(EX03-05, EX03-06)에서 plus, minus 함수를 라이브러리로 만들어 main.c에서 사용해 보았습니다.
여기에 더해 Makefile을 고쳐 `make lib`(라이브러리만), `make app`(앱만), `make all`(둘 다)로 나눠 빌드할 수 있게 했고,
정적·공유 라이브러리로 만든 실행 파일의 크기와 동작 차이를 비교했습니다.

## 2. 구성

```
Project-MyCalLib/
├─ Makefile        # make lib / make app / make all / make clean
├─ main.c          # 라이브러리 함수를 호출하는 앱
└─ lib/
   ├─ plus.c       # int plus(int a, int b)
   └─ minus.c      # int minus(int a, int b)
```

## 3. 사용 기술

`C` · `GCC (aarch64-linux-gnu-gcc)` · `GNU Make` · `ar` · `nm` · `ldconfig` · `Raspberry Pi (aarch64 Linux)`

## 4. 동작 방식

- `make lib` → lib/plus.c, lib/minus.c를 컴파일한 뒤 `ar`로 묶어 `lib/libmycal.a` 생성
- `make app` → 이미 만들어진 libmycal.a와 main.c를 링크해 `mycalStatic2` 생성
- `make all` → lib → app 순서로 둘 다 빌드
- 실행하면 `3 + 2 = 5`, `3 - 2 = 1` 출력

## 5. 실행 방법

1. `make clean`
2. `make all`
3. `./mycalStatic2`

## 6. 결과

| 실행 파일 | 링크 방식 | 크기 |
|---|---|---|
| mycalStatic1 | libmycal.a 정적 링크 (glibc는 공유) | 70,656 B |
| mycalStatic3 | `--static` (glibc까지 전부 정적) | 702,944 B (약 10배) |
| mycalDynamic | libmycal.so 공유 링크 | 실행 시 동적 링커가 .so를 찾아야 동작 |

## 7. 시행착오와 해결

| 문제 | 원인 | 해결 |
|---|---|---|
| `cannot find 1.2: No such file or directory` | `lib/libmycal.so 1.2`로 점 대신 띄어 써서 파일 2개로 인식 | `lib/libmycal.so.1.2`로 붙여 씀 |
| 빌드는 되는데 실행 시 `libmycal.so.1: cannot open shared object file` | 동적 링커는 기본 폴더(/lib, /usr/lib)만 찾아서 내 lib 폴더를 모름 | `LD_LIBRARY_PATH`에 폴더 추가(export), 또는 /etc/ld.so.conf에 추가 후 `sudo ldconfig` |
| `main.c: No such file or directory` | 라이브러리를 만들고 `cd ..`를 하지 않아 lib 폴더 안에서 빌드함 | 프롬프트의 현재 위치 확인 후 `cd ..` |
| `make app`으로 만든 파일이 실행되지 않음 | 실행 파일을 `ar`로 만들려 함 (ar는 라이브러리 묶음 도구) | `$(CC) -o mycalStatic2 main.o -Llib -lmycal`로 링크 |

## 8. 배운 점

- 정적 라이브러리(.a)는 링크할 때 실행 파일에 복사되고, 공유 라이브러리(.so)는 실행할 때 동적 링커가 soname으로 찾아 연결한다는 차이를 직접 확인했습니다.
- Makefile에서 `lib`처럼 폴더와 이름이 같은 타겟은 `.PHONY`로 지정해야 한다는 것을 배웠습니다.
- 에러 메시지의 단어(`cannot find`, `No such file`)를 읽고 원인을 좁혀 가는 습관이 생겼습니다.
