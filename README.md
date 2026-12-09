# util-lib/.github

`util-lib` Organization의 소개 페이지와 관리 스크립트.

- [`profile/README.md`](profile/README.md): Organization 첫 화면에 표시되는 목록
- [`scripts/repos.txt`](scripts/repos.txt): 포크할 원본 레포 목록 (한 줄에 하나)
- [`scripts/fork-all.sh`](scripts/fork-all.sh): 목록의 레포 중 아직 없는 것만 포크
- [`scripts/move-fork.sh`](scripts/move-fork.sh): 개인 계정에 있는 포크를 조직으로 이전
- [`scripts/sync-forks.sh`](scripts/sync-forks.sh): 모든 포크를 원본과 동기화
- [`scripts/check-list.sh`](scripts/check-list.sh): 조직의 포크와 `repos.txt`·`profile/README.md`가 일치하는지 검사

## 유틸 추가하기

스타만 해 둔 레포:

1. `scripts/repos.txt`에 `소유자/레포` 한 줄 추가 (포크 이름을 바꾸려면 뒤에 한 칸 띄우고 이름을 적음. 예: `LibreOffice/core libreoffice-core`)
2. `scripts/fork-all.sh` 실행
3. `profile/README.md` 표에 한 줄 추가 후 커밋

이미 개인 계정에 포크해 둔 레포는 `scripts/move-fork.sh 레포이름`으로 옮긴 뒤 위 1·3번만 진행. 이전해도 포크 관계와 커밋은 그대로 유지되고, 예전 주소는 새 주소로 자동 연결됨.

## 동기화

```bash
scripts/sync-forks.sh
```

GitHub CLI(`gh`) 로그인 필요. 포크에 직접 커밋한 내용이 원본과 충돌하면 그 레포는 건너뛰고 목록만 출력.

## 목록 검사

`.github/workflows/check-list.yml`이 PR·`main` 푸시 때와 매일 08:37 KST에 `scripts/check-list.sh`를 돌려, 조직의 포크와 `scripts/repos.txt`·`profile/README.md`가 어긋나면 실패. 포크를 만들거나 옮긴 뒤 목록 수정을 잊으면 다음 날 아침 실패 메일이 옴.

```bash
scripts/check-list.sh
```

공개 저장소에 60일 동안 커밋이 없으면 예약 실행이 꺼지므로, 메일이 오면 Actions 탭에서 다시 켬.
