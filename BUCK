load(":cases.bzl", "CASES", "TESTUTIL")

http_archive(
    name = "source",
    urls = ["https://github.com/openssl/openssl/releases/download/openssl-3.5.10/openssl-3.5.10.tar.gz"],
    sha256 = "809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03",
    strip_prefix = "openssl-3.5.10",
    type = "tar.gz",
    sub_targets = {
        "apps": ["apps/include"],
        "internal": ["include"],
        "test": ["test"],
        "testutil": TESTUTIL,
    } | {name: ["test/{}.c".format(name)] for name in CASES},
    visibility = ["//tests:"],
)

cxx_genrule(
    name = "build",
    srcs = ["build.sh"],
    cmd = """bash "$SRCDIR/build.sh" "$(location :source)" "$OUT" $(cc) $(ar) $(cppflags) $(cflags)""",
    outs = {
        "headers": ["include"],
        "crypto": ["libcrypto.a"],
        "crypto_so": ["libcrypto.so.3"],
        "ssl": ["libssl.a"],
        "ssl_so": ["libssl.so.3"],
    },
)

prebuilt_cxx_library(
    name = "crypto",
    header_dirs = [":build[headers]"],
    static_lib = ":build[crypto]",
    static_pic_lib = ":build[crypto]",
    shared_lib = ":build[crypto_so]",
    soname = "libcrypto.so.3",
    exported_linker_flags = ["-ldl", "-pthread"],
    visibility = ["PUBLIC"],
)

prebuilt_cxx_library(
    name = "ssl",
    exported_deps = [":crypto"],
    static_lib = ":build[ssl]",
    static_pic_lib = ":build[ssl]",
    shared_lib = ":build[ssl_so]",
    soname = "libssl.so.3",
    visibility = ["PUBLIC"],
)
