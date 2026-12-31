"""Programs that run directly with the default OpenSSL provider."""

CASES = [
    "bio_callback_test",
    "bio_meth_test",
    "bioprinttest",
    "lhash_test",
    "membio_test",
    "sanitytest",
    "ssl_ctx_test",
    "stack_test",
    "time_test",
]

# The test runner lives in libtestutil.a upstream (test/build.info).
TESTUTIL = ["apps/lib/opt.c"] + [
    "test/testutil/{}.c".format(name)
    for name in [
        "apps_shims",
        "basic_output",
        "cb",
        "compare",
        "driver",
        "fake_random",
        "format_output",
        "helper",
        "load",
        "main",
        "options",
        "output",
        "provider",
        "random",
        "stanza",
        "test_cleanup",
        "test_options",
        "tests",
        "testutil_init",
    ]
]
