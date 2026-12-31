"""Register tools for the standalone port and its consumer tests."""

load("@cxx_rules//config:defs.bzl", "cxx_settings", "declare_constraints")
load("@cxx_rules//toolchains:clang.bzl", "clang_toolchain")
load("@cxx_rules//toolchains:gcc.bzl", "gcc_toolchain")

_compiler = read_root_config("cxx", "compiler", "clang")
_settings = cxx_settings(_compiler, package = "toolchains//:", defaults = {"optimization": "speed"})

def register():
    declare_constraints(_settings)
    compiler = clang_toolchain if _compiler == "clang" else gcc_toolchain
    compiler(_settings, prefix = "/usr", standard = "20", link_style = "static", link_ordering = "topological")
