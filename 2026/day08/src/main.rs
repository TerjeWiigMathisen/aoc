// Fastest run 
// HP 1623 ns
// Acer 2093 ns

use std::fs;
use devtimer::DevTime;
use devtimer::run_benchmark;

fn nthloop(seed:&[u8], slen:usize, m:usize, stp:usize) -> (u8, usize)
{
    let mut m = m;
    while m >= slen {
        let mut len = slen;
        let mut step = stp;
        while len < m {
            step += 1;
            len += step;
        }
        m = step + len - m;
    }
    (seed[m], m)
}

pub fn process(inp:&str) -> (String, String)
{
    let lines = inp.lines().collect::<Vec<&str>>();
    let seed = lines[0].split(": ").nth(1).unwrap();
    let start = lines[1].split(": ").nth(1).unwrap().parse::<usize>().unwrap() - 1;
    let len = lines[2].split(": ").nth(1).unwrap().parse::<usize>().unwrap();

    let seed = seed.as_bytes();
    let mut seed1:Vec<u8> = vec![0;(start+len)*2];
    let sl = seed.len();
    for i in 0..sl {
        seed1[i] = seed[i];
    }
    let mut sl1 = sl;
    let mut step = 0;
    while sl1 < start+len {
        for i in 0..=step {
            seed1[sl1+step-i] = seed1[step+i];
        }
        step += 1;
        sl1 += step;
//        println!("{step}: {}", String::from_utf8(seed1[0..sl1].to_vec()).unwrap());
    }
//    seed1.truncate(sl1);
    let part1 = String::from_utf8(seed1[start..start+len].to_vec()).unwrap();

    let start2 = start + 100000000000000;

    let mut part2:String = "".to_string();;
    let (fc,fp) = nthloop(&seed, seed.len(), start2, 0);
    let (ec,ep) = nthloop(&seed, seed.len(), start2+len-1, 0);
    if fp+len-1 == ep { 
        part2 = String::from_utf8(seed[fp..ep].to_vec()).unwrap();
    }
    else if ep+len-1 == fp { 
        let mut j = fp;
        let mut p2:Vec<u8> = vec![0;len];
        for i in 0..len {
            j -= 1;
            p2[i] = seed[j];
        }
        part2 = String::from_utf8(p2.to_vec()).unwrap();
    }
    else {
        let mut p2:Vec<u8> = vec![fc;len];
        p2[len-1] = ec;
        for i in 1..len-1 {
            let (ac,_) = nthloop(&seed, seed.len(), start2+i, 0);
            p2[i] = ac;
        }
        part2 = String::from_utf8(p2.to_vec()).unwrap();
    }
    (part1, part2)
}

fn main() {
//    let fname = "test.txt"; // instead of args[1]
    let fname = "input.txt"; // instead of args[1]
    let mut input = fs::read_to_string(fname).expect("Error readin input file");
    if input.as_bytes()[input.as_bytes().len()-1] != '\n' as u8 {input.push('\n');}

    let mut devtime = DevTime::new_simple();

//    let bench_result = run_benchmark(1000, |_| { p1k(&input); }); bench_result.print_stats();

    devtime.start();
    let (part1, part2) = process(&input);
    devtime.stop();

    println!("Part1 = {part1}");
    println!("Part2 = {part2}");
    println!("Total time {} us",devtime.time_in_micros().unwrap());
}