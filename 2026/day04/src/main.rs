// Fastest run day04
// HP 623 us

#![feature(portable_simd)]
use std::simd::prelude::*;

use std::fs;
use std::simd;

use devtimer::DevTime;
use devtimer::run_benchmark;

const LUT: u8x64 = Simd::from_array([
    255, 0, 0, 16, 8, 4, 0, 0, 2, 0, 0, 1, 0, 32, 0, 0,
    255, 0, 0, 16, 8, 4, 0, 0, 2, 0, 0, 1, 0, 32, 0, 0,
    255, 0, 0, 16, 8, 4, 0, 0, 2, 0, 0, 1, 0, 32, 0, 0,
    255, 0, 0, 16, 8, 4, 0, 0, 2, 0, 0, 1, 0, 32, 0, 0,
]);

#[inline(always)]
fn map_vec(bytes: u8x64) -> u8x64 {
    // Zero-cost register reinterpretation: u8x64 -> u16x32
    let words: u16x32 = u16x32::from_ne_bytes(bytes);
    
    // Single hardware vpsrlw instruction without needing an intermediate 0x7F byte mask
    let shifted_words = words >> u16x32::splat(1);
    let shifted_bytes = shifted_words.to_ne_bytes();

    // The & 15 mask cleans up any cross-byte bit bleed from the u16 shift
    let h = (bytes ^ shifted_bytes) & u8x64::splat(15);
    LUT.swizzle_dyn(h)
}

fn preprocess(src:&[u8], dst:&mut [u8])
{
    let required_len = src.len().next_multiple_of(64);
    assert!(
        dst.len() >= required_len,
        "dst must have at least {} bytes (got {})",
        required_len,
        dst.len()
    );

    let (in_chunks, in_rem) = src.as_chunks::<64>();
    let (out_chunks, _) = dst[..required_len].as_chunks_mut::<64>();

    // Process all full 64-byte chunks
    for (in_chunk, out_chunk) in in_chunks.iter().zip(out_chunks.iter_mut()) {
        let bytes = u8x64::from_array(*in_chunk);
        *out_chunk = map_vec(bytes).to_array();
    }

    if !in_rem.is_empty() {
        let pad = u8x64::splat(b'?');
        let bytes = u8x64::load_or(in_rem, pad);
        let mapped = map_vec(bytes);

        // `out_chunks.last_mut()` is guaranteed to exist when `!in_rem.is_empty()`
        *out_chunks.last_mut().unwrap() = mapped.to_array();
    }

}

fn shortest(src:&[u8]) -> usize
{
    let mut dst:Vec<u8> = vec![0;src.len()+63];
    preprocess(&src, &mut dst);
    for len in 1..src.len() {
        let mut pat:Vec<u8> = dst.get(0..len).unwrap().to_vec();
        let mut ok = true;
//        println!("{len}: {:?} {:?}", dst, pat);
        'outer: for i in (len..src.len()).step_by(len) {
            let sub = if i+len < src.len() {len} else {src.len()-i};
            for k in 0..sub {
                let p_and_d = pat[k] & dst[i+k];
                if p_and_d == 0 {
                    ok = false;
                    break 'outer;
                }
                //if s[i+k] != 255 {
                pat[k] = p_and_d;
                //}
//                println!(" {i},{k} {:?} {:?}", dst, pat);
            }
        }
        if ok {return len}
    }
    src.len()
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