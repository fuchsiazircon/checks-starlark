# Copyright 2024 The Fuchsia Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.

"""Fake bazel rule, used to test the buildifier linter."""

def foo(used_var = None, unused_var = None):
    """unused variable test."""
    print(used_var)
