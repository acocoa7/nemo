#!/usr/bin/env python3
"""스도쿠 퍼즐 생성기.

완성판을 무작위 백트래킹으로 만들고, 대칭으로 칸을 제거하되 '유일해'를 유지한다.
난이도 = 남는 단서 칸 수. 등급별 50개씩(총 200) 생성한다.

실행: python3 tools/gensudoku.py
출력: MiniGame/Resources/sudoku.json
"""

import json
import os
import random
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "MiniGame", "Resources", "sudoku.json")

# 난이도별 (목표 단서 수 상한, 개수)
TIERS = {
    1: {"clues": 42, "count": 50},  # 쉬움
    2: {"clues": 34, "count": 50},  # 보통
    3: {"clues": 30, "count": 50},  # 어려움
    4: {"clues": 26, "count": 50},  # 매우 어려움
}
SEED = 20260627

ROW = [list(range(r * 9, r * 9 + 9)) for r in range(9)]
COL = [list(range(c, 81, 9)) for c in range(9)]
BOX = []
for br in range(3):
    for bc in range(3):
        cells = []
        for r in range(3):
            for c in range(3):
                cells.append((br * 3 + r) * 9 + (bc * 3 + c))
        BOX.append(cells)

# 각 칸이 속한 동료(peers) 집합 미리 계산
PEERS = [set() for _ in range(81)]
UNITS = [[] for _ in range(81)]
for i in range(81):
    r, c = divmod(i, 9)
    b = (r // 3) * 3 + (c // 3)
    for unit in (ROW[r], COL[c], BOX[b]):
        UNITS[i].append(unit)
        for j in unit:
            if j != i:
                PEERS[i].add(j)


def log(msg):
    print(msg, flush=True)


def full_solution(rng):
    """무작위 완성판 생성."""
    grid = [0] * 81

    def fill(pos):
        if pos == 81:
            return True
        if grid[pos] != 0:
            return fill(pos + 1)
        nums = list(range(1, 10))
        rng.shuffle(nums)
        for n in nums:
            if all(grid[p] != n for p in PEERS[pos]):
                grid[pos] = n
                if fill(pos + 1):
                    return True
                grid[pos] = 0
        return False

    fill(0)
    return grid


def count_solutions(grid, limit=2):
    """해의 개수를 limit까지만 센다 (유일성 확인용)."""
    g = grid[:]

    def solve(count):
        # 가장 후보 적은 빈칸 선택 (MRV) — 속도 향상
        best = -1
        best_cand = None
        for i in range(81):
            if g[i] == 0:
                used = {g[p] for p in PEERS[i] if g[p]}
                cand = [n for n in range(1, 10) if n not in used]
                if not cand:
                    return count
                if best_cand is None or len(cand) < len(best_cand):
                    best, best_cand = i, cand
                    if len(cand) == 1:
                        break
        if best == -1:
            return count + 1
        for n in best_cand:
            g[best] = n
            count = solve(count)
            if count >= limit:
                g[best] = 0
                return count
        g[best] = 0
        return count

    return solve(0)


def make_puzzle(rng, target_clues):
    """완성판에서 대칭 제거로 유일해 퍼즐 생성. 남는 단서 수 반환."""
    sol = full_solution(rng)
    puzzle = sol[:]
    # 대칭쌍 순서 무작위
    cells = list(range(81))
    rng.shuffle(cells)
    clues = 81
    for i in cells:
        j = 80 - i  # 180도 대칭쌍
        if puzzle[i] == 0 and puzzle[j] == 0:
            continue
        removed = [(i, puzzle[i])]
        puzzle[i] = 0
        if j != i and puzzle[j] != 0:
            removed.append((j, puzzle[j]))
            puzzle[j] = 0
        # 유일해 유지 확인
        if count_solutions(puzzle, limit=2) != 1:
            for (k, v) in removed:  # 되돌리기
                puzzle[k] = v
        else:
            clues -= len(removed)
        if clues <= target_clues:
            break
    return puzzle, sol, clues


def to_grid(flat):
    return [flat[r * 9:r * 9 + 9] for r in range(9)]


def main():
    rng = random.Random(SEED)
    result = []
    for tier in sorted(TIERS):
        target = TIERS[tier]["clues"]
        count = TIERS[tier]["count"]
        made = 0
        attempts = 0
        while made < count:
            attempts += 1
            puzzle, sol, clues = make_puzzle(rng, target)
            # 목표보다 너무 단서가 많으면(제거 실패) 버린다
            if clues > target + 4:
                continue
            made += 1
            result.append({
                "id": f"s{tier}-{made:03d}",
                "name": f"{made}",
                "difficulty": tier,
                "givens": to_grid(puzzle),
                "solution": to_grid(sol),
            })
            if made % 10 == 0 or made == count:
                log(f"  난이도 {tier}: {made}/{count} (단서~{clues}, 시도 {attempts})")
        log(f"  난이도 {tier} 완료: {made}개")

    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(result, f, ensure_ascii=False)
    log(f"총 {len(result)}개 저장 → {OUT}")


if __name__ == "__main__":
    sys.setrecursionlimit(10000)
    main()
