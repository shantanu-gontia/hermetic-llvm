"""Module extension to download hermetic mold linker prebuilts."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive")

# Mold versions with their release artifacts
# Format: version -> (sha256, url, strip_prefix)
MOLD_RELEASES = {
    "2.4.1": {
        "sha256": "9e9ee98bf3bedf42bc17488f32f73279af7d31a4636e0460ebb0e12ce354e9c7",
        "url": "https://github.com/rui314/mold/releases/download/v2.4.1/mold-2.4.1-x86_64-linux.tar.gz",
        "strip_prefix": "mold-2.4.1-x86_64-linux",
    },
}

def _mold_impl(module_ctx):
    repos = {}
    for module in module_ctx.modules:
        for release in module.tags.release:
            if release.version not in MOLD_RELEASES:
                fail("Unsupported mold version: {}. Available versions: {}".format(
                    release.version,
                    list(MOLD_RELEASES.keys()),
                ))

            version_info = MOLD_RELEASES[release.version]
            repo_name = "mold-{}".format(release.version)
            repos[repo_name] = struct(
                version = release.version,
                sha256 = version_info["sha256"],
                urls = [version_info["url"]],
                strip_prefix = version_info["strip_prefix"],
            )

    for repo_name, spec in repos.items():
        http_archive(
            name = repo_name,
            build_file = "//prebuilt/mold:mold.BUILD.bazel",
            sha256 = spec.sha256,
            urls = [spec.urls],
            strip_prefix = spec.strip_prefix,
        )

    return module_ctx.extension_metadata(
        reproducible = True,
        root_module_direct_deps = sorted(repos.keys()),
        root_module_direct_dev_deps = [],
    )

_mold_release_tag = tag_class(
    attrs = {
        "version": attr.string(mandatory = True),
    },
)

mold = module_extension(
    implementation = _mold_impl,
    doc = "Downloads hermetic mold linker prebuilts for x86_64 Linux.",
    tag_classes = {
        "release": _mold_release_tag,
    },
)
