#' Harvard Ascending Arousal Network Atlas (version 2.0)
#'
#' Sixteen brainstem nuclei of the ascending arousal network, delineated by
#' Edlow and Kinney in MNI152 space: the midline dorsal raphe, median raphe,
#' periaqueductal grey and ventral tegmental area, and the paired locus
#' coeruleus, laterodorsal tegmental nucleus, mesencephalic reticular
#' formation, parabrachial complex, pontis oralis and pedunculotegmental
#' nucleus. Drawn in one axial and one coronal view with the surrounding
#' brain in grey for anatomical context. Contains 2D polygon geometry for
#' [ggseg::geom_brain()] and 3D mesh data for [ggseg3d::ggseg3d()].
#'
#' Labels are the source abbreviations in lower case with a hemisphere
#' prefix for the paired nuclei (`lh_lc`, `rh_ptg`) and none for the midline
#' ones (`dr`, `pag`); `display` carries the spelled-out source name. Colours
#' are those of the published FreeSurfer colour table. The atlas data are
#' distributed under CC0 1.0, so they carry no licence conditions of their own.
#'
#' @family ggseg_atlases
#' @family subcortical_atlases
#'
#' @references Edlow BL, Kinney HC (2023). Harvard Ascending Arousal Network
#'   Atlas - Version 2.0. *Dryad*. (\doi{10.5061/dryad.zw3r228d2})
#'
#'   Edlow BL, Olchanyi M, Freeman HJ, et al. (2023). Sustaining wakefulness:
#'   Brainstem connectivity in human consciousness. *bioRxiv*.
#'   (\doi{10.1101/2023.07.13.548265})
#'
#' @return A [ggseg.formats::ggseg_atlas] object (subcortical).
#' @export
#' @examples
#' aan()
#' ggseg.formats::atlas_labels(aan())
#' plot(aan())
aan <- function() .aan # nolint: object_usage_linter.

#' Levinson-Bari limbic brainstem atlas
#'
#' Five limbic brainstem nuclei segmented by Levinson, Bari and colleagues
#' in over 200 HCP participants: the midline dorsal raphe nucleus and
#' periaqueductal grey, and the paired locus coeruleus, nucleus tractus
#' solitarius and ventral tegmental area. Drawn in one coronal and one axial
#' view with the surrounding brain in grey for anatomical context. Contains
#' 2D polygon geometry for [ggseg::geom_brain()] and 3D mesh data for
#' [ggseg3d::ggseg3d()].
#'
#' The source maps are probabilistic and unthresholded. Each voxel is given
#' the nucleus with the highest probability, with a floor of 0.25: the
#' nucleus tractus solitarius peaks at 0.71, so a half-probability floor
#' would erase most of it. The three paired nuclei ship as one bilateral map
#' each and are split by the sign of the world x coordinate; the voxels lying
#' exactly on the midline plane are dropped rather than given to one side.
#'
#' Labels are the source abbreviations in lower case with a hemisphere prefix
#' for the paired nuclei (`lh_lc`, `rh_vta`) and none for the midline ones
#' (`drn`, `pag`); `display` carries the spelled-out name, in corrected
#' English where the source misspells it.
#'
#' @section Licence:
#' The maps carry no licence statement at source. They are redistributed
#' here with attribution to their authors, who should be contacted for terms
#' of reuse.
#'
#' @section Palette:
#' The authors publish no colour table, so the colours are generated for
#' this package (`data-raw/palettes/levinson_bari_generated.csv`) and are
#' not the authors'. Both sides of a nucleus share a colour.
#'
#' @family ggseg_atlases
#' @family subcortical_atlases
#'
#' @references Levinson S, Miller M, Iftekhar A, Justo M, Arriola D, Wei W,
#'   Hazany S, Avecillas-Chasin JM, Kuhn TP, Horn A, Bari AA (2023). A
#'   structural connectivity atlas of limbic brainstem nuclei. *Frontiers in
#'   Neuroimaging*, 1, 1009399. (\doi{10.3389/fnimg.2022.1009399})
#'
#' @return A [ggseg.formats::ggseg_atlas] object (subcortical).
#' @export
#' @examples
#' levinson_bari()
#' ggseg.formats::atlas_labels(levinson_bari())
#' plot(levinson_bari())
levinson_bari <- function() {
  .levinson_bari # nolint: object_usage_linter.
}
