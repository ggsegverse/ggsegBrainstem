

<!-- README.md is generated from README.qmd. Please edit that file -->

# ggsegBrainstem <img src="man/figures/logo.png" align="right" height="138.5" />

<!-- badges: start -->

[![R-CMD-check](https://github.com/ggsegverse/ggsegBrainstem/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/ggsegverse/ggsegBrainstem/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

Brainstem nuclei atlases for the ggsegverse.

`aan()` is the Harvard Ascending Arousal Network Atlas, version 2.0, by
Edlow and Kinney: sixteen brainstem nuclei of the arousal network in
MNI152 space. Four lie on the midline (dorsal raphe, median raphe,
periaqueductal grey, ventral tegmental area) and six are paired (locus
coeruleus, laterodorsal tegmental nucleus, mesencephalic reticular
formation, parabrachial complex, pontis oralis, pedunculotegmental
nucleus). Labels are the source abbreviations in lower case, prefixed
`lh_`/`rh_` for the paired nuclei (`lh_lc`, `rh_ptg`) and bare for the
midline ones (`dr`, `pag`), and the `display` column carries the
spelled-out name. The colours are those of the published FreeSurfer
colour table. The atlas data are distributed under [CC0
1.0](https://creativecommons.org/publicdomain/zero/1.0/).

`levinson_bari()` is the Levinson-Bari limbic brainstem atlas: five
limbic nuclei segmented in over 200 HCP participants. Two lie on the
midline (dorsal raphe nucleus, periaqueductal grey) and three are paired
(locus coeruleus, nucleus tractus solitarius, ventral tegmental area).
The probabilistic source maps are thresholded at 0.25 and each voxel
takes the nucleus with the highest probability. **These maps carry no
licence statement at source.** They are redistributed here with
attribution to their authors, who should be contacted for terms of
reuse. The authors publish no colour table either, so the colours of
this atlas are generated for this package and are not theirs.

## Atlas Citation

> Edlow BL, Kinney HC (2023). “Harvard Ascending Arousal Network Atlas -
> Version 2.0.” *Dryad*. DOI:
> [10.5061/dryad.zw3r228d2](https://doi.org/10.5061/dryad.zw3r228d2)

> Edlow BL, Olchanyi M, Freeman HJ, et al. (2023). “Sustaining
> wakefulness: Brainstem connectivity in human consciousness.”
> *bioRxiv*. DOI:
> [10.1101/2023.07.13.548265](https://doi.org/10.1101/2023.07.13.548265)

> Levinson S, Miller M, Iftekhar A, Justo M, Arriola D, Wei W, Hazany S,
> Avecillas-Chasin JM, Kuhn TP, Horn A, Bari AA (2023). “A structural
> connectivity atlas of limbic brainstem nuclei.” *Frontiers in
> Neuroimaging*, 1, 1009399. DOI:
> [10.3389/fnimg.2022.1009399](https://doi.org/10.3389/fnimg.2022.1009399)

If you use this atlas in your work, please cite both the original atlas
publication and the ggseg package:

> Mowinckel AM, Vidal-Pineiro D (2020). “Visualization of Brain
> Statistics With R Packages ggseg and ggseg3d.” *Advances in Methods
> and Practices in Psychological Science*, 3(4), 466-483. DOI:
> [10.1177/2515245920928009](https://doi.org/10.1177/2515245920928009)

## Installation

We recommend installing the ggseg-atlases through the ggsegverse
[r-universe](https://ggsegverse.r-universe.dev/#builds):

``` r
options(repos = c(
  ggsegverse = "https://ggsegverse.r-universe.dev",
  CRAN = "https://cloud.r-project.org"
))

install.packages("ggsegBrainstem")
```

You can install this package from [GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("ggsegverse/ggsegBrainstem")
```

## Usage

``` r
library(ggseg.formats)
library(ggsegBrainstem)

plot(aan())
```

<img src="man/figures/README-plot-2d-1.png" style="width:100.0%" />

``` r
plot(levinson_bari())
```

<img src="man/figures/README-plot-2d-levinson-bari-1.png"
style="width:100.0%" />

## Code of Conduct

Please note that the ggsegBrainstem project is released with a
[Contributor Code of
Conduct](https://contributor-covenant.org/version/2/1/CODE_OF_CONDUCT.html).
By contributing to this project, you agree to abide by its terms.
