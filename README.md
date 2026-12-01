# Synapse3 AI Labs

Eight lab assignments from the CS367 Artificial Intelligence course, covering search, local search, probabilistic models, neural networks and reinforcement learning, done by group Synapse^3.

![Course](https://img.shields.io/badge/course-CS367%20AI-blue)
![Python](https://img.shields.io/badge/Python-scripts-3776AB)
![MATLAB](https://img.shields.io/badge/MATLAB-.m%20files-orange)
![R](https://img.shields.io/badge/R-Lab%205-276DC3)

## Demo

No application: these are standalone scripts. A figure produced by Lab 6 (Hopfield network recall):

![Hopfield recall example from Lab 6](Lab6/recall_example.png)

Other figures sit next to their lab's code (for example `Lab5/hmm_output.png`, `Lab7/menace_plot.png`, `Lab4/cost_convergence.png`).

## Problem

AI techniques are easiest to understand by implementing them. Each lab implements one family of methods from the course on a classic problem, and records what happened. The two reports in the repository ([`Synapse3_AI_LR_P1.pdf`](Synapse3_AI_LR_P1.pdf), [`Synapse3_AI_LR_P2.pdf`](Synapse3_AI_LR_P2.pdf)) are the authoritative description of the assignments; the summary below is read from the code and file names.

## Features

| Lab | Topic (from the code) | Files |
|---|---|---|
| 1 | State-space search: Missionaries & Cannibals and Rabbit Leap, each with BFS and DFS | `Lab1/*.py` |
| 2 | 8-puzzle search with timing and memory measurement; plagiarism detection by Levenshtein distance and A\* alignment | `Lab2/puzzle.py`, `plag.py` |
| 3 | Random k-SAT generation and local search (hill climbing, beam search, variable neighbourhood descent); marble solitaire search | `Lab3/*.py` |
| 4 | Simulated annealing (TSP, jigsaw, a Rajasthan tour) in MATLAB; a Raag Bhairav melody generator that writes MIDI | `Lab4/*.m`, `raag_bhairav.py` |
| 5 | Bayesian network and Naive Bayes classification (R); Gaussian hidden Markov model for market regime detection | `Lab5/lab5_bn.R`, `hmm_submission.py` |
| 6 | Hopfield networks: associative memory with capacity experiment, eight rooks, a 10-city TSP | `Lab6/hopfield.py` |
| 7 | MENACE (matchbox tic-tac-toe learner); multi-armed bandits including a non-stationary one (MATLAB) | `Lab7/menace.py`, `*.m` |
| 8 | Reinforcement learning: grid-world value iteration, policy evaluation and improvement for a bike-rental problem (MATLAB) | `Lab8/*.m` |

## Architecture

```mermaid
flowchart LR
    S["Search (Lab 1-2)"] --> L["Local search (Lab 3-4)"] --> P["Probabilistic models (Lab 5)"] --> N["Neural networks (Lab 6)"] --> R["Reinforcement learning (Lab 7-8)"]
```

No shared code: each `Lab*` folder is self-contained, with its scripts, input data and generated figures side by side.

## Tech stack

| Part | Choice |
|---|---|
| Python | numpy, pandas, matplotlib, scikit-learn, hmmlearn, yfinance, midiutil, PyPDF2, python-docx (labs differ) |
| MATLAB | Labs 4, 7 and 8 (`.m` files) |
| R | Lab 5 (`lab5_bn.R`) |

## Quickstart (Docker)

N/A: these are standalone course scripts in three languages (Python, MATLAB, R) with no service to run, so no Docker image is provided. Plain Python is enough for most labs:

```bash
git clone https://github.com/saranshnaik/Synapse3-AI-labs.git && cd Synapse3-AI-labs/Lab1
python Rabbit_BFS.py
```

## Local development (without Docker)

Python 3 for the `.py` files; install what the lab you are running imports, for example:

```bash
pip install numpy pandas matplotlib scikit-learn hmmlearn yfinance midiutil PyPDF2 python-docx
```

Run a script from inside its lab folder (some read input files that sit next to them). Open `.m` files in MATLAB, and run `Lab5/lab5_bn.R` with R. Several scripts take command-line options; run them with `--help`. `Lab5/hmm_submission.py` downloads market data with `yfinance`, so it needs internet access.

## Project structure

```text
Lab1 ... Lab8/            code, input data and figures for each lab
Synapse3_AI_LR_P1.pdf     lab report, part 1
Synapse3_AI_LR_P2.pdf     lab report, part 2
```

## Results / metrics

N/A at repository level: each lab's results are in the two PDF reports and in the figures and CSV files inside its folder (for example `Lab2/results.csv`, `Lab6/summary_results.csv`).

## Limitations & roadmap

- Not packaged: no dependency file, no tests, and paths and input files are assumed to be next to the scripts.
- Labs 4, 7 and 8 need MATLAB and Lab 5 needs R, which are not free to install everywhere.
- Roadmap: a `requirements.txt`, a short README per lab, and one command that regenerates each lab's figures.

## References

- Course CS367, Artificial Intelligence Laboratory.
- Some MATLAB files credit course instructor Pratik Shah (IIIT Vadodara) in their headers: `Lab4/tsp_sa.m`, `Lab7/binaryBanditA.m`, `Lab7/binaryBanditB.m` and `Lab8/gbike.m`. The Lab 8 file cites Sutton and Barto, *Reinforcement Learning: An Introduction*.
- Group: Synapse^3. Author: Saransh Naik.

## License

No license granted; all rights reserved.
