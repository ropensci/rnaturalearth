{
  description = "A Nix-flake-based R package development environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  # Data packages from GitHub (not on CRAN)
  inputs.rnaturalearthdata = {
    url = "github:ropensci/rnaturalearthdata";
    flake = false;
  };

  inputs.rnaturalearthhires = {
    url = "github:ropensci/rnaturalearthhires";
    flake = false;
  };

  outputs =
    { self, ... }@inputs:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forEachSupportedSystem =
        f:
        inputs.nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            pkgs = import inputs.nixpkgs {
              inherit system;
              config.allowBroken = true;
              overlays = [ inputs.self.overlays.default ];
            };
          }
        );
    in
    {
      overlays.default = final: prev: rec {
        # ==============================================================================
        # YOUR PACKAGE'S DEPENDENCIES (from DESCRIPTION Imports:)
        # ==============================================================================
        runtimeDeps = with final.rPackages; [
          cli
          httr
          jsonlite
          sf
          terra
        ];

        # ==============================================================================
        # GITHUB PACKAGES (not on CRAN)
        # ==============================================================================
        rnaturalearthdata = final.rPackages.buildRPackage {
          pname = "rnaturalearthdata";
          version = inputs.rnaturalearthdata.shortRev or "unstable";
          src = inputs.rnaturalearthdata;
        };

        rnaturalearthhires = final.rPackages.buildRPackage {
          pname = "rnaturalearthhires";
          version = inputs.rnaturalearthhires.shortRev or "unstable";
          src = inputs.rnaturalearthhires;
        };

        githubDeps = [
          rnaturalearthdata
          rnaturalearthhires
        ];

        # ==============================================================================
        # DEVELOPMENT PACKAGES
        # ==============================================================================
        devPackages = with final.rPackages; [
          # Package development tools
          devtools
          roxygen2
          testthat
          usethis
          pkgdown
          rcmdcheck
          urlchecker
          pak

          # IDE support (R.nvim / LSP)
          # nvimcom is installed by R.nvim itself into $R_LIBS_USER (.r-libs)
          httpgd
          data_table # view_df save_fun uses data.table::fwrite

          # Vignettes
          knitr
          rmarkdown

          # Suggests: used in examples, vignettes and tests
          dplyr
          ggplot2
          ggrepel
          lifecycle
          pbapply
          purrr
          rlang
          tmap
          tibble
          fs
        ];

        # Combine: runtime deps + github deps + dev tools
        rPackageList = runtimeDeps ++ githubDeps ++ devPackages;

        # ==============================================================================
        # WRAP R WITH ALL PACKAGES
        # ==============================================================================
        wrappedR = final.rWrapper.override { packages = rPackageList; };

        # arf (modern Rust-based R console, from nixpkgs) wrapped with the same
        # R packages as wrappedR. Named separately: overriding `arf` itself
        # would make arfWrapper wrap itself (infinite recursion).
        wrappedArf = final.arfWrapper.override { packages = rPackageList; };
      };

      devShells = forEachSupportedSystem (
        { pkgs }:
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              wrappedR # R with packages for LSP
              wrappedArf # arf with the same R packages as wrappedR
              jarl # fast R linter (from nixpkgs)
              qpdf # PDF compression checks

              # Additional system tools for package development
              pandoc # Document conversion (for vignettes)
              html-tidy # HTML validation for R CMD check
              (texlive.combine {
                inherit (texlive)
                  scheme-small
                  inconsolata # Required for PDF manual generation
                  ;
              })

              # Podman for revdepcheck (uses rocker/geospatial image)
              # Run with: ./revdep-check.sh --clean
              podman
            ];

            shellHook = ''
              export R_HOME=$(R RHOME)
              export R_LIBS_SITE=$(strings "$(command -v R)" | grep -oP '/nix/store/[^:]+/library' | sort -u | paste -sd: -)
              export R_LIBS_USER="$PWD/.r-libs"
              mkdir -p "$R_LIBS_USER"
              export R_QPDF="${pkgs.qpdf}/bin/qpdf"
            '';
          };
        }
      );
    };
}
