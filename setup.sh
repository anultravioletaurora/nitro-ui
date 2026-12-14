set -e
cd perf-experiment
mkdir -p build
for opt in O2 O3; do
  clang++ -std=c++20 -$opt -DNDEBUG -fPIC -c base.cpp -o build/base_$opt.o
  clang++ -std=c++20 -$opt -DNDEBUG -fPIC -c head.cpp -o build/head_$opt.o
  clang++ -std=c++20 -$opt -DNDEBUG -c main.cpp -o build/main_$opt.o
  clang++ build/main_$opt.o build/base_$opt.o build/head_$opt.o -o build/bench_$opt
done
ls -l build