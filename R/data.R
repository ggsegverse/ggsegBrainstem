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
