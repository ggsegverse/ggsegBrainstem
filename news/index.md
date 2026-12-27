# Changelog

## ggsegBrainstem 0.0.0.9001

- Added
  [`aan()`](https://ggsegverse.github.io/ggsegBrainstem/reference/aan.md),
  the Harvard Ascending Arousal Network Atlas version 2.0 (Edlow and
  Kinney 2023, CC0 1.0): 16 brainstem nuclei, four midline and six per
  side, embedded in the fsaverage5 aseg for grey anatomical context and
  drawn in one axial and one coronal view, with the colours of the
  published FreeSurfer colour table. The source is verified against the
  sha256 Dryad publishes whether it comes from Dryad or from the CANlab
  mirror.
- Added
  [`levinson_bari()`](https://ggsegverse.github.io/ggsegBrainstem/reference/levinson_bari.md),
  the Levinson-Bari limbic brainstem atlas (Levinson and colleagues
  2023): eight labels for five limbic nuclei, two midline and three per
  side, thresholded at a probability of 0.25 and drawn in one coronal
  and one axial view. The maps carry no licence statement at source and
  are redistributed with attribution only; their colours are generated
  here, as the authors publish none.
- Package scaffolded with
  [`ggseg.extra::setup_atlas_repo()`](https://ggsegverse.github.io/ggseg.extra/reference/setup_atlas_repo.html)
