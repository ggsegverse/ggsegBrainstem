# Create the Levinson-Bari limbic brainstem atlas for ggseg
#
# Source: five probabilistic maps (LC, NTS, VTA, PAG, DRN) from the Bari
#   lab's public Google Drive folder 1aC1wDXdrn848xLiHnAf0fqquYiXVDLLC,
#   linked from the UCLA Bari lab page. Paper: Levinson S, Miller M,
#   Iftekhar A, et al. (2023). A structural connectivity atlas of limbic
#   brainstem nuclei. Front Neuroimaging 1:1009399.
#   https://doi.org/10.3389/fnimg.2022.1009399
#
# Licence: the maps carry no licence statement at source -- not on the
#   Drive folder, not in the contents spreadsheet, not on the lab page.
#   They are redistributed here with attribution only; anyone reusing them
#   should contact the Bari lab for terms.
#
# Drive is tried first and the CANlab mirror second; whichever answers,
# every map is checked against the sha256 of its decompressed content
# (data-raw/levinson_bari_sha256.tsv), which both sources match.
#
# The maps are probabilistic with no threshold applied; the source
# recommends a minimum between 10 and 90 per cent. A voxel is given the
# nucleus with the highest probability, with a floor of 0.25: NTS peaks at
# only 0.71, so the obvious 0.5 would erase most of it.
#
# LC, NTS and VTA each ship as one bilateral map, split here by the sign of
# world x. The 187 voxels sitting exactly at x = 0 (NTS 50, VTA 137) are
# dropped: the x = 0 plane is the midline itself, and handing them to one
# side -- or to the side with more mass, which is the same side -- is a
# left/right bias in a nucleus whose asymmetry is the thing a user reads.
#
# Requires: ggseg.extra, ggseg.formats, FreeSurfer 7.4.1 with fsaverage5.
#
# Run with: Rscript data-raw/make_levinson_bari.R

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

checksums <- utils::read.delim(
  file.path(data_raw, "levinson_bari_sha256.tsv")
)
lut_src <- utils::read.delim(file.path(data_raw, "levinson_bari_lut.tsv"))

drive_url <- function(file) {
  id <- checksums$drive_id[match(file, checksums$file)]
  paste0("https://drive.google.com/uc?export=download&id=", id)
}
canlab_url <- function(file) {
  paste0(
    "https://raw.githubusercontent.com/canlab/Neuroimaging_Pattern_Masks/",
    "master/Atlases_and_parcellations/",
    "2023_levinson_bari_limbic_brainstem_atlas/src/",
    file
  )
}

# The two sources gzip the same image differently, so the digest is of the
# decompressed content; these maps decompress to 231 MB.
sha256_content <- function(path) {
  con <- gzfile(path, "rb")
  on.exit(close(con))
  digest::digest(
    readBin(con, "raw", n = 3e8),
    algo = "sha256",
    serialize = FALSE
  )
}

verify_source <- function(path, file, abort = TRUE) {
  expected <- checksums$sha256[match(file, checksums$file)]
  actual <- sha256_content(path)
  if (!identical(actual, expected)) {
    if (!abort) {
      return(FALSE)
    }
    cli::cli_abort(c(
      "{.path {path}} does not match the published sha256.",
      "x" = "Expected {.val {expected}}, got {.val {actual}}."
    ))
  }
  cli::cli_alert_success("{.file {file}} matches the published sha256")
  TRUE
}

fetch_source <- function(file) {
  dest <- file.path(source_dir, file)
  if (file.exists(dest) && verify_source(dest, file)) {
    return(dest)
  }
  ok <- tryCatch(
    {
      utils::download.file(drive_url(file), dest, mode = "wb", quiet = TRUE)
      verify_source(dest, file, abort = FALSE)
    },
    error = function(e) FALSE,
    warning = function(w) FALSE
  )
  if (!ok) {
    unlink(dest)
    cli::cli_alert_info("Drive refused the download; using the CANlab mirror")
    utils::download.file(canlab_url(file), dest, mode = "wb", quiet = TRUE)
    verify_source(dest, file)
  }
  dest
}

map_files <- vapply(checksums$file, fetch_source, "")
nuclei <- c("lc", "nts", "vta", "pag", "drn")

# ---- Palette ---------------------------------------------------------------
colour_table <- utils::read.csv(
  file.path(data_raw, "palettes", "levinson_bari_generated.csv"),
  comment.char = "#"
)
rows <- match(lut_src$nucleus, colour_table$nucleus)
stopifnot("Colour table lacks a nucleus" = !anyNA(rows))
colour_rgb <- colour_table[rows, c("R", "G", "B")]

# ---- Label volume ------------------------------------------------------------
# Ids 1..8 collide with aseg ids once stamped into it, so the build carries
# them with an offset clear of everything the aseg labels.
id_offset <- 300L
prob_floor <- 0.25

p_max <- NULL
p_which <- NULL
for (i in seq_along(nuclei)) {
  v <- as.vector(RNifti::readNifti(map_files[[i]]))
  if (is.null(p_max)) {
    p_max <- v
    p_which <- ifelse(v > 0, 1L, 0L)
  } else {
    better <- v > p_max
    p_max[better] <- v[better]
    p_which[better] <- i
  }
  rm(v)
  gc(FALSE)
}

ref <- RNifti::readNifti(map_files[[1]])
dims <- dim(ref)
world_x <- as.vector(array(
  RNifti::xform(ref)[1, 1] *
    (slice.index(array(0L, dims), 1) - 1) +
    RNifti::xform(ref)[1, 4],
  dims
))

nucleus <- rep(NA_character_, length(p_which))
nucleus[p_which > 0L] <- nuclei[p_which[p_which > 0L]]
lateral <- nucleus %in% c("lc", "nts", "vta")
side <- ifelse(world_x < 0, "lh_", "rh_")
full <- ifelse(lateral, paste0(side, nucleus), nucleus)

keep <- !is.na(nucleus) & p_max >= prob_floor & !(lateral & world_x == 0)
cli::cli_alert_info(
  "floor {prob_floor}: {sum(keep)} voxels; \\
   {sum(!is.na(nucleus) & p_max >= prob_floor & lateral & world_x == 0)} \\
   midline-plane voxels dropped"
)

lab <- integer(length(keep))
lab[keep] <- match(full[keep], lut_src$label) + id_offset
print(table(full[keep]))

work_dir <- file.path(data_raw, "levinson_bari")
unlink(work_dir, recursive = TRUE)
dir.create(work_dir, showWarnings = FALSE, recursive = TRUE)
label_file <- file.path(work_dir, "levinson_bari_labels.nii.gz")
dim(lab) <- dims
RNifti::writeNifti(RNifti::asNifti(lab, reference = ref), label_file)
rm(p_max, p_which, nucleus, lateral, side, full, keep, lab)
gc(FALSE)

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
cli::cli_h1("Levinson-Bari limbic brainstem nuclei")

# Nothing in the aseg is blanked: the nuclei subdivide nothing the aseg lumps
# and the brainstem around them is the backdrop they need.
merged <- prepare_subcortical_mni152(
  input_volume = label_file,
  replace_idx = integer(0),
  idx = lut$idx,
  lut = lut,
  output_file = file.path(work_dir, "levinson_bari_in_aseg.nii.gz")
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
  atlas_name = "levinson_bari",
  output_dir = work_dir,
  views = views,
  anatomical_space = "mni305",
  skip_existing = FALSE,
  cleanup = FALSE
)

# The nuclei are a few millimetres across, so a slab catches each as a dot.
# The coronal and axial slabs drawing most of them are kept (coronal_1 has
# every nucleus but the VTA, axial_3 has every one but the NTS); a third is
# added only when those two miss one, and it is the slab recovering most.
keep_busiest_views <- function(atlas, base) {
  pg <- atlas_polygons(atlas)
  parcels <- atlas_core(atlas)$label
  all_views <- atlas_views(atlas)
  drawn_in <- lapply(stats::setNames(all_views, all_views), function(v) {
    pg$label[vapply(pg$geometry, function(g) v %in% g$view, TRUE)]
  })
  print(vapply(drawn_in, function(x) length(intersect(x, parcels)), 1L))
  missing <- setdiff(parcels, unlist(drawn_in[base]))
  extra <- setdiff(all_views, base)
  gain <- vapply(drawn_in[extra], function(x) length(intersect(x, missing)), 1L)
  keep <- if (max(gain) > 0L) c(base, names(which.max(gain))) else base
  atlas_view_keep(atlas, keep)
}

levinson_bari <- raw |>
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
  keep_busiest_views(base = c("coronal_1", "axial_3")) |>
  atlas_dilate(0.6, exclude = context()) |>
  atlas_simplify(keep = 0.2, pattern = context()) |>
  atlas_simplify(keep = 0.35, exclude = context()) |>
  atlas_smooth(smoothness = 0.3, pattern = context()) |>
  atlas_smooth(smoothness = 0.9, exclude = context())

undrawn <- atlas_undrawn(levinson_bari)
cli::cli_alert_info(
  "{length(atlas_labels(levinson_bari))} nuclei in \\
   {.val {atlas_views(levinson_bari)}}; undrawn: {.val {undrawn}}"
)

.levinson_bari <- levinson_bari
sysdata <- file.path(here::here("R"), "sysdata.rda")
env <- new.env()
load(sysdata, envir = env)
assign(".levinson_bari", .levinson_bari, envir = env)
save(
  list = ls(env, all.names = TRUE),
  file = sysdata,
  envir = env,
  compress = "xz"
)
