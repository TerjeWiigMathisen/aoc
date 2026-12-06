// Fastest run 
// HP 736 us
// Acer 
// Surface 636 us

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

pub fn process_nybble(inp:&str) -> (usize, usize)
{
    let buttons:Vec<&str> = inp.split_whitespace()
    .map(|s| {
        let mut chars = s.chars();
        chars.next();      // advance past '['
        chars.next_back(); // step back past ']'
        chars.as_str()     // return the remaining &str slice
    }).to_owned().collect();

    let mut mul1:usize = 0; // *9
    let mut mul2:usize = 0;
    let mut div:usize = 0; // /3
    let mut but1:usize = 0; // 6
    let mut but2:usize = 0; // 9
    let mut tr1:Vec<u8> = vec![255;10];
    let mut tr2:Vec<u8> = vec![255;10];
    for b in &buttons {
        if *b == "oct" { 
        }
        else if *b == "bksp" {
        }
        else if b.len() == 1 {
            let dig = (b.as_bytes()[0] - b'0') as usize;
            if but1 == 0 {but1 = dig} else {but2 = dig};
        }
        else if b.len() == 2 {
            let op = b.as_bytes()[0];
            let dig = (b.as_bytes()[1] - b'0') as usize;
            if op == b'*' {
                if mul1 == 0 {mul1 = dig}else {mul2 = dig}
            }
            else if op == b'/' { 
                div = dig;
            }
        }
        else if b.len() == 4 { // f->t
            let f = b.as_bytes()[0] - b'0';
            let t = b.as_bytes()[3] - b'0';
            if tr1[0] == 255 {
                for i in 0..10 {
                    tr1[i] = i as u8;
                }
                tr1[f as usize] = t;
            }
            else {
                for i in 0..10 {
                    tr2[i] = i as u8;
                }
                tr2[f as usize] = t;
            }
        }
    }

    let mut reach:Vec<u8> = vec![u8::MAX;10000];
    let mut seen:VecDeque<u16> = VecDeque::with_capacity(10000);
    seen.push_back(0);
    reach[0] = 0; // 0 keys hit
    while let Some(item) = seen.pop_front() {
//        println!("{item}");
        let item = item as usize;
        let keys = reach[item] + 1;
//        if keys <= 3 {print!("{keys}:{item} ")}

        // Do all of these:
        let mut ioct = item;
        let d0 = ioct & 7; ioct >>= 3;
        let d1 = ioct & 7; ioct >>= 3;
        let d2 = ioct & 7; ioct >>= 3;
        let d3 = ioct & 7; ioct >>= 3;
        let oct = d0 + d1*10 + d2*100 + d3*1000;

        if ioct == 0 && reach[oct] == u8::MAX {
            reach[oct] = keys;
            seen.push_back(oct as u16);
//            if keys <= 2 {print!("{keys}:{item} oct {oct} - ")}
        }

        let bks = item / 10;
        if reach[bks] == u8::MAX {
            reach[bks] = keys;
            seen.push_back(bks as u16);
//            if keys <= 2 {print!("{keys}:{item} bks {bks} - ")}
        }

        let m = item*10;
        if m < 10000 {
            let b1 = m + but1;
            if reach[b1] == u8::MAX {
                reach[b1] = keys;
                seen.push_back(b1 as u16);
//                if keys <= 2 {print!("{keys}:{item} b1 {b1} - ")}
            }
            let b2 = m + but2;
            if reach[b2] == u8::MAX {
                reach[b2] = keys;
                seen.push_back(b2 as u16);
//                if keys <= 2 {print!("{keys}:{item} b2 {b2} - ")}
            }
        }
        let m = item*mul1 as usize;
        if m < 10000 {
            if reach[m] == u8::MAX {
                reach[m] = keys;
                seen.push_back(m as u16);
//                if keys <= 2 {print!("{keys}:{item} mul {m} - ")}
            }
        }
        let m = item*mul2 as usize;
        if m < 10000 {
            if reach[m] == u8::MAX {
                reach[m] = keys;
                seen.push_back(m as u16);
//                if keys <= 2 {print!("{keys}:{item} mul {m} - ")}
            }
        }
        let m = item/div as usize;
        if reach[m] == u8::MAX {
            reach[m] = keys;
            seen.push_back(m as u16);
//            if keys <= 2 {print!("{keys}:{item} div {m} - ")}
        }
        let mut t1:usize = 0;
        let mut t2:usize = 0;
        let items = item.to_string();
        let items = items.as_bytes();
        for i in 0..items.len() {
            let d = (items[i]-b'0') as usize;
            assert!(d < 10, "items digits must be 0-9 ({})", d);
            t1 = t1*10 + tr1[d] as usize;
            t2 = t2*10 + tr2[d] as usize;
        }
        if reach[t1] == u8::MAX {
            reach[t1] = keys;
            seen.push_back(t1 as u16);
//            if keys <= 2 {print!("{keys}:{item} t1 {t1} - ")}
        }
        if reach[t2] == u8::MAX {
            reach[t2] = keys;
            seen.push_back(t2 as u16);
//            if keys <= 2 {print!("{keys}:{item} t2 {t2} - ")}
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

    let bench_result = run_benchmark(5000, |_| { process_nybble(&input); }); bench_result.print_stats();

    devtime.start();
    let (part1, part2) = process_nybble(&input);
    devtime.stop();

    println!("Part1 = {part1}");
    println!("Part2 = {part2}");
    println!("Total time {} us",devtime.time_in_micros().unwrap());
}