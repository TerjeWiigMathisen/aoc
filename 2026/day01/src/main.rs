// Fastest run 
// HP 5900 ns

//use std::collections::VecDeque;
//use std::collections::HashMap;
//use std::io;
//use std::env;
use std::fs;
//use aoc_parse::{parser, prelude::*};
use devtimer::DevTime;
use devtimer::run_benchmark;
//use substring::Substring;
//use rustc_hash::FxHashMap;

pub fn process(inp:&str) -> (usize, usize)
{
    let input = inp.as_bytes();
    let mut i = 0;
    let mut counts:Vec<u32> = vec![0;1000];
    let mut n:u32 = 0;
    while i < input.len() {
        let b = input[i]; i += 1;
        if b == b'\n' {
//            while n as usize > counts.len() { counts.push(0);}
            counts[n as usize] += 1;
            n = 0;
            continue;
        }
        n = n*10 + (b-b'0') as u32;
    }

    let mut cnt:Vec<usize> = Vec::with_capacity(counts.len());
    for i in 0..counts.len() {
        let c = counts[i] as usize;
        if c != 0 {
            cnt.push(i + (c << 16));
        }
    }
    cnt.sort_unstable();

    let last3 = cnt.len()-3;
    let part1 = (cnt[last3] & 0xffff)*(cnt[last3+1] & 0xffff)*(cnt[last3+2] & 0xffff);
    let part2 = (cnt[0] & 0xffff)*(cnt[1] & 0xffff)*(cnt[2] & 0xffff);

    (part1, part2)
}

fn main() {
    let fname = "input.txt"; // instead of args[1]
    let mut input = fs::read_to_string(fname).expect("Error readin input file");
    if input.as_bytes()[input.as_bytes().len()-1] != '\n' as u8 {input.push('\n');}

    let mut devtime = DevTime::new_simple();

    let bench_result = run_benchmark(1000, |_| { process(&input); }); bench_result.print_stats();

    devtime.start();
    let (part1, part2) = process(&input);
    devtime.stop();

    println!("Part1 = {part1}");
    println!("Part2 = {part2}");
    println!("Total time {} us",devtime.time_in_micros().unwrap());
}