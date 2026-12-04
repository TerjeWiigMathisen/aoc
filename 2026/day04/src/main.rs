// Fastest run day04
// HP 623 us

use std::fs;
use devtimer::DevTime;
use devtimer::run_benchmark;

fn shortest(s:&[u8]) -> usize
{
    for len in 1..s.len() {
        let mut pat:Vec<u8> = s.get(0..len).unwrap().to_vec();
        let mut ok = true;
        'outer: for i in (len..s.len()).step_by(len) {
            let sub = if i+len < s.len() {len} else {s.len()-i};
            for k in 0..sub {
                if pat[k] != s[i+k] && pat[k] != b'?' && s[i+k] != b'?' {
                    ok = false;
                    break 'outer;
                }
                if s[i+k] != b'?' {
                    pat[k] = s[i+k];
                }
            }
        }
        if ok {return len}
    }
    s.len()
}

pub fn process(inp:&str) -> (usize, usize)
{
    //let mut input = inp.clone();
    let mut merged:String = "".to_string();
    let mut part1 = 0;
    for line in inp.lines() {
        let p = shortest(line.as_bytes());
        part1 += p;
//        println!("{p} {line}");
        merged.push_str(line);
    }
    let part2 = shortest(merged.as_bytes());

    (part1, part2)
}

fn main() {
    let fname = "input.txt"; // instead of args[1]
//    let fname = "test.txt";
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