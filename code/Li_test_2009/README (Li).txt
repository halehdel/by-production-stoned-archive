Li test (Python)
================

Python implementation of the nonparametric test for equality of two
distributions of Li, Maasoumi & Racine (2009).

The unknown densities are estimated with Gaussian kernels, the bandwidth is
chosen by cross-validation (least-squares "lscv" or maximum-likelihood
"mlcv"), and p-values are obtained by a bootstrap on the pooled sample.

This is a port of the MATLAB code by Pieter Jan Kerstens (2017-2019).
The original MATLAB code is available at:

https://github.com/kepiej/DEAUtils

Note >> the likelihood cross-validation (mlcv) uses a proper leave-one-out
estimate, because the original MATLAB version takes the log of the zeroed
diagonal.


Requirements
------------
Python 3 with numpy and scipy:

    pip install numpy scipy

To read Excel files (as in the example below), also install:

    pip install pandas openpyxl


Usage
-----
    from litest2009 import litest2009

    h, p, Tn, exitflag, bw = litest2009(X, Y, alpha=0.05, nboot=2000,
                                        bwmethod="lscv", seed=123)

Inputs:
    X, Y      samples, arrays of shape (n1,) / (n1, p) and (n2,) / (n2, p)
              (same number of columns; continuous variables only)
    alpha     significance level (default 0.05)
    nboot     number of bootstrap replications (default 2000)
    bwmethod  "lscv" (default) or "mlcv"
    seed      random seed for reproducible bootstrap p-values (optional)

Outputs:
    h         1 = reject H0 (distributions differ), 0 = do not reject
    p         bootstrap p-value
    Tn        test statistic (asymptotically N(0,1) under H0);
              compare with 1.28 (10%), 1.64 (5%), 2.33 (1%)
    exitflag  1 = bandwidth search converged, -1 = rule-of-thumb used
    bw        kernel bandwidth(s)


Example with an Excel file
--------------------------
    import pandas as pd
    from litest2009 import litest2009

    d = pd.read_excel("data.xlsx", sheet_name="Sheet1")
    X = d["X"].dropna().values
    Y = d["Y"].dropna().values

    h, p, Tn, exitflag, bw = litest2009(X, Y, seed=123)
    print(h, p, Tn, bw)


Notes
-----
- A p-value of 0.000 means no bootstrap statistic exceeded the observed Tn,
  i.e. p < 1/nboot.
- Repeated values (ties, e.g. many zeros) can make the lscv bandwidth very
  small. It is good practice to check the results with bwmethod="mlcv" too.
- Only continuous data are supported (Gaussian kernel on every column).


Reference
---------
Li, Q., Maasoumi, E., & Racine, J. S. (2009). A nonparametric test for
equality of distributions with mixed categorical and continuous data.
Journal of Econometrics, 148, 186-200.
https://doi.org/10.1016/j.jeconom.2008.10.007
