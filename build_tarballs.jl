using BinaryBuilder, Pkg

name = "libaquacrop"
version = v"7.2.0" # Corresponds to AquaCrop v7.2

# Collection of sources required to build libaquacrop
sources = [
    GitSource("https://github.com/KUL-RSDA/AquaCrop.git", "ce00f98b106558e9c319807c6fb9d366b494e5cc"), # Tag v7.2
    DirectorySource(joinpath(@__DIR__, "patches")) # Our local Makefile and ac_juliabridge.f90
]

# Bash recipe for building across all platforms
script = """
cd \${WORKSPACE}/srcdir/AquaCrop/src
# Copy our modified Makefile and ac_juliabridge.f90
cp \${WORKSPACE}/srcdir/destdir_2/src/Makefile .
cp \${WORKSPACE}/srcdir/destdir_2/src/ac_juliabridge.f90 .
make lib
# Move the compiled library to the location BinaryBuilder expects
mv libaquacrop.\${dlext} \${libdir}/libaquacrop.\${dlext}
"""

# These are the platforms we will build for by default, unless further
# platforms are passed in on the command line
platforms = supported_platforms()

# The products that we will ensure are always built
products = [
    LibraryProduct("libaquacrop", :libaquacrop)
]

# Dependencies that must be installed before this package can be built
dependencies = [
    Dependency(PackageSpec(name="CompilerSupportLibraries_jll", uuid="e66e0078-7015-5450-92f7-15fbd957f2ae"))
]

# Build the tarballs, and possibly a `build.jl` as well.
# We need GCC 7 for modern Fortran features.
build_tarballs(ARGS, name, version, sources, script, platforms, products, dependencies; julia_compat="1.6", preferred_gcc_version = v"7")
