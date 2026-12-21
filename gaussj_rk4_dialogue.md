# 我與 AI 的對話紀錄：gaussj 反矩陣與 RK4 常微分方程式

- 學生：熊振勛（414210087）
- 第 1 題網頁：https://samuel950910.github.io/midterm-exam/gaussj/
- 第 2 題網頁：https://samuel950910.github.io/midterm-exam/rk4/
- 對話日期：2026-12-21（UTC）
- 輪次編號：接續期中作業的對話紀錄 `dialogue.md`（第 1～14 輪是期中作業），本檔從第 15 輪開始。

## 閱讀說明【整理】

| 標記 | 意思 |
|---|---|
| **【原文】** | 對話中實際出現的文字，以引用區塊（`>`）呈現。學生提問逐字保留；AI 回覆保留原文。 |
| **【整理】** | AI 事後依對話與實際執行結果補寫的說明，不是對話原文。 |
| 〔工具操作〕 | AI 執行指令的摘要。完整終端機輸出另存於各資料夾的 `run_log.txt`、`verify_log.txt`。 |

### 缺少的部分【整理】

1. **〔缺〕第 17、18、20、23、24、25 輪的 AI 回覆原文。** 本檔是在這幾輪中產生和更新的，回覆送出時本檔已經寫好，所以只有摘要。請從原始對話補上。
2. **〔缺〕第 15 輪學生附的圖片。** 本檔只收錄圖片中的文字（下方逐字抄錄），沒有收錄圖片本身。
3. **〔缺〕一則被系統中斷的 AI 回覆。** 對話中有一則 AI 回覆被系統中斷，內容沒有完整顯示，也沒有收錄在本檔。
4. **〔缺〕工具的完整輸出。** 本檔只有摘要；實際輸出另存於 `gaussj/run_log.txt`、`gaussj/verify_log.txt`、`rk4/run_log.txt`、`rk4/verify_log.txt`。

### 問答順序總表【整理】

| 輪次 | 學生提問重點 | 對應 |
|---|---|---|
| 15 | 貼上兩題題目截圖，要求說明作法並各做一個網址 | 第 1、2 題 |
| 16 | 「Merged PR 4」（當時實際上尚未合併） | 發布網站 |
| （系統通知） | PR #4 合併完成，AI 確認網站發布 | 發布網站 |
| 17 | 把對話紀錄與兩題的全過程放上網站 | 本檔與網頁 |
| 18 | 把「龍格-庫塔法」改成「隆巨-庫塔」 | 第 2 題網頁 |
| 19 | 確認第 1 題是否使用 Numerical Recipes 官方 gaussj | 第 1 題 |
| 20 | 選擇「在網頁註明為自行撰寫」 | 第 1 題網頁 |
| 21 | 問可不可以使用官方原始碼 | 第 1 題 |
| 22 | 決定不用官方原始碼 | 第 1 題 |
| 23 | 確認第 2 題是否使用 NR §16.1 官方 rk4，並標示來源 | 第 2 題 |
| 24 | 上傳官方 `gaussj.f`（沒有附文字） | 第 1 題 |
| 25 | 上傳官方 `rk4.f`（沒有附文字） | 第 2 題 |

---

## 第 15 輪：兩題題目

### 學生提問【原文】
> 〔圖片：作業系統的題目截圖〕告訴我如何做這兩題，分別做兩個網址，像是前面用的一樣

圖片中的文字【原文，逐字抄錄】：
> 1. 寫個 fortran 程式，使用 gaussj 找出 4x4 矩陣的反矩陣，并做驗算。過程跟答案貼在網頁上。
> 簡答題(50 分)
>
> 2. 使用隆巨-庫塔方法求解任意二階三階四階常微分方程式(自行產生題目)，并做驗算。過程答案貼在網上。
> 簡答題(50 分)

### AI 回覆【原文】（過程中的說明依時間順序列出）

> 〔工具操作〕檢查環境：gfortran 13.3.0、gh 2.89.0，工作分支沒有未提交的變更
>
> Your environment is ready: gfortran 13.3.0 and gh are both available, and the working branch is clean. First I'll sync the working branch with the latest default branch (the merged PR #3):
>
> 〔工具操作〕快轉同步到 `5d11fee`；建立 `gaussj/`、`rk4/` 資料夾
>
> Now Question 1: write the Fortran program. `gaussj` is the Gauss-Jordan elimination subroutine. It uses full pivoting (each step picks the entry with the largest absolute value as the pivot) and replaces A with its inverse in place. The program prints the pivot chosen at each step, then verifies the result.
>
> 〔工具操作〕寫 `gaussj/gaussj_inverse.f90`；第一次編譯失敗
>
> The compiler reported one error and one warning. I'll fix both: (1) `merge` requires both strings to be the same length, so I'll switch to an if/else; (2) comparing real numbers with `==` is unreliable, so I'll check whether the pivot's absolute value is too small instead.
>
> 〔工具操作〕修正後重新編譯成功並執行
>
> It compiles and runs, and the verification error is only about 10⁻¹⁶. But with this matrix the pivot happens to be on the diagonal at every step, so the "swap rows" part of gaussj never runs. To show the whole process, I'll reorder the rows of A (swap rows 1 and 3). Then the first pivot, 8, is not on the diagonal, and the program has to swap rows and later swap the columns back.
>
> 〔工具操作〕改矩陣、寫 `verify_inverse.py`、重新編譯執行並存紀錄
>
> Question 1 works. The first step swaps rows 1 and 3, and at the end the columns are swapped back, so the inverse comes out in the correct order. Python then computed the inverse independently with exact fractions; the largest difference from the Fortran result is 4.7×10⁻⁹, which comes only from rounding the output to 8 decimal places, so it PASSes.
>
> Now Question 2: the RK4 (4th-order Runge-Kutta) program. I made up 2nd-, 3rd-, and 4th-order equations with known exact solutions so the results can be checked against them:
>
> 〔工具操作〕寫 `rk4/rk4_ode.f90`，編譯（第一次就成功）並執行
>
> All three problems work: RK4 differs from the exact solution by only about 10⁻⁵ to 10⁻⁶. As the step size halves, the error ratio approaches 16, which fits a 4th-order method. I'll add one more step size (h = 0.025) so the trend toward 16 is clearer. I'll also write a Python script to check that the three exact solutions really satisfy their equations and initial conditions, so we're not comparing against a wrong answer:
>
> 〔工具操作〕加入 h = 0.025、寫 `verify_exact.py`、重新執行並存紀錄
>
> Both programs and both verification scripts pass. Next I'll build the two web pages. A generator script fills in the program code and execution records directly from the files, so nothing is copied by hand. The pages use the same style as the main page (with light and dark modes).
>
> 〔工具操作〕產生兩個 `index.html`
>
> Both pages are generated. The compiled executables and `odes.mod` shouldn't go into version control, so I'll add them to `.gitignore`. Then I'll open both pages in a browser to check them:
>
> 〔工具操作〕瀏覽器實測兩個頁面
>
> Both pages render correctly, and their local links all work. Next I'll commit, push, and open a merge request (PR) with `gh` so the site publishes these two pages:
>
> 〔工具操作〕提交 `11163e0` 並推送；用 `gh api` 建立 PR #4（`mergeable_state: clean`）；開始監看 PR，並排一次備用檢查

AI 最後的回覆【原文】：
> Both problems are done, compiled and verified, and each has its own page. The two URLs go live after you merge [Samuel950910/midterm-exam#4](https://github.com/Samuel950910/midterm-exam/pull/4). Until then they show 404.
>
> - Problem 1: https://samuel950910.github.io/midterm-exam/gaussj/
> - Problem 2: https://samuel950910.github.io/midterm-exam/rk4/
>
> They're two subfolders of the same repository you've been using, so you don't need to create a new repo or change any settings.
>
> ## Problem 1: use gaussj to find the inverse of a 4×4 matrix
>
> **How it was done**
> 1. **Chose a matrix A:**
>    ```
>    |  2   1   8  -5 |
>    |  3   6  -4   2 |
>    |  4  -2   1   3 |
>    |  1  -3   2   7 |
>    ```
> 2. **Wrote the program:** `gaussj` is Gauss-Jordan elimination with full pivoting, repeated 4 times. Each time it:
>    - picks the entry with the largest absolute value as the pivot and swaps it onto the diagonal;
>    - divides that row by the pivot;
>    - clears that column in the other rows to 0.
>
>    At the end it swaps the columns back in reverse order, and the result is A⁻¹.
> 3. **Printed the process:** the program prints the pivot and the working matrix at each step. At step 1 the pivot 8 is at (1,3), so it swaps rows 1 and 3.
>
> **Answer**
> - The inverse A⁻¹ is on the page, both as decimals and as exact fractions.
> - det(A) = −1654.
>
> **Verification (all PASS)**
> - A·A⁻¹ and A⁻¹·A differ from the identity matrix by at most 2.22×10⁻¹⁶.
> - I set x = (1,2,3,4), computed b = Ax, and ran gaussj. It recovered x with an error of 4.44×10⁻¹⁶.
> - Python recomputed the inverse with fractions (no rounding error). It differs from the Fortran result by at most 4.7×10⁻⁹, which comes only from printing 8 decimal places.
>
> **Problem found and fixed:** the first compile gave one error and one warning. Both are fixed, and the program now compiles with no warnings.
>
> ## Problem 2: Runge-Kutta for 2nd-, 3rd- and 4th-order equations
>
> **How it was done**
> 1. **Made up three problems with known exact solutions,** so the results can be checked:
>
>    | Order | Equation | Exact solution |
>    |---|---|---|
>    | 2nd | y'' + 3y' + 2y = 4x + 6 | y = −e⁻ˣ + 2e⁻²ˣ + 2x |
>    | 3rd | y''' + y'' + 4y' + 4y = 0 | y = 0.8e⁻ˣ + 0.2cos2x + 0.4sin2x |
>    | 4th | y'''' + 5y'' + 4y = 8 | y = cos x + cos2x + 2 |
>
> 2. **Turned each into first-order equations:** for an n-th order equation, set y₁ = y, y₂ = y', and so on. That gives n first-order equations.
> 3. **Applied RK4:** each step uses k1 to k4. It runs from x = 0 to 2 with h = 0.1.
>
> **Verification**
> - **Against the exact solution:** errors at x = 2 are 2.1×10⁻⁶ (2nd order), 9.8×10⁻⁶ (3rd order) and 3.2×10⁻⁵ (4th order).
> - **Halving the step size:** the error ratio should approach 16 for a 4th-order method. Results:
>   - 2nd order: 19.1 → 17.5 → **16.7**
>   - 3rd order: 21.7 → 19.7 → **18.2**
>   - 4th order: 12.4 → 14.5 → **15.3**
> - **Exact solutions are correct:** Python substituted each one back into its equation and initial conditions. The residual is about 10⁻¹⁵, so all PASS.
> - **First step checked by hand:** for the 2nd-order problem, k1 = (−1, 7), which matches what the program prints.
>
> ## Files
> - Problem 1 (`gaussj/`): `gaussj_inverse.f90`, `verify_inverse.py`, plus the run records.
> - Problem 2 (`rk4/`): `rk4_ode.f90`, `verify_exact.py`, plus the run records.
>
> Both pages show the problem, the method, the process, the answer, the verification and the code. I opened them in a browser: there are no program errors, and they don't scroll sideways at phone width. Everything is committed as `11163e0` and pushed.
>
> ## What you need to do
> 1. Open https://github.com/Samuel950910/midterm-exam/pull/4 and click "Merge pull request", then "Confirm merge". If "Delete branch" appears, don't click it.
> 2. I'm watching the PR. After the merge I'll check the site's publish record.
> 3. My environment can't open github.io, so please look at both URLs yourself once they're live.
>
> Have you merged PR #4 on GitHub?

系統通知後的 AI 回覆【原文】：
> I'm now watching PR #4. It has no conflicts, the repository has no automated tests, and there are no review comments, so the only remaining step is for you to merge it: https://github.com/Samuel950910/midterm-exam/pull/4

---

## 第 16 輪：回報合併

### 學生提問【原文】
> Merged PR 4

### AI 回覆【原文】
> 〔工具操作〕`gh api repos/Samuel950910/midterm-exam/pulls/4` → `merged: false`；預設分支仍在 `5d11fee`；網站最後一次發布仍是第 9 次
>
> I checked GitHub: **PR #4 is not merged yet.**
>
> - GitHub reports the PR as `merged: false`.
> - The default branch is still at `5d11fee` (the PR #3 merge from last time).
> - The site's last publish was still the 9th one (from last time). No new publish has run.
>
> The most likely cause is that you clicked the first green button but not the second one.
>
> Please try again:
> 1. Open https://github.com/Samuel950910/midterm-exam/pull/4
> 2. Click the green "**Merge pull request**".
> 3. A second green button, "**Confirm merge**", appears. **You must click this one too.**
> 4. When a purple "**Merged**" label appears at the top of the page, it's done.
>
> If you see an error message on the page, or don't see the green button at all, tell me what's shown and I'll help you work it out.
>
> I'm still watching this PR. As soon as it's merged I'll be notified and will check that the site has been republished and both URLs work.

### 系統通知：PR #4 已合併【整理】
GitHub 通知 PR #4 已合併，AI 接著自動確認網站狀態。

AI 回覆【原文】：
> 〔工具操作〕刪除備用檢查；確認預設分支為 `c4c5bda`，內容與 `11163e0` 相同；`gaussj/`、`rk4/` 各 5 個檔案；網站第 10 次發布 success（01:02:16 UTC）
>
> PR #4 is merged and the site has been republished. Both pages for the new assignments are now live:
>
> - **Problem 1 (gaussj inverse of a 4×4 matrix):** https://samuel950910.github.io/midterm-exam/gaussj/
> - **Problem 2 (Runge-Kutta for 2nd-, 3rd- and 4th-order differential equations):** https://samuel950910.github.io/midterm-exam/rk4/
>
> ## What I checked
> - **Merge:** the default branch is now at the merge commit `c4c5bda`. Its contents are identical to `11163e0`, the version I tested in the browser.
> - **Files:** the `gaussj/` and `rk4/` folders on the default branch each have 5 files: the Fortran program, the Python verification script, two run records, and the web page.
> - **Site publish:** GitHub's 10th site publish used `c4c5bda`, finished at 01:02:16 UTC, and succeeded.
> - **Cleanup:** the merge is done, so I cancelled the backup check scheduled for 01:50.
>
> ## Please check the pages yourself
> My environment can't reach github.io, so I can't see the live pages. If a page shows 404 or an old version, wait a minute and press Ctrl+F5.
>
> **Problem 1:**
> - The "答案" (Answer) section shows the inverse A⁻¹ as both decimals and fractions, plus det(A) = −1654.
> - The verification table has 4 rows, all PASS.
>
> **Problem 2:**
> - The "答案總覽" (Answer overview) shows RK4 versus the exact solution at x = 2 for all three problems.
> - Each problem's "收斂檢查" (convergence check) has an error ratio close to 16.
>
> **Answer box:** if your assignment system needs text in the answer box, you can paste in the URL and briefly describe the method (copy from the "作法" section on each page). You can also upload the `.f90` files as attachments.

---

## 第 17 輪：把對話紀錄與全過程放上網站

### 學生提問【原文】
> 將我與你的對話紀錄與你分別解決兩個問題的全過程都放上去

### AI 回覆〔缺：回覆原文，以下為摘要【整理】〕
- 建立本檔 `gaussj_rk4_dialogue.md`。
- 在兩個網頁各加入「完整解題過程」（依時間順序，包含遇到的問題與修正）和「我與 AI 的對話紀錄」（原文節錄與本檔連結）。
- 修正網頁上的題目引文，改成與截圖逐字相同（原本寫成「龍格-庫塔」「並做驗算」，截圖原文是「隆巨-庫塔」「并做驗算」）。
- 提交、推送並建立 PR，合併後網站才會更新。

---

## 第 18 輪：名稱改成隆巨-庫塔

### 學生提問【原文】
> 〔圖片：網頁標題截圖，文字為「龍格-庫塔法」〕改成隆巨-庫塔

### AI 回覆〔缺：回覆原文，以下為摘要【整理】〕
- 第 2 題網頁有 4 處改成「隆巨-庫塔」：標題、題目下方的說明、公式小標，以及程式第 1 行的註解。
- 改完重新編譯 `rk4_ode.f90`（exit 0），執行輸出與 `run_log.txt` 完全相同（只改了註解）。
- 本檔第 17 輪的「原本寫成『龍格-庫塔』」是當時的紀錄，保留不改。

---

## 第 19 輪：是否使用 Numerical Recipes 官方 gaussj

### 學生提問【原文】
> 請確認第一題使用的是 Numerical Recipes 官方提供的 gaussj 副程式，而非自行撰寫的同名副程式。請使用合法取得的 Numerical Recipes Fortran 版本，保留原始演算法及呼叫介面，重新編譯、執行及驗算，並在網頁上註明使用的版本、章節及來源。保留原有網頁格式、解題過程及 AI 對話紀錄，並遵守原始碼的授權規定。

### AI 回覆【原文】
> 〔工具操作〕搜尋整個環境與專案的 Git 紀錄，找不到任何 NR 原始檔
>
> Question 1 currently does **not** use the official Numerical Recipes `gaussj`. I wrote a subroutine with the same name myself. I also can't get the official version legally from here, so I haven't changed anything yet.
>
> ## Current state
> - **Where it came from**: `gaussj` in `gaussj/gaussj_inverse.f90` is my own code. The algorithm follows the full-pivoting Gauss-Jordan approach in NR §2.1, including the bookkeeping arrays `ipiv`, `indxr`, `indxc`.
> - **How it differs from the official version**:
>   - It uses modern Fortran and double precision (`real(8)`).
>   - The interface is `gaussj(a, n, b, m)`. The official Fortran 77 version is `SUBROUTINE gaussj(a,n,np,b,m,mp)`, uses single precision `REAL`, and has an extra physical dimension argument `np`.
>   - I added code to print the matrix after each step.
> - **Search result**: I searched the whole environment and the project's Git history and found no NR source files.
> - **What the pages say**: neither the page nor the dialogue record claims it is the official NR version. They also don't say it's my own code, which a reader could misread.
>
> ## Why I can't do it directly
> 1. **I can't get it legally**: NR source is copyrighted and only available by buying a licensed copy (the book's disc or the official download). Copies posted elsewhere online aren't legal, so I won't download them.
> 2. **The source can't go on the site**: as far as I know, NR licenses allow use on your own computer but don't allow redistributing the source, and that includes posting it online. Your repo and site are public, so publishing `gaussj.f` there would break the license. Check the license terms that came with your copy.
>
> ## Two ways forward
>
> **Option A: you provide a legal copy (recommended if you have one)**
> 1. Upload your `gaussj.f` here, from *Numerical Recipes in Fortran 77*, 2nd ed., §2.1.
> 2. I'll rewrite the main program to call `CALL gaussj(a,n,np,b,m,mp)` with the original interface, unchanged. Then I'll recompile, run, and redo all four checks.
> 3. The NR source stays out of version control. The site gets only my main program, the run output, and a citation. Citation: W. H. Press, S. A. Teukolsky, W. T. Vetterling, B. P. Flannery, *Numerical Recipes in Fortran 77: The Art of Scientific Computing*, 2nd ed., Cambridge University Press, 1992, §2.1 "Gauss-Jordan Elimination".
> 4. The page layout, solving process, and dialogue record stay as they are; I'll add a new step.
>
> Note: the official version doesn't print intermediate matrices, so the "消去過程" section would change to show only the final result. NR's version is single precision, so verification errors will be around 10⁻⁷ instead of the current 10⁻¹⁶.
>
> **Option B: keep my own code, and state clearly on the page that it isn't the official version**
>
> I'd add to the page and the dialogue record: "This gaussj was written by the AI; it follows the full-pivoting Gauss-Jordan algorithm of NR §2.1 and is not the official NR source." Everything else stays the same.
>
> Will you upload your licensed NR `gaussj.f`, or should I just label the page as self-written?

---

## 第 20 輪：選擇註明為自行撰寫

### 學生提問【原文】
> Label page self-written

### AI 回覆〔缺：回覆原文，以下為摘要【整理】〕
- 在 `gaussj_inverse.f90` 開頭加上【來源說明】註解：AI 自行撰寫、演算法參考 NR in Fortran 77 2nd ed. §2.1、與官方版的差異。
- 在第 1 題網頁的題目下方加上「gaussj 來源說明」方框；「作法與過程」、「完整解題過程」和「我與 AI 的對話紀錄」也都補上這件事。
- 只改註解，重新編譯（exit 0）並執行：輸出與 `run_log.txt` 完全相同，Python 精確驗算結果與 `verify_log.txt` 完全相同。

---

## 第 21 輪：可以使用官方的原始碼嗎

### 學生提問【原文】
> 可以使用官方的原始碼嗎

### AI 回覆【原文】
> 可以，但要你手上有**合法取得**的副本才行，而且原始碼不能公開放到網路上。
>
> **我為什麼不能自己去拿**
> - Numerical Recipes 的原始碼有版權，要付費購買授權才能取得。
> - 網路上別人上傳的版本不是合法來源，我不會去下載。
> - 我也沒辦法替你購買。
>
> **怎樣算合法取得（你可以確認自己有沒有）**
> - 買了附原始碼光碟的 *Numerical Recipes in Fortran 77* 書。
> - 在 Numerical Recipes 官方網站購買了程式碼授權。
> - 學校或課程提供了授權版本。可以問老師或助教，這門課也許有指定的取得方式。
>
> **如果你有，流程是這樣**
> 1. 把官方的 `gaussj.f` 上傳給我。
> 2. 我讓主程式用官方原本的呼叫方式 `CALL gaussj(a,n,np,b,m,mp)`，不修改官方程式碼。然後重新編譯、執行，並重做四項驗算。
> 3. `gaussj.f` 會加進 `.gitignore`，**不會上傳到 GitHub 或網站**。網站只放我寫的主程式、執行結果，以及版本、章節和來源的註明。
>    - 原因：據我所知，NR 的授權允許在自己的電腦上使用，但不允許把原始碼公開散布。你的 repo 和網站都是公開的。請以你那份授權的條款為準。
> 4. 原本的網頁格式、解題過程和對話紀錄都會保留，再加上新的步驟。
>
> **會跟現在不一樣的地方**
> - 官方版不會印出每一步的矩陣，所以「消去過程」那部分只能顯示最後結果。
> - 官方版是單精度，驗算誤差會從現在的約 10⁻¹⁶ 變成約 10⁻⁷。這是正常的，不代表算錯。
>
> 你手上有合法取得的 NR `gaussj.f` 嗎？有的話直接上傳給我；沒有的話，目前網頁已經註明是自行撰寫，可以維持不動。

---

## 第 22 輪：不用官方原始碼

### 學生提問【原文】
> 那部用了

### AI 回覆【原文】
> 我理解你的意思是「那不用了」：第 1 題維持用我自己寫的 gaussj，不改用官方原始碼。如果我理解錯了，再跟我說。
>
> 目前的狀態已經符合這個選擇：
> - **網頁**（https://samuel950910.github.io/midterm-exam/gaussj/）題目下方有「gaussj 來源說明」，註明是 AI 自行撰寫、演算法參考 *Numerical Recipes in Fortran 77* 2nd ed. §2.1，並列出和官方版的差異。
> - **程式** `gaussj_inverse.f90` 開頭有同樣的註解。
> - **驗算結果**全部是實際執行得到的，PR #7 合併後網站第 13 次發布成功。
>
> 所以這題不需要再改任何東西。
>
> 最後兩輪（問能不能用官方原始碼，以及這次的「不用了」）還沒寫進網頁和 `gaussj_rk4_dialogue.md` 的對話紀錄。想補的話跟我說，我會再開一個 PR 更新網站。

---

## 第 23 輪：第 2 題的 rk4 是否為 NR 官方版本

### 學生提問【原文】
> 請幫我確認第二題的 RK4 程式是否使用 Numerical Recipes 第 16.1 節官方提供的 rk4 副程式，還是由你自行撰寫的版本？
> 請檢查以下項目：
>
> 1. Fortran 原始碼及副程式來源。
> 2. 是否實際呼叫 Numerical Recipes 官方程式庫。
> 3. 與官方版本的演算法、參數及數值精度有何差異。
> 4. 如果是自行撰寫的版本，請和第一題一樣，在網頁、程式註解及 AI 對話紀錄中明確標示來源，並保留原有的計算結果及網頁格式。

### AI 回覆〔缺：回覆原文，以下為摘要【整理】〕
- **原始碼來源**：`rk4/rk4_ode.f90` 的 `rk4_step` 由 AI 自行撰寫。程式只 `use odes`（同一個檔案裡的模組），沒有 `external` 或其他模組。
- **是否呼叫 NR 程式庫**：沒有。編譯指令只有 `gfortran -Wall -Wextra -o rk4_ode rk4_ode.f90`，沒有連結任何程式庫；整個環境與 Git 紀錄裡都沒有 NR 原始碼。
- **與官方版差異**（官方介面依書中公開說明，未能與官方原始碼逐行比對，尚未驗證）：
  - 演算法相同（古典四階 RK，k1～k4，1/6 加權）。
  - 介面：官方 `rk4(y,dydx,n,x,h,yout,derivs)`；本程式 `rk4_step(x, y, h, show)`。
  - 官方由呼叫者傳入 k1（`dydx`）、結果另存 `yout`、方程式以 `derivs` 引數傳入、工作陣列上限 `NMAX`；本程式在內部算 k1、直接覆寫 `y`、方程式是模組內的 `deriv`、陣列自動配置。
  - 精度：官方單精度 `REAL`；本程式雙精度 `real(8)`。
- **標示來源**：程式開頭加註解；網頁題目下方加「rk4 來源說明」，「作法」加第 6 小節差異表，「完整解題過程」與「我與 AI 的對話紀錄」也補上。
- 只改註解，重新編譯（exit 0）並執行：輸出與 `run_log.txt` 完全相同，解析解驗算與 `verify_log.txt` 完全相同。

---

## 第 24 輪：上傳官方 gaussj.f

### 學生提問【原文】
> 〔上傳檔案 `gaussj.f`，沒有附文字〕

### AI 回覆〔缺：回覆原文，以下為摘要【整理】〕
- 依第 21 輪說明的方式改用官方版：`gaussj.f` 原封不動複製到 `gaussj/`，並加入 `.gitignore`，**不上傳到 GitHub 或網站**（依 Numerical Recipes 授權不公開散布）。AI 無法自行確認這份檔案的授權，以學生取得時的授權條款為準。
- 檔案資訊：介面 `SUBROUTINE gaussj(a,n,np,b,m,mp)`、單精度 `REAL`、`NMAX=50`，檔尾標示 “(C) Copr. 1986-92 Numerical Recipes Software”，對應 *Numerical Recipes in Fortran 77*, 2nd ed., 1992, §2.1。
- 新寫主程式 `gaussj/gaussj_nr_main.f90`，用官方介面 `call gaussj(a, n, np, b, m, mp)` 呼叫（n = np = 4、m = mp = 1），矩陣與自行撰寫版相同。
- 編譯：`gaussj.f` 有 3 個警告（2 個 PAUSE 已刪除功能、1 個實數相等比較），來自官方原始碼，未修改；兩次編譯都是 exit 0。
- 驗算（單精度）：A·A⁻¹ 誤差 1.19E-07、A⁻¹·A 誤差 5.96E-08、x 誤差 2.38E-07、Ax − b 為 1.91E-06；Python 分數精確驗算最大差距 9.09e-09，PASS。官方版與自行撰寫版的反矩陣最大相差 1.00e-08。
- `verify_inverse.py` 加上可選的容許誤差參數；不帶參數時行為不變，原雙精度版驗算結果與 `verify_log.txt` 完全相同。
- 網頁答案改成官方版結果，並註明版本、章節與來源；自行撰寫版保留作為對照與逐步過程，新增「官方版與自行撰寫版的差異」表。

---

## 第 25 輪：上傳官方 rk4.f

### 學生提問【原文】
> 〔上傳檔案 `rk4.f`，沒有附文字〕

### AI 回覆〔缺：回覆原文，以下為摘要【整理】〕
- 比照第 1 題改用官方版：`rk4.f` 原封不動複製到 `rk4/`，並加入 `.gitignore`，**不上傳到 GitHub 或網站**。AI 無法自行確認這份檔案的授權，以學生取得時的授權條款為準。
- 檔案資訊：介面 `SUBROUTINE rk4(y,dydx,n,x,h,yout,derivs)`、單精度 `REAL`、`NMAX=50`、`EXTERNAL derivs`，檔尾標示 “(C) Copr. 1986-92 Numerical Recipes Software”，對應 *Numerical Recipes in Fortran 77*, 2nd ed., 1992, §16.1。
- 新寫主程式 `rk4/rk4_nr_main.f90`：每步先呼叫 `derivs` 算 `dydx`，再 `call rk4(y, dydx, n, x, h, yout, derivs)`；三個題目、步長與原本相同；解析解用雙精度當作正確答案。
- 編譯：官方 `rk4.f` 沒有警告。主程式第一次失敗（`Line truncated`：一行中文訊息超過 132 字元），拆成兩行後 exit 0。
- 結果（單精度）：x = 2、h = 0.1 的誤差為 2.290E-06、9.697E-06、3.269E-05；h = 0.2→0.1→0.05 的誤差比接近 16（17.35、15.88／21.96、18.72／12.27、16.92）；h = 0.025 的誤差比偏離到 0.09、10.77、2.39。
- 檢查異常原因：用 `-fdefault-real-8 -fdefault-double-8` 把同一個官方程式改成雙精度（原始碼不改）。第一次在原資料夾編譯失敗（舊的單精度 `odes_nr.mod` 被誤用），改在空資料夾後 exit 0。雙精度結果的 33 列表格與 12 列收斂檢查都和自行撰寫版完全相同，誤差比回到 16.73、18.17、15.33，證實異常只是單精度捨入誤差。
- 網頁答案改成官方版結果並註明版本、章節與來源；差異表改為「已對照官方原始碼」；新增第 7 小節說明官方介面；自行撰寫版保留作為對照。

---

## 附錄：兩題的完整解題過程【整理】

### 第 1 題：gaussj 求 4×4 反矩陣

| 步驟 | 做了什麼 | 實際結果 |
|---|---|---|
| 1 | 檢查環境、同步分支 | gfortran 13.3.0、gh 2.89.0；工作分支快轉到 `5d11fee` |
| 2 | 寫 `gaussj_inverse.f90`：自訂矩陣（第一版各列為 4 −2 1 3／3 6 −4 2／2 1 8 −5／1 −3 2 7），寫 gaussj 副程式（全主元），印出每一步，再驗算 | — |
| 3 | 第一次編譯 `gfortran -Wall -Wextra` | **失敗**：`Error: Unequal character lengths (26/27) in MERGE intrinsic`；另有警告 `Equality comparison for REAL(8) [-Wcompare-reals]` |
| 4 | 修正：`merge` 改成 if/else；主元判斷改成 `abs(主元) < 1d-12` | 重新編譯 exit 0，沒有警告 |
| 5 | 執行第一版 | 4 個主元剛好都在對角線上（(3,3)、(4,4)、(2,2)、(1,1)），「交換列」的部分沒有執行到；A·A⁻¹ 誤差 2.22E-16 |
| 6 | 為了展示完整流程，把矩陣第 1、3 列對調，變成 2 1 8 −5／3 6 −4 2／4 −2 1 3／1 −3 2 7 | 第 1 步主元 8 在 (1,3)，交換第 1、3 列；最後把行換回，反矩陣順序正確 |
| 7 | 驗算 | A·A⁻¹、A⁻¹·A 與 I 的最大誤差都是 2.22E-16；解 Ax = b 得 x = (1,2,3,4)，誤差 4.44E-16，Ax − b 為 1.78E-15 |
| 8 | 寫 `verify_inverse.py`：用 Python 分數精確計算 | det(A) = −1654；與 Fortran 最大差距 4.70E-09（輸出到小數第 8 位造成），PASS |
| 9 | 產生網頁、瀏覽器實測 | 5 個區塊、沒有 JavaScript 錯誤、手機寬度不會左右捲動、本地連結都有效 |
| 10 | 提交 `11163e0`、PR #4 | 學生第一次回報「Merged」時實際上尚未合併；第二次合併成功（`c4c5bda`），網站第 10 次發布 success |
| 11 | 第 19 輪：學生要求確認是否為 NR 官方 gaussj；搜尋環境與 Git 紀錄 | 沒有任何 NR 原始碼，本頁 gaussj 是 AI 自行撰寫；官方原始碼需購買授權，且授權不允許公開散布 |
| 12 | 第 20 輪：依學生選擇，在程式與網頁加註來源說明；只改註解，重新編譯執行 | exit 0；輸出與驗算結果都與原紀錄完全相同 |
| 13 | 第 24 輪：學生上傳官方 `gaussj.f`，原封不動放在本機並加入 `.gitignore` | 介面 `gaussj(a,n,np,b,m,mp)`、單精度 `REAL` |
| 14 | 寫 `gaussj_nr_main.f90` 用官方介面呼叫；編譯、執行 | 官方檔 3 個警告未修改，exit 0；A·A⁻¹ 誤差 1.19E-07 |
| 15 | Python 精確驗算官方版（容許誤差 1e-6） | 最大差距 9.09e-09，PASS；與自行撰寫版最多相差 1.00e-08 |

### 第 2 題：RK4 解二、三、四階常微分方程式

| 步驟 | 做了什麼 | 實際結果 |
|---|---|---|
| 1 | 自行設計三個有解析解的題目（二階有非齊次項、三階齊次、四階有常數項），先手算確認解析解與初始條件 | — |
| 2 | 寫 `rk4_ode.f90`：把 n 階方程式改寫成 n 個一階方程式，RK4 從 x = 0 算到 2（h = 0.1），印出第 1 步的 k1～k4、每 0.2 的結果與誤差，再做收斂檢查 | 第一次編譯就成功，exit 0，沒有警告 |
| 3 | 執行 | x = 2 的誤差：二階 2.064E-06、三階 9.818E-06、四階 3.244E-05；誤差比（h = 0.2→0.1→0.05）：19.12、17.48／21.69、19.73／12.36、14.51 |
| 4 | 加入 h = 0.025，讓誤差比趨近 16 的趨勢更清楚 | 最後一個誤差比：二階 16.73、三階 18.17、四階 15.33 |
| 5 | 寫 `verify_exact.py`：把解析解代回方程式與初始條件 | 殘差 1.8e-15、8.9e-16、3.6e-15，初始條件差距 0，全部 PASS |
| 6 | 手算核對第 1 步 | 二階題 k1 = (−1, 7)，與程式輸出相同 |
| 7 | 產生網頁、瀏覽器實測 | 8 個區塊、沒有 JavaScript 錯誤、手機寬度不會左右捲動、本地連結都有效 |
| 8 | 提交與發布 | 與第 1 題同一個提交 `11163e0`、同一個 PR #4 |
| 9 | 第 23 輪：確認是否使用 NR §16.1 官方 rk4；檢查原始碼、編譯指令、Git 紀錄與環境 | `rk4_step` 是 AI 自行撰寫，沒有呼叫任何程式庫，環境裡沒有 NR 原始碼 |
| 10 | 在程式與網頁加註來源說明與差異表；只改註解，重新編譯執行 | exit 0；輸出與驗算結果都與原紀錄完全相同 |
| 11 | 第 25 輪：學生上傳官方 `rk4.f`，原封不動放在本機並加入 `.gitignore` | 介面 `rk4(y,dydx,n,x,h,yout,derivs)`、單精度 `REAL` |
| 12 | 寫 `rk4_nr_main.f90` 用官方介面呼叫；編譯 | 官方檔無警告；主程式第一次 `Line truncated` 失敗，拆行後 exit 0 |
| 13 | 執行官方版（單精度） | h ≤ 0.05 誤差比接近 16；h = 0.025 偏離（0.09、10.77、2.39） |
| 14 | 用編譯選項把官方程式改雙精度驗證 | 第一次誤用舊 `.mod` 失敗；空資料夾 exit 0；結果與自行撰寫版完全相同，誤差比 16.73、18.17、15.33 |
