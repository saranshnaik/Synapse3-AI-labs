#!/usr/bin/env python3
"""
hopfield_lab.py

Implements:
1) Hopfield associative memory (10x10 = 100 neurons) with Hebbian learning
2) Capacity experiment + plot
3) Error-correction demonstration (image saved)
4) Eight-Rook solver using greedy energy descent
5) 10-city TSP solver using Hopfield-style energy + greedy swap descent

Outputs (saved in ./hopfield_lab_outputs/):
- capacity_curve.png
- recall_example.png
- eight_rook_solution.png
- tsp_state_matrix.png
- summary_results.csv
"""

import numpy as np
import matplotlib.pyplot as plt
import random
import os
import pandas as pd

# ---------- Configuration ----------
OUTPUT_DIR = ""
os.makedirs(OUTPUT_DIR, exist_ok=True)


# ---------- Hopfield Network Class ----------
class HopfieldNetwork:
    def __init__(self, N):
        self.N = N
        self.W = np.zeros((N, N))

    def train_hebbian(self, patterns, normalize=True):
        """
        patterns: array-like shape (P, N) with values in {-1, +1}
        """
        N = self.N
        W = np.zeros((N, N), dtype=float)
        for p in patterns:
            W += np.outer(p, p)
        np.fill_diagonal(W, 0)
        if normalize:
            W = W / N
        self.W = W

    def energy(self, x):
        return -0.5 * x.T @ self.W @ x

    def update_async(self, x_init, max_steps=1000):
        x = x_init.copy()
        N = self.N
        for step in range(max_steps):
            i = np.random.randint(0, N)
            raw = self.W[i] @ x
            x_new = 1 if raw >= 0 else -1
            x[i] = x_new
        return x

    def recall(self, pattern, steps=1000):
        return self.update_async(pattern.copy(), max_steps=steps)


# ---------- Utility Functions ----------
def bin_to_bipolar(arr):
    return np.where(arr == 0, -1, 1)


def bipolar_to_bin(arr):
    return np.where(arr < 0, 0, 1)


def hamming(a, b):
    return np.sum(a != b)


# ---------- Capacity Test ----------
def capacity_test(N=100, trials=8, max_patterns=25, noise_frac=0.2):
    """
    Returns a list of success fractions for P=1..max_patterns.
    success fraction = fraction of trials where >=90% of patterns recalled after noise
    """
    results = []
    for P in range(1, max_patterns + 1):
        success_count = 0
        for t in range(trials):
            patterns = np.random.choice([-1, 1], size=(P, N))
            net = HopfieldNetwork(N)
            net.train_hebbian(patterns, normalize=True)
            correct = 0
            for p in range(P):
                orig = patterns[p].copy()
                noisy = orig.copy()
                k = int(round(noise_frac * N))
                flip_idx = np.random.choice(N, size=k, replace=False)
                noisy[flip_idx] *= -1
                recalled = net.recall(noisy, steps=500)
                if np.array_equal(recalled, orig):
                    correct += 1
            if correct >= P * 0.9:
                success_count += 1
        results.append(success_count / trials)
    return results


# ---------- Eight-Rook Energy & Greedy Descent ----------
def eight_rook_energy(V, A=10.0, B=10.0, C=1.0):
    # V: 8x8 binary (0/1)
    row_sums = V.sum(axis=1)
    col_sums = V.sum(axis=0)
    E = A * np.sum((row_sums - 1.0) ** 2) + B * np.sum((col_sums - 1.0) ** 2)
    E += C * np.sum(V * (1 - V))
    return float(E)


def greedy_descent_eight_rooks(init_V=None, max_iters=5000, A=30.0, B=30.0, C=1.0):
    if init_V is None:
        V = np.random.choice([0, 1], size=(8, 8))
    else:
        V = init_V.copy()
    E = eight_rook_energy(V, A, B, C)
    for it in range(max_iters):
        i, j = np.random.randint(0, 8), np.random.randint(0, 8)
        V2 = V.copy()
        V2[i, j] = 1 - V2[i, j]
        E2 = eight_rook_energy(V2, A, B, C)
        if E2 < E:
            V = V2
            E = E2
        # early exit if perfect
        if np.all(V.sum(axis=1) == 1) and np.all(V.sum(axis=0) == 1):
            break
    return V, E, it


# ---------- TSP Energy & Greedy Swap Descent ----------
def tsp_energy(state, dist_mat, A=500.0, B=500.0, C=1.0):
    N = state.shape[0]
    pos_sums = state.sum(axis=0)
    city_sums = state.sum(axis=1)
    E1 = A * np.sum((pos_sums - 1.0) ** 2) + B * np.sum((city_sums - 1.0) ** 2)
    E3 = 0.0
    for j in range(N):
        jp = (j + 1) % N
        E3 += np.sum(dist_mat * np.outer(state[:, j], state[:, jp]))
    return float(E1 + C * E3)


def greedy_descent_tsp(N=10, dist_mat=None, max_iters=20000, A=500.0, B=500.0, C=1.0):
    if dist_mat is None:
        rng = np.random.RandomState(42)
        D = rng.rand(N, N)
        D = (D + D.T) / 2.0
        np.fill_diagonal(D, 0.0)
        dist_mat = D
    state = np.zeros((N, N), dtype=int)
    perm = list(range(N))
    random.shuffle(perm)
    for j in range(N):
        state[perm[j], j] = 1
    E = tsp_energy(state, dist_mat, A, B, C)
    for it in range(max_iters):
        j1, j2 = np.random.choice(N, size=2, replace=False)
        i1 = np.where(state[:, j1] == 1)[0][0]
        i2 = np.where(state[:, j2] == 1)[0][0]
        new_state = state.copy()
        new_state[i1, j1] = 0
        new_state[i2, j2] = 0
        new_state[i1, j2] = 1
        new_state[i2, j1] = 1
        E2 = tsp_energy(new_state, dist_mat, A, B, C)
        if E2 < E:
            state = new_state
            E = E2
    tour = [int(np.where(state[:, j] == 1)[0][0]) for j in range(N)]
    total_dist = 0.0
    for j in range(N):
        i = tour[j]
        k = tour[(j + 1) % N]
        total_dist += dist_mat[i, k]
    return state, E, tour, total_dist, dist_mat


# ---------- Main Script ----------
def main():
    # Part 1: capacity test
    print("Running capacity test...")
    cap_results = capacity_test(N=100, trials=8, max_patterns=25, noise_frac=0.2)
    plt.figure()
    plt.plot(range(1, len(cap_results) + 1), cap_results, marker="o")
    plt.xlabel("Number of stored patterns (P)")
    plt.ylabel("Fraction of trials with ≥90% recall")
    plt.title("Empirical capacity test (10x10 = 100 neurons)")
    plt.grid(True)
    plt.savefig(os.path.join(OUTPUT_DIR, "capacity_curve.png"))
    plt.close()
    print("Saved:", os.path.join(OUTPUT_DIR, "capacity_curve.png"))

    # Part 2: error-correction demo
    N = 100
    P = 10
    patterns = np.random.choice([-1, 1], size=(P, N))
    net = HopfieldNetwork(N)
    net.train_hebbian(patterns)
    pat0 = patterns[0].copy()
    noisy = pat0.copy()
    k = int(0.25 * N)
    flip_idx = np.random.choice(N, size=k, replace=False)
    noisy[flip_idx] *= -1
    recalled = net.recall(noisy, steps=1000)
    hd_before = hamming(pat0, noisy)
    hd_after = hamming(pat0, recalled)
    print(f"Error-correction demo: Hamming before={hd_before}, after={hd_after}")

    # visualize patterns as 10x10 images
    fig, axes = plt.subplots(1, 3, figsize=(9, 3))
    axes[0].imshow((pat0.reshape(10, 10) > 0).astype(int), interpolation="nearest")
    axes[0].set_title("Original")
    axes[1].imshow((noisy.reshape(10, 10) > 0).astype(int), interpolation="nearest")
    axes[1].set_title("Noisy (25% flips)")
    axes[2].imshow((recalled.reshape(10, 10) > 0).astype(int), interpolation="nearest")
    axes[2].set_title("Recalled")
    for ax in axes:
        ax.axis("off")
    plt.suptitle("Hopfield recall: original → noisy → recalled")
    plt.savefig(os.path.join(OUTPUT_DIR, "recall_example.png"))
    plt.close()
    print("Saved:", os.path.join(OUTPUT_DIR, "recall_example.png"))

    # Part 3: Eight-Rook
    print("Solving Eight-Rook problem...")
    V_sol, E_sol, it_used = greedy_descent_eight_rooks(
        max_iters=5000, A=30.0, B=30.0, C=1.0
    )
    print("Eight-Rook energy:", E_sol, "iterations:", it_used)
    print("Row sums:", V_sol.sum(axis=1))
    print("Col sums:", V_sol.sum(axis=0))
    plt.figure(figsize=(4, 4))
    plt.imshow(V_sol, interpolation="nearest")
    plt.title("Eight-Rook solution (1 = rook)")
    plt.axis("off")
    plt.savefig(os.path.join(OUTPUT_DIR, "eight_rook_solution.png"))
    plt.close()
    print("Saved:", os.path.join(OUTPUT_DIR, "eight_rook_solution.png"))

    # Part 4: TSP
    print("Solving TSP (10 cities)...")
    state, E_final, tour, total_dist, dist_mat = greedy_descent_tsp(
        N=10, max_iters=20000, A=500.0, B=500.0, C=1.0
    )
    print("TSP energy:", E_final)
    print("Tour:", tour)
    print("Total (scaled) distance:", total_dist)
    plt.figure(figsize=(6, 3))
    plt.imshow(state, interpolation="nearest")
    plt.title(f"TSP state matrix; total_dist={total_dist:.4f}")
    plt.ylabel("City index")
    plt.xlabel("Position in tour")
    plt.colorbar()
    plt.savefig(os.path.join(OUTPUT_DIR, "tsp_state_matrix.png"))
    plt.close()
    print("Saved:", os.path.join(OUTPUT_DIR, "tsp_state_matrix.png"))

    # Save summary CSV
    df = pd.DataFrame(
        {
            "metric": [
                "num_neurons",
                "num_weights",
                "trained_patterns_demo",
                "hd_before_noise",
                "hd_after_recall",
                "eight_rook_energy",
                "tsp_total_dist",
            ],
            "value": [
                100,
                4950,
                10,
                int(hd_before),
                int(hd_after),
                float(E_sol),
                float(total_dist),
            ],
        }
    )
    csv_path = os.path.join(OUTPUT_DIR, "summary_results.csv")
    df.to_csv(csv_path, index=False)
    print("Saved:", csv_path)

    print("\nAll outputs are in:", OUTPUT_DIR)


if __name__ == "__main__":
    main()
