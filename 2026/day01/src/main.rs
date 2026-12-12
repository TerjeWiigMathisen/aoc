// Fastest run 
// HP 1623 ns (1989 with 2560 counting array)
// Acer 2093 ns

use std::fs;
use devtimer::DevTime;
use devtimer::run_benchmark;

fn unpack(n:u32)->u32
{
    (n & 15) + (n>>16) * 10 + ((n>>8) & 15) * 100;
    n
}

pub fn process(inp:&str) -> (usize, usize)
{
    let input = inp.as_bytes();
    let mut i = 0;
    let mut counts:Vec<u32> = vec![0;2560];
    while i < input.len() {
        let bytes:[u8;4] = input[i..i+4].try_into().unwrap();
        let mut n = u32::from_le_bytes(bytes);
        n = ((n >> 16) & 0xf0) | (n & 0xf0f);
        i += 4;
        counts[n as usize] += 1;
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