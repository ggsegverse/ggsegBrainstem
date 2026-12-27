# Levinson-Bari limbic brainstem atlas

Five limbic brainstem nuclei segmented by Levinson, Bari and colleagues
in over 200 HCP participants: the midline dorsal raphe nucleus and
periaqueductal grey, and the paired locus coeruleus, nucleus tractus
solitarius and ventral tegmental area. Drawn in one coronal and one
axial view with the surrounding brain in grey for anatomical context.
Contains 2D polygon geometry for
[`ggseg::geom_brain()`](https://ggsegverse.github.io/ggseg/reference/ggbrain.html)
and 3D mesh data for
[`ggseg3d::ggseg3d()`](https://ggsegverse.github.io/ggseg3d/reference/ggseg3d.html).

## Usage

``` r
levinson_bari()
```

## Value

A
[ggseg.formats::ggseg_atlas](https://ggsegverse.github.io/ggseg.formats/reference/ggseg_atlas.html)
object (subcortical).

## Details

The source maps are probabilistic and unthresholded. Each voxel is given
the nucleus with the highest probability, with a floor of 0.25: the
nucleus tractus solitarius peaks at 0.71, so a half-probability floor
would erase most of it. The three paired nuclei ship as one bilateral
map each and are split by the sign of the world x coordinate; the voxels
lying exactly on the midline plane are dropped rather than given to one
side.

Labels are the source abbreviations in lower case with a hemisphere
prefix for the paired nuclei (`lh_lc`, `rh_vta`) and none for the
midline ones (`drn`, `pag`); `display` carries the spelled-out name, in
corrected English where the source misspells it.

## Licence

The maps carry no licence statement at source. They are redistributed
here with attribution to their authors, who should be contacted for
terms of reuse.

## Palette

The authors publish no colour table, so the colours are generated for
this package (`data-raw/palettes/levinson_bari_generated.csv`) and are
not the authors'. Both sides of a nucleus share a colour.

## References

Levinson S, Miller M, Iftekhar A, Justo M, Arriola D, Wei W, Hazany S,
Avecillas-Chasin JM, Kuhn TP, Horn A, Bari AA (2023). A structural
connectivity atlas of limbic brainstem nuclei. *Frontiers in
Neuroimaging*, 1, 1009399.
([doi:10.3389/fnimg.2022.1009399](https://doi.org/10.3389/fnimg.2022.1009399)
)

## See also

Other ggseg_atlases:
[`aan()`](https://ggsegverse.github.io/ggsegBrainstem/reference/aan.md)

Other subcortical_atlases:
[`aan()`](https://ggsegverse.github.io/ggsegBrainstem/reference/aan.md)

## Examples

``` r
levinson_bari()
#> 
#> ── levinson_bari ggseg atlas ───────────────────────────────────────────────────
#> Type: subcortical
#> Regions: 5
#> Hemispheres: midline, left, right
#> Views: axial_3, coronal_1
#> Palette: ✔
#> Rendering: ✔ ggseg
#> ✔ ggseg3d (meshes)
#> ────────────────────────────────────────────────────────────────────────────────
#>      hemi region  label                            display
#> 1 midline    drn    drn               dorsal raphe nucleus
#> 2 midline    pag    pag                periaqueductal grey
#> 3    left     lc  lh_lc             locus coeruleus (left)
#> 4   right     lc  rh_lc            locus coeruleus (right)
#> 5    left    nts lh_nts  nucleus tractus solitarius (left)
#> 6   right    nts rh_nts nucleus tractus solitarius (right)
#> 7    left    vta lh_vta      ventral tegmental area (left)
#> 8   right    vta rh_vta     ventral tegmental area (right)
ggseg.formats::atlas_labels(levinson_bari())
#> [1] "drn"    "pag"    "lh_lc"  "rh_lc"  "lh_nts" "rh_nts" "lh_vta" "rh_vta"
plot(levinson_bari())
```
