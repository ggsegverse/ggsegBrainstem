describe("aan()", {
  it("is a subcortical ggseg_atlas", {
    expect_s3_class(aan(), "ggseg_atlas")
    expect_s3_class(aan(), "subcortical_atlas")
    expect_true(ggseg.formats::is_ggseg_atlas(aan()))
  })

  it("has the 16 nuclei of the source, four midline and six per side", {
    core <- ggseg.formats::atlas_core(aan())
    expect_identical(nrow(core), 16L)
    expect_setequal(
      core$label,
      c(
        "dr",
        "mnr",
        "pag",
        "vta",
        paste0("lh_", c("lc", "ldtg", "mrt", "pbc", "pno", "ptg")),
        paste0("rh_", c("lc", "ldtg", "mrt", "pbc", "pno", "ptg"))
      )
    )
    expect_setequal(unique(core$hemi), c("left", "right", "midline"))
    expect_identical(
      as.integer(table(core$hemi)[c("left", "midline", "right")]),
      c(6L, 4L, 6L)
    )
  })

  it("carries the spelled-out source name of every nucleus", {
    core <- ggseg.formats::atlas_core(aan())
    expect_false(anyNA(core$display))
    expect_identical(core$display[core$label == "dr"], "dorsal raphe")
    expect_identical(
      core$display[core$label == "rh_lc"],
      "locus coeruleus (right)"
    )
  })

  it("draws every nucleus in one axial and one coronal view", {
    atlas <- aan()
    expect_true(ggseg.formats::is_atlas_polygon(atlas))
    planes <- sub("_\\d+$", "", ggseg.formats::atlas_views(atlas))
    expect_setequal(planes, c("axial", "coronal"))
    expect_length(ggseg.formats::atlas_undrawn(atlas), 0)
  })

  it("has the published colours, shared by both sides of a nucleus", {
    pal <- ggseg.formats::atlas_palette(aan())
    expect_setequal(names(pal), ggseg.formats::atlas_labels(aan()))
    expect_false(anyNA(pal))
    expect_identical(unname(pal["lh_lc"]), "#0000FF")
    expect_identical(unname(pal["rh_lc"]), unname(pal["lh_lc"]))
    expect_identical(unname(pal["dr"]), "#79FFFA")
  })

  it("has 3D meshes for every nucleus", {
    meshes <- ggseg.formats::atlas_meshes(aan())
    expect_setequal(meshes$label, ggseg.formats::atlas_labels(aan()))
  })

  it("renders with ggseg", {
    skip_if_not_installed("ggseg")
    skip_if_not_installed("vdiffr")
    vdiffr::expect_doppelganger("aan-2d", ggseg::brain_test_plot(aan()))
  })

  it("renders with ggseg3d", {
    skip_if_not_installed("ggseg3d")
    p <- ggseg3d::ggseg3d(atlas = aan())
    expect_s3_class(p, c("plotly", "htmlwidget"))
  })
})

describe("levinson_bari()", {
  it("is a subcortical ggseg_atlas", {
    expect_s3_class(levinson_bari(), "ggseg_atlas")
    expect_s3_class(levinson_bari(), "subcortical_atlas")
    expect_true(ggseg.formats::is_ggseg_atlas(levinson_bari()))
  })

  it("has the five nuclei, two midline and three per side", {
    core <- ggseg.formats::atlas_core(levinson_bari())
    expect_identical(nrow(core), 8L)
    expect_setequal(
      core$label,
      c(
        "drn",
        "pag",
        paste0("lh_", c("lc", "nts", "vta")),
        paste0("rh_", c("lc", "nts", "vta"))
      )
    )
    expect_setequal(unique(core$hemi), c("left", "right", "midline"))
    expect_identical(
      as.integer(table(core$hemi)[c("left", "midline", "right")]),
      c(3L, 2L, 3L)
    )
  })

  it("carries the corrected spelled-out name of every nucleus", {
    core <- ggseg.formats::atlas_core(levinson_bari())
    expect_false(anyNA(core$display))
    expect_identical(core$display[core$label == "drn"], "dorsal raphe nucleus")
    expect_identical(
      core$display[core$label == "pag"],
      "periaqueductal grey"
    )
    expect_identical(
      core$display[core$label == "rh_lc"],
      "locus coeruleus (right)"
    )
  })

  it("draws every nucleus in one coronal and one axial view", {
    atlas <- levinson_bari()
    expect_true(ggseg.formats::is_atlas_polygon(atlas))
    planes <- sub("_\\d+$", "", ggseg.formats::atlas_views(atlas))
    expect_setequal(planes, c("axial", "coronal"))
    expect_length(ggseg.formats::atlas_undrawn(atlas), 0)
  })

  it("has a generated palette, shared by both sides of a nucleus", {
    pal <- ggseg.formats::atlas_palette(levinson_bari())
    expect_setequal(names(pal), ggseg.formats::atlas_labels(levinson_bari()))
    expect_false(anyNA(pal))
    expect_identical(unname(pal["lh_lc"]), "#4363D8")
    expect_identical(unname(pal["rh_lc"]), unname(pal["lh_lc"]))
    expect_identical(unname(pal["rh_vta"]), unname(pal["lh_vta"]))
    expect_identical(unname(pal["drn"]), "#911EB4")
  })

  it("has 3D meshes for every nucleus", {
    meshes <- ggseg.formats::atlas_meshes(levinson_bari())
    expect_setequal(meshes$label, ggseg.formats::atlas_labels(levinson_bari()))
  })

  it("renders with ggseg", {
    skip_if_not_installed("ggseg")
    skip_if_not_installed("vdiffr")
    vdiffr::expect_doppelganger(
      "levinson-bari-2d",
      ggseg::brain_test_plot(levinson_bari())
    )
  })

  it("renders with ggseg3d", {
    skip_if_not_installed("ggseg3d")
    p <- ggseg3d::ggseg3d(atlas = levinson_bari())
    expect_s3_class(p, c("plotly", "htmlwidget"))
  })
})
