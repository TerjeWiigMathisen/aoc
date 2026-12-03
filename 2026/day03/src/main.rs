// Fastest run 
// HP 590 us (13 cores) 610 (12 cores), 691 (8), 615 (10), 740 (15), 733 (14)
// LOCK XADD single line chunks 551 (8), 561 (9), 568 (10), 554 (11), 571 (12), 590 (13 cores), 603 (14), 618 (15)

use std::fs;
use std::thread;
use std::sync::Arc;
use std::sync::atomic::{AtomicUsize, Ordering};

use devtimer::DevTime;
use devtimer::run_benchmark;

const CORES:usize = 8;

pub fn process(inp:&str) -> (usize, usize)
{
    let input = inp.as_bytes();
    let mut w = 1;
    while input[w] != b'\n' {w += 1;}
    let stride = w+1;
    let h = input.len()/stride;
//    println!("w={w}, h={h}, stride={stride}, len={}", input.len());

    let mut part1 = 0;
    let mut part2 = 0;
    let cores = CORES;
    let y_counter = Arc::new(AtomicUsize::new(0));

    thread::scope(|s| {
        let mut handles = vec![];
        for _ in 0..cores {
            let counter = Arc::clone(&y_counter);
            let handle = s.spawn(move|| {
                let mut part1 = 0;
                let mut part2 = 0;
                loop {
                    let y = counter.fetch_add(1, Ordering::Relaxed);
//                    println!("y={y}");
                    if y >= h-1 { break;}
                    let ys = y*stride;
                    for x in 0..w-1 {
                        if input[ys+x] != b'#' {continue}
                        let mut i = 0;
                        while y+i+1 < h && x+i+1 < w {
                            i += 1;
                            if input[ys+x+i] != b'#' {continue}
                            if input[(y+i)*stride+x] != b'#' {continue}
                            if input[(y+i)*stride+x+i] != b'#' {continue}
                            part1 += 1;
                        }
                        for dx in 1..w-x {
                            if y+dx >= h {break;}
                            for dy in 1..h-y-dx {
                                if dy > x {break}
                                if input[(y+dy)*stride+x+dx] != b'#' {continue}
                                if input[(y+dx)*stride+x-dy] != b'#' {continue}
                                if input[(y+dx+dy)*stride+x+dx-dy] != b'#' {continue}
                                part2 += 1;
                            }
                        }
                    }
                }
                part2 += part1;
                (part1, part2)
            });
            handles.push(handle);
        }
        for h in handles {
            let (p1,p2) = h.join().unwrap();
            part1 += p1; part2 += p2;
        }
    });

    (part1, part2)
}

fn _p1k(inp:&str) -> (usize, usize)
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

    let bench_result = run_benchmark(5000, |_| { process(&input); }); bench_result.print_stats();

    devtime.start();
    let (part1, part2) = process(&input);
    devtime.stop();

    println!("Part1 = {part1}");
    println!("Part2 = {part2}");
    println!("Total time {} us",devtime.time_in_micros().unwrap());
}