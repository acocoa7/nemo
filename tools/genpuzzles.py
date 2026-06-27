#!/usr/bin/env python3
"""네모네모 로직 퍼즐 생성기 (빠른 DP 라인 솔버).

랜덤 solution을 만들고 행/열 단서를 도출한 뒤, '라인 솔버'만으로 끝까지 풀리면
(= 유일해 + 논리로만 풀림) 채택한다. 기존 손그림 퍼즐은 유지하고 부족분만 채운다.

실행: python3 tools/genpuzzles.py
출력: MiniGame/Resources/puzzles.json
"""

import json
import os
import random
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "MiniGame", "Resources", "puzzles.json")

TARGETS = {5: 20, 10: 50, 15: 50, 20: 50, 25: 50}
DENSITY = {5: 0.55, 10: 0.58, 15: 0.60, 20: 0.62, 25: 0.64}
SEED = 20260627


def log(msg):
    print(msg, flush=True)


def clues_for(line):
    res, run = [], 0
    for v in line:
        if v == 1:
            run += 1
        elif run:
            res.append(run); run = 0
    if run:
        res.append(run)
    return res or [0]


def line_forced(known, blocks):
    """known(-1/0/1 리스트)에서 단서 blocks로 강제되는 칸을 채운 리스트 반환. 모순이면 None.

    O(n·k) DP: 접미 가능성 S(i,j)를 메모이즈하고, 살아있는 접두 상태만 순회하며
    각 칸이 채워질 수 있는지(can_fill)/비워질 수 있는지(can_empty)를 표시한다.
    """
    n = len(known)
    k = len(blocks)

    Smemo = {}

    def S(i, j):
        """blocks[j:] 를 cells[i:] 에 배치 가능한가."""
        key = (i, j)
        v = Smemo.get(key)
        if v is not None:
            return v
        if j == k:
            res = all(known[t] != 1 for t in range(i, n))
            Smemo[key] = res
            return res
        b = blocks[j]
        res = False
        s = i
        while s + b <= n:
            if s > i and known[s - 1] == 1:
                break  # 앞 빈칸 구간에 강제 채움 → 더 못 미룸
            if all(known[t] != 0 for t in range(s, s + b)):
                after = s + b
                if after == n:
                    if S(n, j + 1):
                        res = True; break
                elif known[after] != 1:
                    if S(after + 1, j + 1):
                        res = True; break
            s += 1
        Smemo[key] = res
        return res

    if not S(0, 0):
        return None

    can_fill = [False] * n
    can_empty = [False] * n
    visited = set()

    stack = [(0, 0)]
    while stack:
        i, j = stack.pop()
        if (i, j) in visited:
            continue
        visited.add((i, j))
        if i == n:
            continue
        # 옵션 1: cell i 를 빈칸으로
        if known[i] != 1 and S(i + 1, j):
            can_empty[i] = True
            stack.append((i + 1, j))
        # 옵션 2: cell i 에서 블록 j 시작
        if j < k:
            b = blocks[j]
            if i + b <= n and all(known[t] != 0 for t in range(i, i + b)):
                after = i + b
                if after == n:
                    if S(n, j + 1):
                        for t in range(i, after):
                            can_fill[t] = True
                        stack.append((n, j + 1))
                elif known[after] != 1 and S(after + 1, j + 1):
                    for t in range(i, after):
                        can_fill[t] = True
                    can_empty[after] = True
                    stack.append((after + 1, j + 1))

    res = list(known)
    for i in range(n):
        if res[i] == -1:
            f, e = can_fill[i], can_empty[i]
            if f and not e:
                res[i] = 1
            elif e and not f:
                res[i] = 0
            elif not f and not e:
                return None
    return res


def to_blocks(clue):
    return [] if clue == [0] else list(clue)


def line_solvable(n, row_clues, col_clues):
    """(완전히 풀렸는가, 필요한 패스 수) 반환. 패스 수가 많을수록 어렵다."""
    grid = [[-1] * n for _ in range(n)]
    rb = [to_blocks(c) for c in row_clues]
    cb = [to_blocks(c) for c in col_clues]
    passes = 0
    while True:
        passes += 1
        changed = False
        for r in range(n):
            new = line_forced(grid[r], rb[r])
            if new is None:
                return False, passes
            if new != grid[r]:
                grid[r] = new; changed = True
        for c in range(n):
            col = [grid[r][c] for r in range(n)]
            new = line_forced(col, cb[c])
            if new is None:
                return False, passes
            if new != col:
                for r in range(n):
                    grid[r][c] = new[r]
                changed = True
        if all(grid[r][c] != -1 for r in range(n) for c in range(n)):
            return True, passes
        if not changed:
            return False, passes


def difficulty_score(rows, passes):
    """크기와 풀이 패스 수를 합친 난이도 점수."""
    return passes + rows * 0.12


def random_solution(n, density, rng):
    return [[1 if rng.random() < density else 0 for _ in range(n)] for _ in range(n)]


def generate(n, count, rng):
    puzzles = []
    attempts = 0
    t0 = time.time()
    while len(puzzles) < count:
        attempts += 1
        sol = random_solution(n, DENSITY[n], rng)
        if any(sum(row) == 0 for row in sol):
            continue
        if any(sum(sol[r][c] for r in range(n)) == 0 for c in range(n)):
            continue
        row_clues = [clues_for(row) for row in sol]
        col_clues = [clues_for([sol[r][c] for r in range(n)]) for c in range(n)]
        solved, passes = line_solvable(n, row_clues, col_clues)
        if solved:
            puzzles.append((sol, passes))
            if len(puzzles) % 10 == 0 or len(puzzles) == count:
                log(f"    {n}x{n}: {len(puzzles)}/{count} (시도 {attempts}, {time.time()-t0:.1f}s)")
        if attempts > count * 20000:
            log(f"  ! {n}x{n}: 시도 한계에서 {len(puzzles)}/{count}")
            break
    log(f"  {n}x{n} 완료: {len(puzzles)}개 (시도 {attempts}, {time.time()-t0:.1f}s)")
    return puzzles


def load_existing():
    if not os.path.exists(OUT):
        return []
    with open(OUT, encoding="utf-8") as f:
        return json.load(f)


def passes_for(sol):
    n = len(sol)
    rc = [clues_for(row) for row in sol]
    cc = [clues_for([sol[r][c] for r in range(n)]) for c in range(n)]
    _, passes = line_solvable(n, rc, cc)
    return passes


def main():
    rng = random.Random(SEED)
    existing = load_existing()
    by_size = {}
    for p in existing:
        # 손그림만 유지 (이전에 생성된 g* 는 제외하고 새로 생성)
        if not str(p.get("id", "")).startswith("g"):
            by_size.setdefault(p["rows"], []).append(p)

    # (puzzle dict, score) 목록을 모은다.
    scored = []
    for size in sorted(TARGETS):
        handmade = by_size.get(size, [])
        for p in handmade:
            score = difficulty_score(size, passes_for(p["solution"]))
            scored.append((p, score))
        need = TARGETS[size] - len(handmade)
        if need <= 0:
            log(f"  {size}x{size}: 손그림 {len(handmade)}개로 충분")
            continue
        log(f"== {size}x{size}: 손그림 {len(handmade)} + 생성 {need} ==")
        gens = generate(size, need, rng)
        start = len(handmade)
        for i, (sol, passes) in enumerate(gens):
            p = {
                "id": f"g{size:02d}-{i+1:03d}",
                "name": f"{start + i + 1}",
                "rows": size,
                "cols": size,
                "solution": sol,
            }
            scored.append((p, difficulty_score(size, passes)))

    # 점수 4분위로 난이도 1~4 등급 부여.
    scored.sort(key=lambda x: x[1])
    total = len(scored)
    result = []
    tier_count = {1: 0, 2: 0, 3: 0, 4: 0}
    for idx, (p, score) in enumerate(scored):
        tier = min(4, idx * 4 // total + 1)
        p["difficulty"] = tier
        tier_count[tier] += 1
        result.append(p)

    # 난이도별 크기 분포 출력(검증용).
    import collections
    for t in (1, 2, 3, 4):
        sizes = collections.Counter(p["rows"] for p in result if p["difficulty"] == t)
        log(f"  난이도 {t}: {tier_count[t]}개, 크기분포 {dict(sorted(sizes.items()))}")

    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(result, f, ensure_ascii=False)
    log(f"총 {len(result)}개 저장 → {OUT}")


if __name__ == "__main__":
    main()
