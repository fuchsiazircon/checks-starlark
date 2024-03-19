# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

"""Shac checks for formatting starlark files."""

load(
    "./common.star",
    "apply_fixes_to_files",
    "compare_files_for_test",
    "get_affected_files",
    "get_files_with_warnings",
)

def _format(
        ctx,
        tool = "tools/buildifier",
        extra_args = [],
        emit_level = "error",
        emit_message = "File is not formatted",

        # For testing
        file_filter = lambda x: True):
    """Formats Starlark/Bazel files using buildifier."""

    # Get list of affected starlark files in the workspace.
    files = get_affected_files(ctx, file_filter = file_filter)
    if not files:
        return

    # Run buildifier to identify the files that need to be formatted.
    command = [tool] + extra_args + ["--format=json", "--mode=check"]
    files_to_format = get_files_with_warnings(ctx, command, files)
    if not files_to_format:
        return

    # Run buildifier on the files identified in the previous step.
    command = [tool] + extra_args
    tempfiles = apply_fixes_to_files(
        ctx,
        command,
        files_to_format,
        emit_level = emit_level,
        emit_message = emit_message,
    )

    # For testing
    return tempfiles

buildifier_format = shac.check(_format)

# ==================

def _format_test(ctx):
    """Run tests on buildifier formatter shac check."""
    tempfiles = _format(
        ctx,
        file_filter = lambda x: "testdata/format/test_" in x,
        emit_level = "notice",
    )
    for f, t in tempfiles.items():
        test_name = f.split("/")[-1]
        want_file = f.replace("/test_", "/want_")
        compare_files_for_test(ctx, test_name, want_file, t)

buildifier_format_test = shac.check(_format_test)
