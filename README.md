# OpenSSL for Buckmod

Use `openssl//:ssl` for TLS or `openssl//:crypto` for the crypto library
alone. The TLS target exports the crypto target, including its public
headers. Buck2 selects the archive or shared object through the consumer's
link style.

For a checkout under `vendor/openssl`, add this entry to the root
`MODULE.bzl` dependencies and run `./buck2 mod resolve`.

```python
"openssl": local("vendor/openssl", package = "buckmod/openssl"),
```

The equivalent Registry command is
`./buckmod add buckmod/openssl@3.5.10.2 --yes`.

```python
cxx_binary(
    name = "client",
    srcs = ["client.cc"],
    deps = ["openssl//:ssl"],
)
```

## Build profile

The port checks the [OpenSSL 3.5.10 release](https://github.com/openssl/openssl/releases/tag/openssl-3.5.10)
against its SHA-256. The root supplies a C/C++ toolchain with Prelude's
`cxx_genrule` placeholders and a genrule toolchain. The Buck2 C++ Starter
registers both. The standalone workspace keeps the compiler rules in
`dev_deps`.

[build.sh](build.sh) selects Linux x86-64 or AArch64 from the C compiler's
target triple. It passes the compiler, archiver and C compile flags to the
upstream Perl Configure and GNU Make build. Use native tool paths and flags
that work from a separate build directory. The build runs up to six Make
jobs inside one Buck2 action. Upstream handles architecture-specific
assembly, generated headers and position-independent code. The action
builds both libraries together and exposes the headers, static archives
and shared objects with SONAMEs `libssl.so.3` and `libcrypto.so.3`.

The profile uses `no-module` and sets the default configuration directory
to `/etc/ssl`. Applications supply their trust store and runtime configuration.
The package only provides the libraries and headers.

When packaging shared libraries, keep `libssl.so.3` and
`libcrypto.so.3` in the same directory. The loader uses `$ORIGIN`
to find `libcrypto.so.3` even when `--as-needed` removes it
from the executable's direct dependencies.

## Verify

Install DotSlash, Perl, GNU Make, binutils and either Clang with LLVM tools
and LLD or GCC with its C++ driver under `/usr`. Run from this checkout.

```sh
./buck2 mod check
for cc in clang gcc; do
    ./buck2 test //tests: -c cxx.compiler="$cc"
    tests/consumer.sh "$cc"
done
```

Buck2 builds the [selected upstream programs](cases.bzl) and OpenSSL's
test runner against the port. The upstream tests use `apps/openssl.cnf`
as in `test/run_tests.pl` so local TLS policy does not change their
expected defaults. The C++ probe checks the header and runtime versions
and creates a TLS client. The independent consumer uses only the TLS
target, exercises both link styles and inspects the resulting ELF dependencies.
