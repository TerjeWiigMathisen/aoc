// Fastest run 
// HP 470 ns
// Acer 406 ns

#![feature(portable_simd)]
#![allow(incomplete_features)]

use std::fs;
//use std::simd::{u8x64, u16x32, LaneCount, Simd, SupportedLaneCount};
use devtimer::DevTime;
use devtimer::run_benchmark;

pub fn process(inp:&str) -> (usize, usize)
{
    let input = inp.as_bytes();
    let mut tr:[usize;256] = [0;256];
    // tr[b'r' as usize] = 0; // 72h
    tr[b'o' as usize] = 1;  // 6fh
    tr[b'y' as usize] = 2;  // 79h
    tr[b'g' as usize] = 3;  // 67h
    tr[b'b' as usize] = 4;  // 62h
    tr[b'v' as usize] = 5;  // 76h

    let mut count:[usize;6] = [0;6];

    let mut pos = 0;
    let mut group = 0;
    let steps = input.len();
    for i in 0..steps {
        let col = tr[input[i] as usize];
        if col <= pos {group += 6;}
        pos = col;
        count[col] += 1;
    }
    let part1 = group + pos;

    let mut steps = steps;
    pos = 0; group = 0;

    while steps > 0 {
        group += 6 * count[pos];
        steps -= count[pos];
        count[pos] = 0;
        let mut step = 5;
        while step > 0 {
            let mut npos = pos + step;
            let mut ngroup = group;
            if npos > 5 {
                npos -= 6;
                ngroup += 6;
            }
            if count[npos] > 0 {
                pos = npos;
                group = ngroup;
                count[pos] -= 1;
                steps -= 1;
                break;
            }
            step -= 1;
        }
    }
    let part2 = group + pos;
    (part1, part2)
}

fn p1k(inp:&str) -> (usize, usize)
{
    let mut p1=0;
    let mut p2=0;
    for _ in 0..1000 {
        (p1,p2) = process(inp);
    }
    (p1,p2)
}

fn main() {
    let fname = "input.txt"; // instead of args[1]
    let mut input = fs::read_to_string(fname).expect("Error readin input file");
    if input.as_bytes()[input.as_bytes().len()-1] == '\n' as u8 {input.pop();}

    let mut devtime = DevTime::new_simple();

    let bench_result = run_benchmark(1000, |_| { p1k(&input); }); bench_result.print_stats();

    devtime.start();
    let (part1, part2) = process(&input);
    devtime.stop();

    println!("Part1 = {part1}");
    println!("Part2 = {part2}");
    println!("Total time {} us",devtime.time_in_micros().unwrap());
}