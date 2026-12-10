"""
File    : li_test.py
Folder  : code/Li_test_2009/
Paper   : Delnava, H., Kerstens, K., Kuosmanen, T. and Shen, Z. (2026),
          "Semi-parametric Estimation of Convex and Nonconvex By-Production
          Technologies"
Purpose : Li test of equality of the distributions of the efficiency scores
          of the convex and nonconvex models (Table 5 of the paper).
Author  : Haleh Delnava (translation from MATLAB to Python)
Based on: MATLAB function litest2009.m provided by Prof. K. Kerstens, from
          https://github.com/kepiej/DEAUtils (MIT license)
Source Paper  : Li, Q., Maasoumi, E., & Racine, J. (2009) A nonparametric test for
          equality of distributions with mixed categorical and continuous
          data. Journal of Econometrics, 148(2), 186-200.

"""

import numpy as np
from scipy.optimize import minimize


def _kern(d):
    return np.exp(-d**2 / 2) / np.sqrt(2 * np.pi)


def _kern_conv(d):
    return np.exp(-d**2 / 4) / np.sqrt(4 * np.pi)


def _prodkernel(kf, U, V, t):
    """Product kernel matrix (len(U) x len(V))."""
    est = np.ones((U.shape[0], V.shape[0]))
    for k in range(len(t)):
        est *= kf((U[:, k][:, None] - V[:, k][None, :]) / t[k]) / t[k]
    return est


def _helper(X, Y, bw):
    n1, n2 = X.shape[0], Y.shape[0]
    KXX = _prodkernel(_kern, X, X, bw); np.fill_diagonal(KXX, 0)
    KYY = _prodkernel(_kern, Y, Y, bw); np.fill_diagonal(KYY, 0)
    KXY = _prodkernel(_kern, X, Y, bw)
    KYX = KXY.T  # symmetric kernel

    I = (KXX.sum() / (n1 * (n1 - 1)) + KYY.sum() / (n2 * (n2 - 1))
         - (KXY.sum() + KYX.sum()) / (n1 * n2))
    Omega = 2 * n1 * n2 * np.prod(bw) * (
        (KXX**2).sum() / (n1**2 * (n1 - 1)**2)
        + (KYY**2).sum() / (n2**2 * (n2 - 1)**2)
        + ((KXY**2).sum() + (KYX**2).sum()) / (n1**2 * n2**2))
    return np.sqrt(n1 * n2 * np.prod(bw)) * I / np.sqrt(Omega)


def litest2009(X, Y, alpha=0.05, nboot=2000, bwmethod="lscv", seed=None):
    """Returns h, p, Tn, exitflag, bw  (same as the MATLAB function)."""
    X = np.asarray(X, float); Y = np.asarray(Y, float)
    if X.ndim == 1: X = X[:, None]
    if Y.ndim == 1: Y = Y[:, None]
    assert X.shape[1] == Y.shape[1], "X and Y must have the same number of columns!"
    rng = np.random.default_rng(seed)

    Z = np.vstack([X, Y])
    N = Z.shape[0]

    def lscv(t):
        t = np.abs(t)
        temp = _prodkernel(_kern, Z, Z, t); np.fill_diagonal(temp, 0)
        return (_prodkernel(_kern_conv, Z, Z, t).sum() / N**2
                - 2 / (N * (N - 1)) * temp.sum())

    def mlcv(t):
        t = np.abs(t)
        temp = _prodkernel(_kern, Z, Z, t)
        np.fill_diagonal(temp, np.nan)  # leave-one-out (original MATLAB gives log(0))
        return -np.nansum(np.log(temp + 1e-300)) / (N - 1)

    if bwmethod.lower() == "lscv":
        obj = lscv
    elif bwmethod.lower() == "mlcv":
        obj = mlcv
    else:
        print("Unknown bwmethod! Using lscv instead.")
        obj = lscv

    # Rule-of-thumb start bandwidth
    iqr = np.subtract(*np.percentile(Z, [75, 25], axis=0))
    starth = 0.9 * np.minimum(Z.std(axis=0, ddof=1), iqr / 1.349) * N ** (-1 / 5)
    starth[starth <= 1e-12] = 1e-3

    res = minimize(obj, starth, method="Nelder-Mead")
    bw, exitflag = np.abs(res.x), 1 if res.success else 0
    if exitflag != 1:
        res = minimize(obj, starth, method="L-BFGS-B",
                       bounds=[(0.1 * s, 10 * s) for s in starth])
        if res.success:
            bw, exitflag = res.x, 1
        else:
            print("Cross-validation did not find optimal bandwidth! Using rule-of-thumb.")
            bw, exitflag = starth, -1

    Tn = _helper(X, Y, bw)

    Tnboot = np.empty(nboot)
    for b in range(nboot):
        Xb = Z[rng.integers(0, N, X.shape[0])]
        Yb = Z[rng.integers(0, N, Y.shape[0])]
        Tnboot[b] = _helper(Xb, Yb, bw)

    p = np.mean(Tnboot > Tn)
    h = int(p <= alpha)
    return h, p, Tn, exitflag, bw


if __name__ == "__main__":
    rng = np.random.default_rng(1)
    a = rng.normal(0, 1, (100, 2)); b = rng.normal(0, 1, (100, 2))
    c = rng.normal(1, 1, (100, 2))
    print("same dist:", litest2009(a, b, nboot=300, seed=0))
    print("diff dist:", litest2009(a, c, nboot=300, seed=0))
