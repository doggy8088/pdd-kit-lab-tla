# PDD Kit 動手實驗室：TLA+ 與重複退款

顧客連按兩次退款，會退一次還是兩次？每個函式單獨看都正確，錯誤可能來自執行的順序。這個實驗室帶你用 **TLA+ 描述退款流程**，讓工具找出錯誤的順序，再回頭修正真正的程式。

- **2 個單元、6 個步驟**，約 35 分鐘。
- **每個步驟都有一個 commit 和一個 tag**，隨時可以切換過去動手做，或直接看結果。
- 不需要學過 TLA+。模型只有 30 行左右，每一步都有說明。

> 這是社群製作的繁體中文教材，和 GitHub Next、Microsoft Research 沒有隸屬關係。[PDD Kit](https://github.com/githubnext/pdd-kit) 是研究原型，更新很快。本實驗室以 0.0.18 版實測，日期為 2026-12-26。

## 你會學到

- 用狀態與動作描述一個流程。
- 用不變量寫出「永遠不能發生的事」。
- 讀懂 TLC 的反例，還原出錯的順序。
- 把反例改寫成測試，再用資料庫的條件式更新修正程式。

## 開始之前

### 需要準備

| 項目 | 說明 |
| --- | --- |
| 作業系統 | macOS、Linux 或 Windows |
| [Node.js](https://nodejs.org) | 24 版。單元 02 使用內建的 `node:sqlite` |
| Git | 2.23 以上，才有 `git switch` |
| 磁碟空間 | 約 200 MB，用於 TLC 與 Java |

不需要自己安裝 Java，PDD Kit 會下載執行 TLC 需要的版本。

### 安裝

1. 安裝 PDD Kit 0.0.18。`--minimal` 表示只安裝指令，不修改任何 AI 代理人的設定。

   ```sh
   curl -fsSL https://raw.githubusercontent.com/githubnext/pdd-kit/main/scripts/install.sh | bash -s -- --version 0.0.18 --minimal
   ```

   Windows PowerShell：

   ```powershell
   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/githubnext/pdd-kit/main/scripts/install.ps1))) -Version 0.0.18 -Minimal
   ```

2. 開啟新的終端機，安裝 TLC：

   ```sh
   pdd-kit --version
   pdd-kit tool tla install
   ```

## 快速開始

```sh
git clone https://github.com/doggy8088/pdd-kit-lab-tla.git
cd pdd-kit-lab-tla
git switch --detach step-0-start
pdd-kit tool tla tlc Refund.tla
```

看到 `UNCHECKED` 是正確的結果：模型可以執行，但還沒有指定要檢查的規則。

## 切換步驟

每個步驟都是一個 commit，也都有一個 tag。**某一步的 tag，就是那一步完成後的樣子。**

| 你想做的事 | 指令 |
| --- | --- |
| 列出全部步驟 | `git tag -n1` |
| 看某一步完成後的結果 | `git switch --detach step-1-add-invariant` |
| 從某一步開始自己做 | `git switch -c my-work step-0-start` |
| 對照自己的程式與解答 | `git diff step-1-add-invariant -- Refund.tla Refund.cfg src` |
| 看這一步改了什麼、為什麼 | `git show step-1-add-invariant` |
| 回到最完整的版本 | `git switch main` |

如果你改過檔案，Git 會拒絕切換。先把修改收起來，再切換一次：

```sh
git stash -u
git switch --detach step-1-add-invariant
```

之後用 `git stash pop` 可以取回修改。確定不要這些修改時，改用 `git switch --discard-changes --detach step-1-add-invariant`。

## 步驟總覽

| Tag | 完成的內容 | 預期結果 |
| --- | --- | --- |
| **01 用模型找出重複退款** | | |
| [`step-0-start`](https://github.com/doggy8088/pdd-kit-lab-tla/tree/step-0-start) | 起點，沒有規則的退款模型 | UNCHECKED（預期失敗） |
| [`step-1-add-invariant`](https://github.com/doggy8088/pdd-kit-lab-tla/tree/step-1-add-invariant) | 指定規則，找到重複退款 | COUNTEREXAMPLE（預期失敗） |
| [`step-2-atomic-refund`](https://github.com/doggy8088/pdd-kit-lab-tla/tree/step-2-atomic-refund) | 把檢查與扣款合成一步 | PASS |
| [`step-3-more-cases`](https://github.com/doggy8088/pdd-kit-lab-tla/tree/step-3-more-cases) | 加入部分退款與拒絕 | PASS |
| **02 讓程式照著模型走** | | |
| [`step-4-replay-in-code`](https://github.com/doggy8088/pdd-kit-lab-tla/tree/step-4-replay-in-code) | 在程式裡重現反例 | 1 個測試失敗：實際退了 200 元（預期失敗） |
| [`step-5-conditional-update`](https://github.com/doggy8088/pdd-kit-lab-tla/tree/step-5-conditional-update) | 用條件式更新避免重複退款 | 2 個測試通過<br>PASS |

「預期失敗」的步驟是刻意停在失敗的狀態，讓你練習閱讀工具的訊息。

## 看懂模型的語法

| 寫法 | 讀法 |
| --- | --- |
| `x = 1` | 目前的 `x` 是 1 |
| `x' = x + 1` | 這一步之後，`x` 增加 1 |
| `` /\ `` | 而且，全部都要成立 |
| `` \/ `` | 或者，其中一個成立 |
| `\E r \in Requests : …` | 從 `Requests` 裡任選一個 `r` |
| `[state EXCEPT ![r] = "done"]` | 只把 `r` 的狀態改成 `done`，其他不變 |
| `UNCHANGED <<x, y>>` | `x` 和 `y` 維持原值 |
| `\* …` | 註解 |

模型有三個變數：`remaining` 是剩餘可退金額，`paidOut` 是已經退出去的金額，`state` 記錄每個請求的狀態。

## 動手實作

以下的輸出都來自實際執行，已省略 TLC 的統計資訊。

### 單元 01：用模型找出重複退款（約 20 分鐘）

顧客付了 100 元，連按兩次「退款 100 元」。每個請求都會先檢查餘額，再扣款。**兩個請求交錯執行時，會退多少錢？** TLA+ 描述流程，TLC 會走過所有可能的順序。

#### `step-0-start`：起點，沒有規則的退款模型

切換到這一步，再開始這個單元：

```sh
git switch --detach step-0-start
```

執行：

```sh
pdd-kit tool tla tlc Refund.tla
```

預期結果：`UNCHECKED`（失敗是這一步的正確結果）

```text
UNCHECKED, never proven:
  - the configuration names no invariant and no property and deadlock checking is off, so TLC checked nothing
```

TLC 能夠執行，但回報 `UNCHECKED`：設定檔沒有指定任何規則，所以什麼都沒有檢查。`Refund.tla` 最後一行其實已經定義了 `NeverOverRefund`，只是還沒有要求 TLC 檢查它。

#### `step-1-add-invariant`：指定規則，找到重複退款

從 `step-0-start` 開始動手：

1. 打開 `Refund.tla`，找到最後的 `NeverOverRefund`，讀懂它的意思。
2. 在 `Refund.cfg` 的 `NEXT Next` 下一行加上 `INVARIANT NeverOverRefund`。
3. 執行 TLC，照著它列出的步驟，在紙上畫出兩個請求的順序。

執行：

```sh
pdd-kit tool tla tlc Refund.tla
```

預期結果：`COUNTEREXAMPLE`（失敗是這一步的正確結果）

```text
COUNTEREXAMPLE: invariant NeverOverRefund is violated, by this trace:
  1. Initial predicate: state = [A |-> "new", B |-> "new"], paidOut = 0, remaining = 100
  2. Check (line 15, col 3 to line 18, col 37 of module Refund): state = [A |-> "checked", B |-> "new"], paidOut = 0, remaining = 100
  3. Check (line 15, col 3 to line 18, col 37 of module Refund): state = [A |-> "checked", B |-> "checked"], paidOut = 0, remaining = 100
  4. Pay (line 22, col 3 to line 25, col 42 of module Refund): state = [A |-> "done", B |-> "checked"], paidOut = 100, remaining = 0
  5. Pay (line 22, col 3 to line 25, col 42 of module Refund): state = [A |-> "done", B |-> "done"], paidOut = 200, remaining = 0
```

<details>
<summary>提示</summary>

`paidOut` 是已經退出去的總金額，`Balance` 是顧客付的金額。

</details>

<details>
<summary>參考解答與說明</summary>

`Refund.cfg`：

```diff
@@ -5,3 +5,4 @@
 INIT Init
 NEXT Next
+INVARIANT NeverOverRefund
 CHECK_DEADLOCK FALSE
```

反例有 5 個狀態：A 檢查、B 檢查、A 扣款、B 扣款。兩個請求檢查時餘額都還是 100 元，所以都通過了，最後退了 200 元。

[在 GitHub 上比較這一步的全部變更](https://github.com/doggy8088/pdd-kit-lab-tla/compare/step-0-start...step-1-add-invariant)

</details>

#### `step-2-atomic-refund`：把檢查與扣款合成一步

從 `step-1-add-invariant` 開始動手：

1. 在 `Refund.tla` 把 `Check` 與 `Pay` 合併成一個 `Refund(r)`。
2. 同一個步驟裡先確認餘額足夠，再更新 `paidOut`、`remaining` 與 `state`。
3. `Next` 改成只執行 `Refund(r)`，重新執行 TLC。

執行：

```sh
pdd-kit tool tla tlc Refund.tla
```

預期結果：`PASS`

```text
PASS: TLC explored all 3 distinct reachable states (3 generated, depth 2) and found no violation. This holds for the configuration's constants and constraints only.
```

<details>
<summary>提示</summary>

同一個動作裡用 `/\` 連接的條件，會同時成立，中間不會有其他請求插進來。

</details>

<details>
<summary>參考解答與說明</summary>

`Refund.tla`：

```diff
@@ -11,19 +11,13 @@
   /\ state = [r \in Requests |-> "new"]
 
-\* 先檢查餘額。
-Check(r) ==
+\* 檢查與扣款在同一步完成。
+Refund(r) ==
   /\ state[r] = "new"
   /\ Amount <= remaining
-  /\ state' = [state EXCEPT ![r] = "checked"]
-  /\ UNCHANGED <<remaining, paidOut>>
-
-\* 之後才扣款並退費。
-Pay(r) ==
-  /\ state[r] = "checked"
   /\ paidOut' = paidOut + Amount
-  /\ remaining' = IF remaining >= Amount THEN remaining - Amount ELSE 0
+  /\ remaining' = remaining - Amount
   /\ state' = [state EXCEPT ![r] = "done"]
 
-Next == \E r \in Requests : Check(r) \/ Pay(r)
+Next == \E r \in Requests : Refund(r)
 
 NeverOverRefund == paidOut <= Balance
```

TLC 走完全部 3 個狀態，沒有違反規則。結果也提醒：這只對設定檔裡的數字成立，所以下一步要擴大範圍。

[在 GitHub 上比較這一步的全部變更](https://github.com/doggy8088/pdd-kit-lab-tla/compare/step-1-add-invariant...step-2-atomic-refund)

</details>

#### `step-3-more-cases`：加入部分退款與拒絕

從 `step-2-atomic-refund` 開始動手：

1. 把固定的 `Amount` 改成一組金額 `Amounts`，讓每個請求可以退不同的金額。
2. 新增 `Reject`：餘額不足時拒絕，金額維持不變。
3. 新增第二條規則 `MoneyConserved`：剩餘金額加上已退金額，永遠等於已付金額。
4. 在設定檔改成三個請求，金額可以是 30、50 或 100。

執行：

```sh
pdd-kit tool tla tlc Refund.tla
```

預期結果：`PASS`

```text
PASS: TLC explored all 56 distinct reachable states (145 generated, depth 4) and found no violation. This holds for the configuration's constants and constraints only.
```

<details>
<summary>提示</summary>

`UNCHANGED <<remaining, paidOut>>` 表示這兩個變數維持原值。

</details>

<details>
<summary>參考解答與說明</summary>

`Refund.tla`：

```diff
@@ -2,5 +2,5 @@
 EXTENDS Naturals
 
-CONSTANTS Requests, Balance, Amount
+CONSTANTS Requests, Balance, Amounts
 
 VARIABLES remaining, paidOut, state
@@ -12,13 +12,23 @@
 
 \* 檢查與扣款在同一步完成。
-Refund(r) ==
+Refund(r, amount) ==
   /\ state[r] = "new"
-  /\ Amount <= remaining
-  /\ paidOut' = paidOut + Amount
-  /\ remaining' = remaining - Amount
+  /\ amount <= remaining
+  /\ paidOut' = paidOut + amount
+  /\ remaining' = remaining - amount
   /\ state' = [state EXCEPT ![r] = "done"]
 
-Next == \E r \in Requests : Refund(r)
+\* 餘額不足就拒絕，金額維持不變。
+Reject(r, amount) ==
+  /\ state[r] = "new"
+  /\ amount > remaining
+  /\ state' = [state EXCEPT ![r] = "rejected"]
+  /\ UNCHANGED <<remaining, paidOut>>
+
+Next == \E r \in Requests, amount \in Amounts : Refund(r, amount) \/ Reject(r, amount)
 
 NeverOverRefund == paidOut <= Balance
+
+\* 錢不會憑空出現或消失。
+MoneyConserved == remaining + paidOut = Balance
 ====
```

`Refund.cfg`：

```diff
@@ -1,8 +1,10 @@
 CONSTANTS
-  Requests = {"A", "B"}
+  Requests = {"A", "B", "C"}
   Balance = 100
-  Amount = 100
+  Amounts = {30, 50, 100}
 INIT Init
 NEXT Next
-INVARIANT NeverOverRefund
+INVARIANTS
+  NeverOverRefund
+  MoneyConserved
 CHECK_DEADLOCK FALSE
```

TLC 走完 56 個狀態，兩條規則都成立。請求數與金額種類增加時，狀態數會快速成長，所以通常從小的設定開始。

[在 GitHub 上比較這一步的全部變更](https://github.com/doggy8088/pdd-kit-lab-tla/compare/step-2-atomic-refund...step-3-more-cases)

</details>

### 單元 02：讓程式照著模型走（約 15 分鐘）

模型正確，不代表程式正確。這個單元用 Node.js 與 SQLite 寫出退款功能，**先重現反例，再套用模型的修正。**

#### `step-4-replay-in-code`：在程式裡重現反例

從 `step-3-more-cases` 開始動手：

1. 新增 `src/refund.mjs`，照著第 0 步的流程實作：查詢餘額、呼叫金流公司、更新已退金額。
2. 新增 `test/refund.test.mjs`，同時送出兩個退款請求，並預期只會退 100 元。
3. 執行測試，確認程式出現和模型相同的錯誤。

執行：

```sh
node --test test/refund.test.mjs
```

預期結果：1 個測試失敗：實際退了 200 元（失敗是這一步的正確結果）

```text
✖ 顧客連按兩次退款，只會退一次
✔ 可以分次退款，直到餘額用完
✖ 顧客連按兩次退款，只會退一次
  AssertionError [ERR_ASSERTION]: 實際退了 200 元
```

<details>
<summary>提示</summary>

用 `Promise.all` 同時送出兩個請求。`await gateway(amount)` 會讓出執行權，另一個請求就在這時候插進來。

</details>

<details>
<summary>參考解答與說明</summary>

`src/refund.mjs`（新檔案）：

```js
import { DatabaseSync } from 'node:sqlite';

/** 建立一筆已付款的訂單，已退金額從 0 開始。 */
export function openPayment(balance) {
  const db = new DatabaseSync(':memory:');
  db.exec('CREATE TABLE payment (balance INTEGER NOT NULL, refunded INTEGER NOT NULL)');
  db.prepare('INSERT INTO payment VALUES (?, 0)').run(balance);
  return db;
}

export const refundedOf = db => db.prepare('SELECT refunded FROM payment').get().refunded;

/** 退款：核准回傳 true，餘額不足回傳 false。gateway 代表呼叫金流公司。 */
export async function refund(db, amount, gateway) {
  // 對應模型的 Check：先檢查餘額。
  const { remaining } = db.prepare('SELECT balance - refunded AS remaining FROM payment').get();
  if (amount > remaining) return false;
  await gateway(amount);
  // 對應模型的 Pay：之後才扣款。
  db.prepare('UPDATE payment SET refunded = refunded + ?').run(amount);
  return true;
}
```

`test/refund.test.mjs`（新檔案）：

```js
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { openPayment, refund, refundedOf } from '../src/refund.mjs';

// 金流公司需要一點時間才會回應，另一個請求會在這段時間插進來。
const gateway = () => new Promise(resolve => setTimeout(resolve, 10));

test('顧客連按兩次退款，只會退一次', async () => {
  const db = openPayment(100);
  const answers = await Promise.all([refund(db, 100, gateway), refund(db, 100, gateway)]);
  assert.equal(refundedOf(db), 100, `實際退了 ${refundedOf(db)} 元`);
  assert.deepEqual(answers, [true, false]);
});

test('可以分次退款，直到餘額用完', async () => {
  const db = openPayment(100);
  assert.equal(await refund(db, 30, gateway), true);
  assert.equal(await refund(db, 100, gateway), false);
  assert.equal(await refund(db, 70, gateway), true);
  assert.equal(refundedOf(db), 100);
});
```

測試失敗，實際退了 200 元，和 TLC 的反例相同。分次退款的測試會通過，因為請求一個接一個執行時，問題不會出現。

[在 GitHub 上比較這一步的全部變更](https://github.com/doggy8088/pdd-kit-lab-tla/compare/step-3-more-cases...step-4-replay-in-code)

</details>

#### `step-5-conditional-update`：用條件式更新避免重複退款

從 `step-4-replay-in-code` 開始動手：

1. 把檢查與扣款合成一個 `UPDATE`，條件寫在 `WHERE`。
2. 用更新的筆數判斷是否核准。
3. 扣款成功之後，才呼叫金流公司。
4. 重新執行測試與 TLC。

執行：

```sh
node --test test/refund.test.mjs
pdd-kit tool tla tlc Refund.tla
```

預期結果：2 個測試通過，接著 `PASS`

```text
✔ 顧客連按兩次退款，只會退一次
✔ 可以分次退款，直到餘額用完

PASS: TLC explored all 56 distinct reachable states (145 generated, depth 4) and found no violation. This holds for the configuration's constants and constraints only.
```

<details>
<summary>提示</summary>

`run()` 會回傳 `changes`，代表更新了幾筆資料。0 筆就是餘額不足。

</details>

<details>
<summary>參考解答與說明</summary>

`src/refund.mjs`：

```diff
@@ -13,10 +13,11 @@
 /** 退款：核准回傳 true，餘額不足回傳 false。gateway 代表呼叫金流公司。 */
 export async function refund(db, amount, gateway) {
-  // 對應模型的 Check：先檢查餘額。
-  const { remaining } = db.prepare('SELECT balance - refunded AS remaining FROM payment').get();
-  if (amount > remaining) return false;
+  // 對應模型的 Refund：檢查與扣款在同一個 UPDATE 完成。
+  const { changes } = db
+    .prepare('UPDATE payment SET refunded = refunded + ? WHERE balance - refunded >= ?')
+    .run(amount, amount);
+  // 對應模型的 Reject：沒有更新任何資料，就是餘額不足。
+  if (changes === 0) return false;
   await gateway(amount);
-  // 對應模型的 Pay：之後才扣款。
-  db.prepare('UPDATE payment SET refunded = refunded + ?').run(amount);
   return true;
 }
```

兩個請求都執行同一個 `UPDATE`，資料庫會依序處理，第二個請求找不到足夠的餘額，更新 0 筆，因此被拒絕。這個版本先扣餘額再呼叫金流公司，如果金流公司回報失敗，還需要把餘額加回去。這一段留作延伸挑戰。

[在 GitHub 上比較這一步的全部變更](https://github.com/doggy8088/pdd-kit-lab-tla/compare/step-4-replay-in-code...step-5-conditional-update)

</details>

## 延伸挑戰

1. 在 `step-3-more-cases` 把請求改成四個，觀察狀態數量怎麼變化。
2. 金流公司回報失敗時，要把餘額加回去。先在模型新增 `Cancel` 動作，確認兩條規則仍然成立，再修改 `src/refund.mjs`。
3. 有人提議「在畫面上停用退款按鈕」就好。用模型說明這為什麼不夠。
4. 替另一個流程寫模型，例如最後一件商品同時被兩個人結帳。

## 檔案說明

| 路徑 | 內容 |
| --- | --- |
| `Refund.tla` | 退款流程的模型與規則 |
| `Refund.cfg` | 請求數量、金額，以及要檢查哪些規則 |
| `src/refund.mjs` | 使用 SQLite 的退款程式，從 `step-4-replay-in-code` 開始出現 |
| `test/refund.test.mjs` | 重現反例的測試，從 `step-4-replay-in-code` 開始出現 |
| `outputs/` | 每個步驟的實際輸出，檔名就是 tag 名稱 |
| `tools/verify-steps.mjs` | 重新驗證每個步驟的腳本 |

## 重新驗證全部步驟

```sh
node tools/verify-steps.mjs
```

腳本會在暫存資料夾裡逐一切換 tag，執行該步驟的指令，再比對結果，不會動到你的檔案。全部執行不到 1 分鐘。

## 疑難排解

**找不到 `pdd-kit`**
把 `~/.local/bin` 加入 `PATH`，再開啟新的終端機。

**TLC 回報 `UNCHECKED`**
`Refund.cfg` 沒有指定規則。在 `step-0-start` 這是預期的結果，其他步驟請檢查 `INVARIANT` 有沒有寫對。

**TLC 回報 `ERROR`**
通常是語法錯誤，訊息會附上行號。常見原因是 `/\` 沒有對齊，或漏寫了某個變數的下一個值。

**`node:sqlite` 無法載入**
Node.js 版本太舊，請改用 24 版。

## 測試環境與限制

- 全部步驟在 macOS（Apple 晶片）實測，沒有在 Windows 或 Linux 測試。
- `PASS` 只對設定檔裡的請求數與金額成立，不是對所有數量的證明。
- 模型與程式之間靠人對照。測試重現了一種順序，沒有檢查程式的所有執行順序。
- 範例使用單一程序與記憶體內的 SQLite。換成其他資料庫時，請確認它的交易隔離等級。

## 相關實驗室

- [pdd-kit-lab-rust](https://github.com/doggy8088/pdd-kit-lab-rust)：8 個單元，從寫規格到放進 CI，建議先做這一個。
- [pdd-kit-lab-typescript](https://github.com/doggy8088/pdd-kit-lab-typescript)：在 TypeScript 裡寫規格，用 LemmaScript 與 Lean 證明。

## 參考資料

- [PDD Kit 官方 repo](https://github.com/githubnext/pdd-kit)
- [PDD Kit：各語言的證明工具](https://github.com/githubnext/pdd-kit/blob/main/packages/core/docs/proof-backends.md)
- [TLA+ 官方網站](https://lamport.azurewebsites.net/tla/tla.html)
- [Learn TLA+](https://learntla.com/)
