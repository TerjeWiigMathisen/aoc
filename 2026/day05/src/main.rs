// Fastest run 
// HP 736 us
// Acer 

use std::fs;
use std::collections::VecDeque;
//use regex::Regex;

use devtimer::DevTime;
use devtimer::run_benchmark;

pub fn process(inp:&str) -> (usize, usize)
{
    let buttons:Vec<&str> = inp.split_whitespace()
    .map(|s| {
        let mut chars = s.chars();
        chars.next();      // advance past '['
        chars.next_back(); // step back past ']'
        chars.as_str()     // return the remaining &str slice
    }).to_owned().collect();

    let mut reach:Vec<u8> = vec![u8::MAX;10000];
    let mut seen:VecDeque<u16> = VecDeque::with_capacity(10000);
    seen.push_back(0);
    reach[0] = 0; // 0 keys hit
    while let Some(item) = seen.pop_front() {
//        println!("{item}");
        let item = item as usize;
        let keys = reach[item as usize] + 1;
        let mut i:usize = 0;
        for b in &buttons {
            if *b == "oct" { 
                let mut is = item;
                let mut mult = 1;
                i = 0;
                while is > 0 {
                    let o = is & 7;
                    is >>= 3;
                    i += o * mult;
                    mult *= 10;
                }
//                    println!("oct({item}) = {i}");
            }
            else if *b == "bksp" {
                i = item / 10;
//                println!("bksp {item} = {i}");
            }
            else if b.len() == 1 {
                let dig = b.as_bytes()[0] - b'0';
                i = item * 10 + dig as usize;
//                println!("dig {item} [{dig}] = {i}");
            }
            else if b.len() == 2 {
                let op = b.as_bytes()[0];
                let dig = (b.as_bytes()[1] - b'0') as usize;
                if op == b'*' { 
                    i = item * dig;
//                    println!("mul {item} * {dig} = {i}");
                }
                else if op == b'/' { 
                    i = item / dig;
//                    println!("div {item} / {dig} = {i}");
                }
                else {
                    panic!("Bad op: {op}");
                }
            }
            else if b.len() == 4 { // f->t
                let itemstr = item.to_string();
                let f = b.as_bytes()[0];
                let t = b.as_bytes()[3];
                i = 0;
                for d in itemstr.as_bytes() {
                    let mut by = *d;
                    if by == f { by = t;}
                    i = i*10 + (by - b'0') as usize;
                }
                //println!("d2d {item} {} {}->{} = {i}", b, f-b'0', t-b'0');
            }
            //println!("{i}");
            if i < 10000 && reach[i] == u8::MAX {
                reach[i] = keys;
                seen.push_back(i as u16);
                // if !facit[i] {
                //     println!("Bad number {i} after {item} {b}");
                // }
            }
        }
    }
    let mut part1 = 0;
    let mut part2 = 0;
    for i in 0..10000 {
        let keys = reach[i];
        if keys == u8::MAX {continue}
        //println!("{i} {keys}");
        if keys <= 3 {part1 += i;}
        part2 += i;
    }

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
//    let fname = "test.txt"; // instead of args[1]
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