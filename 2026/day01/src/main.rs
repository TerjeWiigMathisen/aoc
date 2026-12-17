// Fastest run 
// HP 1368 ns
// Acer 2093 ns

use std::fs;
use devtimer::DevTime;
use devtimer::run_benchmark;

fn get_chunk(data:&[u8], offset:usize) -> Option<&[u8;16]> {
    data.get(offset..offset+16)?.try_into().ok()
}

pub fn process(inp:&str) -> (usize, usize)
{
    let input = inp.as_bytes();
    let mut i = 0;
    let mut counts:[u16;1024] = [0;1024];
    while let Some(chunk) = get_chunk(&input, i) {
        let n = (chunk[0]-b'0') as u32 * 100 + (chunk[1]-b'0') as u32 * 10 + (chunk[2]-b'0') as u32;
        let m = (chunk[4]-b'0') as u32 * 100 + (chunk[5]-b'0') as u32 * 10 + (chunk[6]-b'0') as u32;
        let o = (chunk[8]-b'0') as u32 * 100 + (chunk[9]-b'0') as u32 * 10 + (chunk[10]-b'0') as u32;
        let p = (chunk[12]-b'0') as u32 * 100 + (chunk[13]-b'0') as u32 * 10 + (chunk[14]-b'0') as u32;
        //n &= 1023; m &= 1023; o &= 1023; p &= 1023;
        assert!((n < 1000) & (m < 1000) & (o < 1000) & (p < 1000));
        i += 16;
        counts[n as usize] += 1;
        counts[m as usize] += 1;
        counts[o as usize] += 1;
        counts[p as usize] += 1;
    }
    while i < input.len() {
        let n = (input[i]-b'0') as u32 * 100 + (input[i+1]-b'0') as u32 * 10 + (input[i+2]-b'0') as u32;
        i += 4;
        counts[n as usize] += 1;
    }

    let (mut t3, mut t2, mut t1) = (0,0,0);
    let (mut b3, mut b2, mut b1) = (usize::MAX, usize::MAX, usize::MAX);
    for i in 100..1000 {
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