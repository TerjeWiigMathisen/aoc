// Fastest run 
// HP 2265 ns

//use std::collections::VecDeque;
//use std::io;
//use std::env;
use std::fs;
//use aoc_parse::{parser, prelude::*};
use devtimer::DevTime;
use devtimer::run_benchmark;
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

    let (mut t3, mut t2, mut t1) = (0,0,0);
    let (mut b3, mut b2, mut b1) = (usize::MAX, usize::MAX, usize::MAX);
    for i in 0..counts.len() {
        let c = counts[i] as usize;
        if c != 0 {
            let c = i + (c << 16);
            if c > t3 {
                t3 = c;
                if c > t2 {
                    t3 = t2; t2 = c;
                    if c > t1 { t2 = t1; t1 = c;}
                }
            }
            if c < b3 {
                b3 = c;
                if c < b2 {
                    b3 = b2; b2 = c;
                    if c < b1 { b2 = b1; b1 = c;}
                }
            }
        }
    }

    let part1 = (t3 & 0xffff)*(t2 & 0xffff)*(t1 & 0xffff);
    let part2 = (b1 & 0xffff)*(b2 & 0xffff)*(b3 & 0xffff);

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
    if input.as_bytes()[input.as_bytes().len()-1] != '\n' as u8 {input.push('\n');}

    let mut devtime = DevTime::new_simple();

    let bench_result = run_benchmark(1000, |_| { p1k(&input); }); bench_result.print_stats();

    devtime.start();
    let (part1, part2) = process(&input);
    devtime.stop();

    println!("Part1 = {part1}");
    println!("Part2 = {part2}");
    println!("Total time {} us",devtime.time_in_micros().unwrap());
}