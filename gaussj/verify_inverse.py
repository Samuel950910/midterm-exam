"""獨立驗算：用 Python 的分數（Fraction）精確計算 A 的反矩陣，再與 Fortran 輸出比對。
用法：./gaussj_inverse | python3 verify_inverse.py
      ./gaussj_nr | python3 verify_inverse.py 1e-6   （NR 官方單精度版，容許誤差放寬為 1e-6）
"""
import sys
from fractions import Fraction as F

A = [[2, 1, 8, -5],
     [3, 6, -4, 2],
     [4, -2, 1, 3],
     [1, -3, 2, 7]]
n = 4
tol = float(sys.argv[1]) if len(sys.argv) > 1 else 1e-8   # 容許誤差：雙精度版 1e-8，單精度版 1e-6

# 精確的 Gauss-Jordan：[A | I] → [I | A^-1]，全程用分數，沒有捨入誤差
M = [[F(A[i][j]) for j in range(n)] + [F(int(i == j)) for j in range(n)] for i in range(n)]
for c in range(n):
    p = next(r for r in range(c, n) if M[r][c] != 0)
    M[c], M[p] = M[p], M[c]
    piv = M[c][c]
    M[c] = [v / piv for v in M[c]]
    for r in range(n):
        if r != c and M[r][c] != 0:
            f = M[r][c]
            M[r] = [a - f * b for a, b in zip(M[r], M[c])]
exact = [row[n:] for row in M]

det = F(1)  # 行列式（用來說明反矩陣的分母）
B = [[F(v) for v in row] for row in A]
for c in range(n):
    p = next(r for r in range(c, n) if B[r][c] != 0)
    if p != c:
        B[c], B[p] = B[p], B[c]
        det = -det
    det *= B[c][c]
    for r in range(c + 1, n):
        f = B[r][c] / B[c][c]
        B[r] = [a - f * b for a, b in zip(B[r], B[c])]

print("det(A) =", det)
print("精確反矩陣 A^-1（分數）：")
for row in exact:
    print("  " + "  ".join(f"{str(v):>10}" for v in row))

# 讀取 Fortran 輸出中「反矩陣 A^-1（gaussj 結果）」底下的 4 列
lines = sys.stdin.read().splitlines()
k = next(i for i, s in enumerate(lines) if s.startswith("反矩陣 A^-1"))
fort = [[float(v) for v in lines[k + 1 + i].split()] for i in range(n)]

err = max(abs(fort[i][j] - float(exact[i][j])) for i in range(n) for j in range(n))
if len(sys.argv) > 1:
    print(f"Fortran 結果與精確值的最大差距 = {err:.2e}（容許誤差 {tol:.0e}；單精度約 7 位有效數字）")
else:
    print(f"Fortran 結果與精確值的最大差距 = {err:.2e}（Fortran 輸出到小數第 8 位）")
print("驗算結果：", "PASS" if err < tol else "FAIL")
