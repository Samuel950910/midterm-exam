"""獨立驗算：確認三個解析解真的滿足方程式與初始條件（導數為手算的公式）。
用法：python3 verify_exact.py
"""
from math import exp, sin, cos

def p2(x):  # y = -e^(-x) + 2e^(-2x) + 2x，回傳 [y, y', y'']
    return [-exp(-x) + 2*exp(-2*x) + 2*x, exp(-x) - 4*exp(-2*x) + 2, -exp(-x) + 8*exp(-2*x)]

def p3(x):  # y = 0.8e^(-x) + 0.2cos2x + 0.4sin2x，回傳 [y, y', y'', y''']
    return [0.8*exp(-x) + 0.2*cos(2*x) + 0.4*sin(2*x),
            -0.8*exp(-x) - 0.4*sin(2*x) + 0.8*cos(2*x),
            0.8*exp(-x) - 0.8*cos(2*x) - 1.6*sin(2*x),
            -0.8*exp(-x) + 1.6*sin(2*x) - 3.2*cos(2*x)]

def p4(x):  # y = cos x + cos2x + 2，回傳 [y, y', y'', y''', y'''']
    return [cos(x) + cos(2*x) + 2, -sin(x) - 2*sin(2*x), -cos(x) - 4*cos(2*x),
            sin(x) + 8*sin(2*x), cos(x) + 16*cos(2*x)]

cases = [
    ("二階 y''+3y'+2y=4x+6", p2, lambda x, d: d[2] + 3*d[1] + 2*d[0] - (4*x + 6), [1, -1]),
    ("三階 y'''+y''+4y'+4y=0", p3, lambda x, d: d[3] + d[2] + 4*d[1] + 4*d[0], [1, 0, 0]),
    ("四階 y''''+5y''+4y=8", p4, lambda x, d: d[4] + 5*d[2] + 4*d[0] - 8, [4, 0, -5, 0]),
]
ok = True
for name, f, res, ic in cases:
    r = max(abs(res(x, f(x))) for x in [i * 0.01 for i in range(201)])
    c = max(abs(a - b) for a, b in zip(f(0.0), ic))
    good = r < 1e-12 and c < 1e-12
    ok &= good
    print(f"{name}：方程式殘差最大 {r:.1e}，初始條件差距 {c:.1e} → {'PASS' if good else 'FAIL'}")
print("解析解驗算：", "全部 PASS" if ok else "有 FAIL")
