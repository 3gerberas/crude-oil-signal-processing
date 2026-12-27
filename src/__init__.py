"""The thesis pipeline.

Linear algebra runs on one thread, set here because the libraries read it when NumPy loads. The number of threads changes
the last digits of a least-squares fit, and the band model at a delay of six sessions amplifies them until its bootstrap
draws differ (S-023).
"""

import os

for _name in ("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "VECLIB_MAXIMUM_THREADS"):
    os.environ[_name] = "1"
