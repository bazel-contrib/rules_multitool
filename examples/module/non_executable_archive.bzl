"Generates a lockfile for a tool whose archive doesn't mark it as executable."

def _non_executable_archive_impl(rctx):
    rctx.file("BUILD.bazel")

    # the tool is a shell script, so there is nothing to offer Windows
    if rctx.os.name.startswith("windows"):
        rctx.file("multitool.lock.json", "{}")
        return

    rctx.file("tool", "#!/bin/sh\necho ok\n", executable = False)
    result = rctx.execute(["tar", "-czf", "tool.tar.gz", "tool"])
    if result.return_code != 0:
        fail("Cannot create archive: " + result.stderr)

    rctx.file("multitool.lock.json", json.encode({
        "non-executable": {
            "binaries": [
                {
                    "kind": "archive",
                    "url": "file://{}".format(rctx.path("tool.tar.gz")),
                    "sha256": "",
                    "file": "tool",
                    "os": os,
                    "cpu": cpu,
                }
                for os in ["linux", "macos"]
                for cpu in ["arm64", "x86_64"]
            ],
        },
    }))

non_executable_archive = repository_rule(implementation = _non_executable_archive_impl)
