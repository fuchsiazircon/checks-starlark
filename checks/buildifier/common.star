# Copyright 2024 The/Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

"""Rule for running size checker on product and package."""

def get_affected_files(ctx, file_filter = lambda x: True):
    return [
        f
        for f in ctx.scm.affected_files()
        if (
               f.endswith((".star", ".bzl", ".bazel", ".bzlmod", ".BUILD", ".WORKSPACE")) or
               f.split("/")[-1] in ("/BUILD", "/WORKSPACE")
           ) and
           file_filter(f)
    ]

def get_files_with_warnings(ctx, command, files):
    res = ctx.os.exec(command + files, ok_retcodes = (0, 4)).wait()
    if res.retcode != 0:
        fail(res)
    data = json.decode(res.stdout)
    return data

def apply_fixes_to_files(ctx, command, data, emit_level = "error", emit_message = "File is not linted."):
    tempfiles = {}
    warning_messages = {}
    for file in data["files"]:
        filename = file["filename"]
        msg = "\n -> ".join([s["message"] for s in file["warnings"]])
	if len(msg) > 0:
	    msg = "\n -> " + msg

        # Buildifier doesn't have a dry-run mode that prints the formatted file
        # to stdout, so copy each file to a temporary file and format the
        # temporary file in-place to obtain the formatted result.
        tempfiles[filename] = ctx.io.tempfile(
            ctx.io.read_file(filename),
            name = filename,
        )
        warning_messages[filename] = msg

    ctx.os.exec(command + tempfiles.values()).wait()

    for filepath, temp in tempfiles.items():
        formatted = ctx.io.read_file(temp)

        msg = emit_message + warning_messages[filepath]

        ctx.emit.finding(
            level = emit_level,
            filepath = filepath,
            message = msg,
            replacements = [str(formatted)],
        )

    return tempfiles

def compare_files_for_test(ctx, test_name, want_file, got_file):
    want = ctx.io.read_file(want_file)
    got = ctx.io.read_file(got_file)
    if want != got:
        fail("{} error:\n  want: {}\n  got:  {}".format(test_name, want, got))
