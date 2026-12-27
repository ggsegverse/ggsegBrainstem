# Create the Harvard Ascending Arousal Network (AAN) v2.0 atlas for ggseg
#
# Source: Edlow BL, Kinney HC (2023). Harvard Ascending Arousal Network
#   Atlas - Version 2.0. Dryad. https://doi.org/10.5061/dryad.zw3r228d2
#   (CC0-1.0). Companion paper: Edlow et al. (2023), bioRxiv,
#   https://doi.org/10.1101/2023.07.13.548265
#
# Dryad refuses scripted downloads, so the build falls back to CANlab's
# mirror. Whichever source answers, every file is checked against the
# sha256 Dryad publishes (data-raw/aan_dryad_sha256.tsv), so the mirror is
# only ever trusted when it is byte-identical to the original.
#
# The published combined volume is used as-is: it already resolves the
# source's per-nucleus quirks (AAN_PTg_L ships as the bilateral mask, and the
# two voxels both DR and PAG claim are PAG's), so no mask arithmetic is
# repeated here. Its ids (7201-7204 midline, 73xx left, 74xx right) are
# remapped to 1..16 and the nuclei embedded in the fsaverage5 aseg with
# prepare_subcortical_mni152(), which gives them a grey brain backdrop.
#
# Requires: ggseg.extra, ggseg.formats, FreeSurfer 7.4.1 with fsaverage5.
#
# Run with: Rscript data-raw/make_aan.R

library(ggseg.extra)
library(ggseg.formats)

future::plan(future::sequential)
progressr::handlers("cli")
progressr::handlers(global = TRUE)

fs_home <- Sys.getenv("FREESURFER_HOME", "/Applications/freesurfer/7.4.1")
Sys.setenv(FREESURFER_HOME = fs_home)
Sys.setenv(SUBJECTS_DIR = file.path(fs_home, "subjects"))

data_raw <- here::here("data-raw")
source_dir <- file.path(data_raw, "source")
dir.create(source_dir, showWarnings = FALSE, recursive = TRUE)

checksums <- utils::read.delim(file.path(data_raw, "aan_dryad_sha256.tsv"))
lut_src <- utils::read.delim(file.path(data_raw, "aan_lut.tsv"))

dryad_url <- function(file) {
  id <- checksums$dryad_file_id[match(file, checksums$file)]
  sprintf("https://datadryad.org/api/v2/files/%d/download", id)
}
canlab_url <- function(file) {
  paste0(
    "https://raw.githubusercontent.com/canlab/Neuroimaging_Pattern_Masks/",
    "master/Atlases_and_parcellations/2023_harvard_aan_brainstem_atlas/src/",
    file,
    ".gz"
  )
}

# gzfile() reads plain files too, so the digest is of the decompressed
# content whichever source the file came from.
sha256_content <- function(path) {
  con <- gzfile(path, "rb")
  on.exit(close(con))
  digest::digest(
    readBin(con, "raw", n = 1e8),
    algo = "sha256",
    serialize = FALSE
  )
}

verify_source <- function(path, file) {
  expected <- checksums$sha256[match(file, checksums$file)]
  actual <- sha256_content(path)
  if (!identical(actual, expected)) {
    cli::cli_abort(c(
      "{.path {path}} does not match the sha256 Dryad publishes.",
      "x" = "Expected {.val {expected}}, got {.val {actual}}."
    ))
  }
  cli::cli_alert_success("{.file {file}} matches the Dryad sha256")
  invisible(path)
}

fetch_source <- function(file) {
  from_dryad <- file.path(source_dir, file)
  from_canlab <- file.path(source_dir, paste0(file, ".gz"))
  for (have in c(from_dryad, from_canlab)) {
    if (file.exists(have)) {
      return(verify_source(have, file))
    }
  }
  got <- tryCatch(
    {
      utils::download.file(
        dryad_url(file),
        from_dryad,
        mode = "wb",
        quiet = TRUE
      )
      from_dryad
    },
    error = function(e) NULL,
    warning = function(w) NULL
  )
  if (is.null(got)) {
    unlink(from_dryad)
    cli::cli_alert_info("Dryad refused the download; using the CANlab mirror")
    utils::download.file(
      canlab_url(file),
      from_canlab,
      mode = "wb",
      quiet = TRUE
    )
    got <- from_canlab
  }
  verify_source(got, file)
}

volume_file <- fetch_source("AAN_Brainstem_MNI152_1mm_v2p0.nii")

# ---- Palette ---------------------------------------------------------------
# Dryad publishes a FreeSurfer colour LUT for the atlas but refuses scripted
# downloads, so its colours are committed per nucleus in
# palettes/aan_colour_table.csv. The original file is preferred whenever it
# has been placed beside it by hand.
published_lut <- file.path(
  data_raw,
  "palettes",
  "AAN_Brainstem_v2p0_Color_LUT_FreeSurfer.txt"
)
if (file.exists(published_lut)) {
  verify_source(published_lut, basename(published_lut))
  fs_lut <- read_lut(published_lut)
  rows <- match(lut_src$dryad_id, fs_lut$idx)
  stopifnot("Published LUT lacks an AAN id" = !anyNA(rows))
  colour_rgb <- fs_lut[rows, c("R", "G", "B")]
  cli::cli_alert_success("Palette: published FreeSurfer LUT file")
} else {
  colour_table <- utils::read.csv(
    file.path(data_raw, "palettes", "aan_colour_table.csv"),
    comment.char = "#"
  )
  rows <- pmax(
    match(lut_src$dryad_id, colour_table$code_left_or_midline, nomatch = 0L),
    match(lut_src$dryad_id, colour_table$code_right, nomatch = 0L)
  )
  stopifnot("Colour table lacks an AAN id" = all(rows > 0L))
  colour_rgb <- colour_table[rows, c("R", "G", "B")]
  cli::cli_alert_success("Palette: published colours from aan_colour_table.csv")
}

# ---- Label volume ------------------------------------------------------------
# Ids 1..16 collide with aseg ids once stamped into it, so the build carries
# them with an offset clear of everything the aseg labels.
id_offset <- 300L

vol <- RNifti::readNifti(volume_file)
arr <- as.array(vol)
stopifnot(setequal(setdiff(unique(as.integer(arr)), 0L), lut_src$dryad_id))
remapped <- match(as.integer(arr), lut_src$dryad_id, nomatch = 0L)
remapped[remapped > 0L] <- remapped[remapped > 0L] + id_offset
dim(remapped) <- dim(arr)

work_dir <- file.path(data_raw, "aan")
unlink(work_dir, recursive = TRUE)
dir.create(work_dir, showWarnings = FALSE, recursive = TRUE)
label_file <- file.path(work_dir, "aan_labels.nii.gz")
RNifti::writeNifti(RNifti::asNifti(remapped, reference = vol), label_file)

lut <- data.frame(
  idx = lut_src$id + id_offset,
  label = lut_src$label,
  R = as.integer(colour_rgb$R),
  G = as.integer(colour_rgb$G),
  B = as.integer(colour_rgb$B),
  A = 0L,
  hemi = lut_src$hemi,
  display = lut_src$name,
  stringsAsFactors = FALSE
)

# ---- Build -------------------------------------------------------------------
cli::cli_h1("AAN v2.0 brainstem nuclei")

# Nothing in the aseg is blanked: the nuclei subdivide nothing the aseg lumps
# and the brainstem around them is the backdrop they need.
merged <- prepare_subcortical_mni152(
  input_volume = label_file,
  replace_idx = integer(0),
  idx = lut$idx,
  lut = lut,
  output_file = file.path(work_dir, "aan_in_aseg.nii.gz")
)

views <- subcortical_views(
  merged$volume,
  idx = lut$idx,
  coronal = 3,
  axial = 3,
  sagittal = 2,
  pad = 2
)

raw <- create_subcortical_from_volume(
  input_volume = merged,
  atlas_name = "aan",
  output_dir = work_dir,
  views = views,
  anatomical_space = "mni305",
  skip_existing = FALSE,
  cleanup = FALSE
)

# The nuclei are a few millimetres across, so a slab catches each as a dot.
# The axial and coronal slabs drawing most of them are kept; a third is added
# only when those two miss one, and it is the slab recovering most of them.
keep_busiest_views <- function(atlas, base) {
  pg <- atlas_polygons(atlas)
  parcels <- atlas_labels(atlas)
  all_views <- atlas_views(atlas)
  drawn_in <- lapply(stats::setNames(all_views, all_views), function(v) {
    pg$label[vapply(pg$geometry, function(g) v %in% g$view, TRUE)]
  })
  missing <- setdiff(parcels, unlist(drawn_in[base]))
  extra <- setdiff(all_views, base)
  gain <- vapply(drawn_in[extra], function(x) length(intersect(x, missing)), 1L)
  keep <- if (max(gain) > 0L) c(base, names(which.max(gain))) else base
  atlas_view_keep(atlas, keep)
}

aan <- raw |>
  atlas_region_op(
    x = "Cerebral-Cortex$",
    y = "Cerebral-White-Matter$",
    action = "difference",
    into = "cortex"
  ) |>
  atlas_region_remove(
    paste(
      "Cerebral-Cortex$",
      "Cerebral-White-Matter",
      "WM-hypointensities",
      "-Ventricle",
      "-Vent$",
      "CSF",
      "choroid-plexus",
      "vessel",
      "CC_",
      sep = "|"
    ),
    match_on = "label"
  ) |>
  atlas_view_gather() |>
  keep_busiest_views(base = c("axial_2", "coronal_1")) |>
  atlas_dilate(0.6, exclude = context()) |>
  atlas_simplify(keep = 0.2, pattern = context()) |>
  atlas_simplify(keep = 0.35, exclude = context()) |>
  atlas_smooth(smoothness = 0.3, pattern = context()) |>
  atlas_smooth(smoothness = 0.9, exclude = context())

undrawn <- atlas_undrawn(aan)
cli::cli_alert_info(
  "{length(atlas_labels(aan))} nuclei in {.val {atlas_views(aan)}}; \\
   undrawn: {.val {undrawn}}"
)

.aan <- aan
usethis::use_data(.aan, internal = TRUE, overwrite = TRUE, compress = "xz")
