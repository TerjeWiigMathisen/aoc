cargo new %1
md %1
cd %1
cargo add devtimer
rem cargo add devtimer substring aoc-parse rustc_hash
copy /-y ..\day01\src\main.rs src\
copy /-y ..\day01\src\.gitignore .
copy /-y ..\aoc-template.pl aoc.pl