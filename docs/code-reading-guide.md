# WordQuest Code Reading Guide

Muc tieu: giup doc code theo thu tu tu de den kho, khong bi roi khi vao `lib`.

## 1) Doc theo thu tu nay

1. Entry + khoi tao app
- lib/main.dart
- lib/app/app.dart

2. Router va luong dang nhap
- lib/core/routing/app_router.dart
- lib/features/auth/data/services/auth_service.dart

3. Man hinh chinh sau dang nhap
- lib/features/home/presentation/wordquest_home_screen.dart

4. Gameplay chinh
- lib/features/map/presentation/wordquest_map_screen.dart
- lib/features/battle/presentation/wordquest_battle_screen.dart
- lib/features/speed_run/presentation/wordquest_speed_run_screen.dart

5. Tang data + model (doc cuoi cung)
- lib/shared/data/*.dart
- lib/shared/models/*.dart

## 2) Ban do kien truc ngan gon

- core/
  - constants: cau hinh app + Supabase
  - routing: GoRouter + redirect auth/onboarding
  - services: Supabase bootstrap/client
  - theme/utils: giao dien va helper

- features/
  - auth: sign-in/sign-up/forgot-password/update-password + auth service
  - onboarding: setup ten/avatar/class
  - home: menu vao map/speed-run/profile
  - map: world map + unlock progression
  - battle: battle quiz + boss logic
  - speed_run: speed run 60s
  - profile: profile va lich su tran

- shared/
  - data: repository + riverpod providers
  - models: data model chung cho game/profile/world

## 3) Data flow thuc te (de nho)

UI Screen
-> Controller (Riverpod AsyncNotifier)
-> Repository
-> Supabase
-> tra ket qua ve State
-> UI render lai

Vi du:
- Battle UI: features/battle/presentation/wordquest_battle_screen.dart
- Battle state machine: features/battle/presentation/controllers/battle_controller.dart
- Luu session/answer: shared/data/quiz_session_repository.dart

## 4) Vi sao cam giac code roi

1. UI va logic game dang nam rat gan nhau trong mot so screen.
2. Onboarding co dau hieu trung lap (step3/step4) nen de nham.
3. Vua dung GoRouter (auth flow), vua dung Navigator push (feature flow) nen doc luong dieu huong kho.
4. Nhieu string text hardcode trong UI.

## 5) Cach doc nhanh moi ngay (15-30 phut)

1. Doc app_router.dart de biet user dang o nhom man hinh nao.
2. Chon 1 feature duy nhat (vi du battle), chi doc 3 file:
   - screen
   - controller
   - repository lien quan
3. Ghi lai 3 cau:
   - Input cua feature la gi?
   - State chinh la gi?
   - Ket qua duoc luu vao bang nao?

## 6) Refactor nhe de de doc hon (khong doi hanh vi)

P0 (nen lam som)
1. Sua trung lap onboarding step3/step4 va dat ten class/file ro rang.
2. Tach widget con trong battle/speed run screen (header, question card, choices, footer).
3. Chuan hoa dieu huong: ghi ro man nao dung GoRouter, man nao dung Navigator.

P1 (sau khi on dinh)
1. Tach scoring rules ra class rieng (battle/speed run).
2. Dua text UI vao file constants theo feature.
3. Them README nho cho tung feature folder.

P2 (ve sau)
1. Them test cho controller (battle/speed run/map).
2. Them typed error cho repository de UI hien thong diep gon hon.

## 7) Quy uoc khi tiep tuc code

- Moi feature moi nen co du 3 lop:
  - presentation (screen/controller)
  - data (repository/provider)
  - model (neu can)
- Moi file controller chi nen giu 1 state machine ro rang.
- Uu tien tach nho, khong refactor lon mot lan.
