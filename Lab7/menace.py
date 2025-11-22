import random
from collections import Counter
import matplotlib.pyplot as plt
import numpy as np

# ------------------------------------------------------
# MENACE (Matchbox Educable Noughts and Crosses Engine)
# ------------------------------------------------------


class MENACE:
    def __init__(self, init_beads=3):
        self.boxes = {}  # state -> Counter(move → beads)
        self.init_beads = init_beads
        self.history = []  # (state, move) pairs used in a game

    def legal_moves(self, board):
        return [i for i, c in enumerate(board) if c == " "]

    def get_box(self, board):
        key = "".join(board)
        if key not in self.boxes:
            moves = self.legal_moves(board)
            self.boxes[key] = Counter({m: self.init_beads for m in moves})
        return self.boxes[key]

    def choose_move(self, board):
        box = self.get_box(board)
        moves, beads = zip(*box.items())
        total = sum(beads)

        # fallback if beads got exhausted
        if total <= 0:
            return random.choice(self.legal_moves(board))

        r = random.randrange(total)
        s = 0

        for m, b in box.items():
            s += b
            if r < s:
                self.history.append(("".join(board), m))
                return m

        return moves[-1]  # fallback

    def give_feedback(self, result):
        """
        result = +1 (win), 0 (draw), -1 (loss)
        """
        for state, move in self.history:
            box = self.boxes[state]
            if result == 1:
                box[move] += 3
            elif result == 0:
                box[move] += 1
            else:
                box[move] = max(1, box[move] - 1)
        self.history = []


# ------------------------------------------------------
# Tic-Tac-Toe Engine
# ------------------------------------------------------


def check(board):
    winning_lines = [
        (0, 1, 2),
        (3, 4, 5),
        (6, 7, 8),
        (0, 3, 6),
        (1, 4, 7),
        (2, 5, 8),
        (0, 4, 8),
        (2, 4, 6),
    ]

    for a, b, c in winning_lines:
        if board[a] == board[b] == board[c] and board[a] != " ":
            return board[a]  # 'X' or 'O'

    if " " not in board:
        return "D"  # draw

    return None


def play(menace, opponent_first=False):
    board = [" "] * 9
    turn = not opponent_first  # MENACE plays X

    while True:
        winner = check(board)
        if winner:
            if winner == "X":
                return 1
            elif winner == "O":
                return -1
            else:
                return 0

        if turn:
            move = menace.choose_move(board)
            board[move] = "X"
        else:
            move = random.choice([i for i, v in enumerate(board) if v == " "])
            board[move] = "O"

        turn = not turn


# ------------------------------------------------------
# Training + Plotting
# ------------------------------------------------------

if __name__ == "__main__":
    m = MENACE(init_beads=3)
    results = []

    games = 5000

    for g in range(games):
        res = play(m, opponent_first=(g % 2 == 0))
        m.give_feedback(res)
        results.append(res)

    # Print summary
    wins = results.count(1)
    draws = results.count(0)
    losses = results.count(-1)

    print("Training finished")
    print("Wins:", wins, "| Draws:", draws, "| Losses:", losses)

    # Compute cumulative win rate
    cum_wins = np.cumsum([1 if r == 1 else 0 for r in results])
    win_rate = cum_wins / np.arange(1, games + 1)

    # Plot win rate
    plt.figure(figsize=(8, 5))
    plt.plot(win_rate, linewidth=2)
    plt.xlabel("Games")
    plt.ylabel("Cumulative Win Rate")
    plt.title("MENACE Learning Curve")
    plt.grid(True)

    # Save plot to file
    plt.savefig("menace_plot.png")
    print("Plot saved as menace_plot.png")
