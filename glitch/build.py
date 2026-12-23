#!/usr/bin/env python3
"""Genera las dos variantes del shader (GLSL 1.40+ y antiguo) desde una sola fuente."""
import pathlib
d = pathlib.Path(__file__).resolve().parent
src = (d / 'glitch.glsl').read_text()
out = d / 'optica_glitch/contents/shaders'
out.mkdir(parents=True, exist_ok=True)
(out / 'glitch_core.frag').write_text('#version 140\n#include "colormanagement.glsl"\nin vec2 texcoord0;\nout vec4 fragColor;\n'
                                      '#define TEX texture\n#define OUT fragColor\n' + src)
(out / 'glitch.frag').write_text('#include "colormanagement.glsl"\nvarying vec2 texcoord0;\n'
                                 '#define TEX texture2D\n#define OUT gl_FragColor\n' + src)
