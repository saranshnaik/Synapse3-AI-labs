"""
Gaussian Hidden Markov Model for Market Regime Detection
Lab Assignment 5 – Submission Problem
"""

import numpy as np
import pandas as pd
import yfinance as yf
import matplotlib.pyplot as plt
from hmmlearn.hmm import GaussianHMM
from sklearn.preprocessing import StandardScaler
import warnings

warnings.filterwarnings("ignore")


# ---------------------------------------------------------
# 1. DATA COLLECTION & PREPROCESSING
# ---------------------------------------------------------
def download_data(ticker="AAPL", start="2010-01-01", end=None):
    df = yf.download(ticker, start=start, end=end, progress=False)
    # print(df.tail())
    # print(df.index[-1])

    if df.empty:
        raise ValueError(f"No data downloaded for {ticker}")

    # Flatten MultiIndex: ('Close','AAPL') → 'Close'
    if isinstance(df.columns, pd.MultiIndex):
        df.columns = df.columns.get_level_values(0)

    # Use Close if Adj Close is missing
    if "Adj Close" in df.columns:
        col = "Adj Close"
    else:
        col = "Close"

    df = df[[col]].dropna()
    df.columns = ["Adj Close"]  # unify naming for rest of code
    return df


def compute_log_returns(df):
    returns = np.log(df["Adj Close"]).diff().dropna()
    returns.name = "log_return"
    return returns


# ---------------------------------------------------------
# 2. GAUSSIAN HMM TRAINING
# ---------------------------------------------------------
def fit_hmm(returns, n_states=2):
    scaler = StandardScaler()
    X = returns.values.reshape(-1, 1)
    X_scaled = scaler.fit_transform(X)

    model = GaussianHMM(
        n_components=n_states, covariance_type="full", n_iter=300, random_state=42
    )

    model.fit(X_scaled)
    hidden_states = model.predict(X_scaled)

    # Convert means back to original scale
    state_means_scaled = model.means_.flatten()
    state_means = scaler.inverse_transform(state_means_scaled.reshape(-1, 1)).flatten()

    # Variances back to original scale
    state_vars = []
    for i in range(n_states):
        var_scaled = model.covars_[i].flatten()[0]
        state_vars.append(var_scaled * (scaler.scale_[0] ** 2))

    return model, hidden_states, state_means, state_vars, scaler


# ---------------------------------------------------------
# 3. VISUALIZATION
# ---------------------------------------------------------
def plot_regimes(df, returns, states, ticker, means, out="hmm_output.png"):
    dates = returns.index
    cum_returns = np.exp(returns.cumsum())

    plt.figure(figsize=(14, 8))

    # Top: return series colored by state
    plt.subplot(2, 1, 1)
    plt.title(f"Gaussian HMM Market Regimes — {ticker}")
    for s in np.unique(states):
        plt.scatter(
            dates[states == s],
            returns[states == s],
            s=8,
            label=f"State {s} (mean={means[s]:.5f})",
        )
    plt.ylabel("Log Returns")
    plt.legend()

    # Bottom: cumulative return with background shading
    plt.subplot(2, 1, 2)
    plt.plot(dates, cum_returns, label="Cumulative Return", color="black")
    ymin, ymax = plt.ylim()
    for s in np.unique(states):
        mask = states == s
        plt.fill_between(dates, ymin, ymax, where=mask, alpha=0.15)
    plt.ylabel("Cumulative Return Index")
    plt.xlabel("Date")

    plt.tight_layout()
    plt.savefig(out)
    print(f"Plot saved: {out}")
    plt.close()


# ---------------------------------------------------------
# 4. MAIN EXECUTION
# ---------------------------------------------------------
def main():
    ticker = "AAPL"  # change to TESLA, SPY, NIFTY, BITCOIN, etc.
    df = download_data(ticker, start="2010-01-01")
    # print(df.columns)
    # print(df.head())
    returns = compute_log_returns(df)

    model, states, means, vars_, scaler = fit_hmm(returns, n_states=2)

    print("\n--- Gaussian HMM Model Summary ---")
    print("State Means (returns):", means)
    print("State Variances:", vars_)
    print("Transition Matrix:\n", model.transmat_, "\n")

    # Which regime is current?
    last_state = states[-1]
    print("Most recent hidden state:", last_state)
    print("Transition probabilities from this state:", model.transmat_[last_state])
    print("Most likely next state:", np.argmax(model.transmat_[last_state]))

    # Plot
    plot_regimes(df, returns, states, ticker, means)


if __name__ == "__main__":
    main()
