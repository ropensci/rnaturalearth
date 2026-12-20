# Convert from/to sf/sv objects

returns downloaded data as a spatial object or the filename if
`load=FALSE`. if `destdir` is specified the data can be reloaded in a
later R session using
[`ne_load`](http://ropensci.github.io/rnaturalearth/reference/ne_load.md)
with the same arguments.

## Usage

``` r
convert_spatial_class(x, returnclass = c("sf", "sv"))
```

## Arguments

- x:

  Object to be converted

- returnclass:

  A string determining the spatial object to return. Either "sf" for for
  simple feature (from \`sf\`, the default) or "sv" for a \`SpatVector\`
  (from \`terra\`).

## Value

Object of class "sf" or "sv"

## Details

Note that the filename of the requested object will be returned if
\`load = FALSE\`.

\*\*Caching behavior:\*\* When \`load = TRUE\` and \`destdir\` is set to
a persistent directory (not \`tempdir()\`), the function will check if
the file already exists locally. If it does, it will load from the
cached file instead of re-downloading. If the file doesn't exist, it
will download from Natural Earth, save a copy to \`destdir\`, and then
load it into R. This allows you to use the same code whether it's the
first download or a subsequent load, avoiding redundant downloads.

If \`load = TRUE\` and \`destdir = tempdir()\` (the default), the
download will be handled using the GDAL virtual file system, allowing
direct access to the data without writing it to disk.

## See also

[`ne_load`](http://ropensci.github.io/rnaturalearth/reference/ne_load.md),
pre-downloaded data are available using
[`ne_countries`](http://ropensci.github.io/rnaturalearth/reference/ne_countries.md),
[`ne_states`](http://ropensci.github.io/rnaturalearth/reference/ne_states.md).
Other geographic data are available in the raster package :
[`getData`](https://rdrr.io/pkg/raster/man/getData.html).

## Examples

``` r
if (FALSE) { # \dontrun{
# Download and load into R (default behavior, no local copy saved)
spdf_world <- ne_download(scale = 110, type = "countries")
plot(spdf_world)

# Download with caching: first call downloads and saves, subsequent calls load from cache
# First call: downloads from Natural Earth and saves to "my_maps" directory
spdf_world <- ne_download(scale = 110, type = "countries", destdir = "my_maps")

# Second call: loads from cached file in "my_maps" (no re-download)
spdf_world2 <- ne_download(scale = 110, type = "countries", destdir = "my_maps")

# This works the same across R sessions - same code, caches automatically

# You can also use ne_load() to explicitly load from cache
spdf_world3 <- ne_load(scale = 110, type = "countries", destdir = "my_maps")

# Download and save without loading into R
file_path <- ne_download(
  scale = 110, type = "countries",
  destdir = "my_maps", load = FALSE
)

# Raster example with caching
rst <- ne_download(
  scale = 50, type = "MSR_50M",
  category = "raster", destdir = "my_maps"
)
# Subsequent calls will use cached version
rst2 <- ne_download(
  scale = 50, type = "MSR_50M",
  category = "raster", destdir = "my_maps"
)

library(terra)
terra::plot(rst)
# end dontrun
} # }
```
