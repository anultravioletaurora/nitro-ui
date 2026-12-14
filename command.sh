set -e
cd perf-experiment
./build/bench_O2 clang-O2 64
./build/bench_O3 clang-O3 64
echo '--- environment ---'
echo 'Scope: conversion loop only (base vs head ImagePixels.cpp loops), host CPU proxy for Android arm64; excludes Bitmap allocation, JNI and Hermes'
uname -a
uname -m
sysctl -n machdep.cpu.brand_string || true
sysctl -n hw.ncpu || true
sw_vers || true
clang++ --version | head -n 2