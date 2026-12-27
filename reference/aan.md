# Harvard Ascending Arousal Network Atlas (version 2.0)

Sixteen brainstem nuclei of the ascending arousal network, delineated by
Edlow and Kinney in MNI152 space: the midline dorsal raphe, median
raphe, periaqueductal grey and ventral tegmental area, and the paired
locus coeruleus, laterodorsal tegmental nucleus, mesencephalic reticular
formation, parabrachial complex, pontis oralis and pedunculotegmental
nucleus. Drawn in one axial and one coronal view with the surrounding
brain in grey for anatomical context. Contains 2D polygon geometry for
[`ggseg::geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.html)
and 3D mesh data for
[`ggseg3d::ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.html).

## Usage

``` r
aan()
```

## Value

A
[ggseg.formats::ggseg_atlas](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.html)
object (subcortical).

## Details

Labels are the source abbreviations in lower case with a hemisphere
prefix for the paired nuclei (`lh_lc`, `rh_ptg`) and none for the
midline ones (`dr`, `pag`); `display` carries the spelled-out source
name. Colours are those of the published FreeSurfer colour table. The
atlas data are distributed under CC0 1.0, so they carry no licence
conditions of their own.

## References

Edlow BL, Kinney HC (2023). Harvard Ascending Arousal Network Atlas -
Version 2.0. *Dryad*.
([doi:10.5061/dryad.zw3r228d2](https://doi.org/10.5061/dryad.zw3r228d2)
)

Edlow BL, Olchanyi M, Freeman HJ, et al. (2023). Sustaining wakefulness:
Brainstem connectivity in human consciousness. *bioRxiv*.
([doi:10.1101/2023.07.13.548265](https://doi.org/10.1101/2023.07.13.548265)
)

## See also

Other ggseg_atlases:
[`levinson_bari()`](https://ggsegverse.github.io/ggsegBrainstem/reference/levinson_bari.md)

Other subcortical_atlases:
[`levinson_bari()`](https://ggsegverse.github.io/ggsegBrainstem/reference/levinson_bari.md)

## Examples

``` r
aan()
#> 
#> ── aan ggseg atlas ─────────────────────────────────────────────────────────────
#> Type: subcortical
#> Regions: 10
#> Hemispheres: midline, left, right
#> Views: axial_2, coronal_1
#> Palette: ✔
#> Rendering: ✔ ggseg
#> ✔ ggseg3d (meshes)
#> ────────────────────────────────────────────────────────────────────────────────
#>       hemi region   label                                   display
#> 1  midline     dr      dr                              dorsal raphe
#> 2  midline    mnr     mnr                              median raphe
#> 3  midline    pag     pag                       periaqueductal grey
#> 4  midline    vta     vta                    ventral tegmental area
#> 5     left     lc   lh_lc                    locus coeruleus (left)
#> 6    right     lc   rh_lc                   locus coeruleus (right)
#> 7     left   ldtg lh_ldtg     laterodorsal tegmental nucleus (left)
#> 8    right   ldtg rh_ldtg    laterodorsal tegmental nucleus (right)
#> 9     left    mrt  lh_mrt  mesencephalic reticular formation (left)
#> 10   right    mrt  rh_mrt mesencephalic reticular formation (right)
#> ... with 6 more rows
ggseg.formats::atlas_labels(aan())
#>  [1] "dr"      "mnr"     "pag"     "vta"     "lh_lc"   "rh_lc"   "lh_ldtg"
#>  [8] "rh_ldtg" "lh_mrt"  "rh_mrt"  "lh_pbc"  "rh_pbc"  "lh_pno"  "rh_pno" 
#> [15] "lh_ptg"  "rh_ptg" 
plot(aan())
```
