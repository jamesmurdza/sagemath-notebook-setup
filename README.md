# Project

## SageMath Jupyter Notebook

This repo is set up to run a SageMath-enabled Jupyter Notebook server, with
notebooks saved to `notebooks/` so they're version-controlled alongside the code.

All notebooks are pinned to and tested against **SageMath 10.7**
(see `environment.yml`). Needs roughly 8GB of free disk.

### First-time setup (installs the pinned environment via micromamba/conda-forge)

```bash
./setup.sh
```

This creates a `sage107` conda-forge environment from `environment.yml`
(micromamba is downloaded automatically if not already present). We use
conda-forge rather than apt because apt's `sagemath` package version isn't
pinnable — it's whatever the distro happens to ship — so it can't guarantee
the SageMath 10.7 version these notebooks are tested against.

**Known dependency pin:** `environment.yml` pins `mpmath<1.4`. Newer mpmath
(1.4.x) paired with `gmpy2 2.2.x` crashes with
`AssertionError: assert type(man) == MPZ` when evaluating `bessel_Y` (e.g.
plotting it or using `find_root` on it, as in Sheet 2.4) — a dependency
interop bug, not a notebook bug. Don't bump `mpmath` past `1.4` without
re-testing Sheet 2.4 end-to-end.

### Start the notebook server

```bash
./start-notebook.sh
```

This serves notebooks from `./notebooks` on port 8888 (override with
`JUPYTER_PORT=xxxx ./start-notebook.sh`). No auth token/password is set —
only use this in a trusted/sandboxed environment. When creating a new
notebook, pick the **SageMath** kernel to get Sage's math functions.

Logs are written to `/tmp/logs/jupyter.log`.
