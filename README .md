
## Overview

The paper estimates by-production (BP) technologies with convex (CNLS / Residual-CNLS) and nonconvex (INLS / Residual-INLS) semi-parametric estimators, in deterministic and stochastic (StoNED) versions. It is applied to 47 Chinese cities over 2011-2019. This archive contains the data and the code used to produce the results.

## Repository contents

| Path | Description |
|---|---|
| `chinese_cities_2011_2019.xlsx` | Data set (47 cities, 2011-2019, 423 observations) |
| `README_data.txt` | Description of the data |
| `code/convex_by_production/` | GAMS models for the convex BP technology (economic and environmental frontiers) |
| `code/nonconvex_by_production/` | GAMS models for the nonconvex BP technology |
| `code/stoned_steps_2-4/` | Steps 2-4 of the StoNED procedure |
| `code/predictive-power/` | Out-of-sample predictive power (RMSE) of the convex and nonconvex estimators |
| `code/Li_test_2009/` | Python implementation of the Li, Maasoumi and Racine (2009) test for equality of distributions |
| `code/box-plot.py` | Python script for the box plots of efficiency scores |
| `code/4_gams_features.pdf` | Documentation of the GAMS features used |

Each folder has its own README with details where available.

## Data

Balanced panel of 47 Chinese cities, 2011-2019 (423 city-year observations).

- Inputs: current assets, fixed assets, total labor, energy consumption.
- Desirable output: total profit.
- Undesirable output: carbon dioxide (CO2) emissions.

See `README_data.txt` for variable definitions, units and sources.

## Software requirements

- GAMS for the estimation models. A GAMS license is not included in this repository; users must install GAMS and use their own license (see https://www.gams.com).
- Python 3 for the Li test, the predictive power evaluation and the box plots. Install the packages with:

```
pip install -r requirements.txt
```

## How to reproduce the results

1. Estimate the convex and nonconvex BP models with the GAMS files in `code/convex_by_production/` and `code/nonconvex_by_production/`.
2. Run the StoNED steps 2-4 in `code/stoned_steps_2-4/`.
3. Evaluate out-of-sample predictive power with the files in `code/predictive-power/`.
4. Test equality of the efficiency distributions with the Li test in `code/Li_test_2009/`.
5. Create the box plots with `code/box-plot.py`.

Paths to the data file in the GAMS and Python scripts may need to be adjusted to the location where you saved the data.

## Li test

`code/Li_test_2009/` contains a Python port of the MATLAB function `litest2009` by Pieter Jan Kerstens. The original MATLAB code is available at https://github.com/kepiej/DEAUtils.

## References

- Johnson, A. L., & Kuosmanen, T. (2015). An introduction to CNLS and StoNED methods for efficiency analysis: Economic insights and computational aspects. In S. Ray, S. Kumbhakar, & P. Dua (Eds.), *Benchmarking for Performance Evaluation*. Springer, New Delhi. https://doi.org/10.1007/978-81-322-2253-8_3
- Kuosmanen, T., & Kortelainen, M. (2012). Stochastic non-smooth envelopment of data: Semi-parametric frontier estimation subject to shape constraints. *Journal of Productivity Analysis*, 38, 11-28.
- Li, Q., Maasoumi, E., & Racine, J. S. (2009). A nonparametric test for equality of distributions with mixed categorical and continuous data. *Journal of Econometrics*, 148, 186-200. https://doi.org/10.1016/j.jeconom.2008.10.007


