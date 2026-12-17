// Fastest run
// HP

//use std::fs;
use devtimer::DevTime;
use devtimer::run_benchmark;

use std::collections::HashMap;
use z3::ast::{Bool, Real};
use z3::{Optimize, SatResult};

struct Point2D {
    x: Real,
    y: Real,
}

impl Point2D {
    fn new_const(name: &str) -> Self {
        Self {
            x: Real::new_const(format!("{name}_x")),
            y: Real::new_const(format!("{name}_y")),
        }
    }

    fn eval(&self, model: &z3::Model) -> ((i64, i64), (i64, i64)) {
        let x = model.eval(&self.x, true).unwrap().as_rational().unwrap();
        let y = model.eval(&self.y, true).unwrap().as_rational().unwrap();
        (x, y)
    }
}

fn real(value: i64) -> Real {
    Real::from_rational(value, 1)
}

fn rational_as_f64((num, den): (i64, i64)) -> f64 {
    num as f64 / den as f64
}

enum RuleKind {
    Hard,
    Soft(u32),
}

struct ParsedRule {
    raw: String,
    expr: Bool,
    kind: RuleKind,
}

fn get_point<'a>(points: &'a mut HashMap<String, Point2D>, name: &str) -> &'a Point2D {
    points
        .entry(name.to_string())
        .or_insert_with(|| Point2D::new_const(name))
}

fn parse_coords(s: &str) -> (i64, i64) {
    let (x_str, y_str) = s.trim().split_once(',').unwrap();
    (x_str.parse().unwrap(), y_str.parse().unwrap())
}

fn parse_rule(line: &str, points: &mut HashMap<String, Point2D>) -> ParsedRule {
    if let Some((a_name, rest)) = line.split_once(" is at ") {
        let (x, y) = parse_coords(rest);
        let a = get_point(points, a_name);
        ParsedRule {
            raw: line.to_string(),
            expr: Bool::and(&[a.x.eq(real(x)), a.y.eq(real(y))]),
            kind: RuleKind::Hard,
        }
    } else if let Some((a_name, rest)) = line.split_once(" is between ") {
        let (b_name, c_name) = rest.split_once(" and ").unwrap();
        get_point(points, a_name);
        get_point(points, b_name);
        get_point(points, c_name);
        let (a, b, c) = (&points[a_name], &points[b_name], &points[c_name]);
        ParsedRule {
            raw: line.to_string(),
            expr: Bool::and(&[
                (&a.x * real(2)).eq(&b.x + &c.x),
                (&a.y * real(2)).eq(&b.y + &c.y),
            ]),
            kind: RuleKind::Hard,
        }
    } else if let Some((a_name, rest)) = line.split_once(" is ") {
        let (coords_str, b_name) = rest.split_once(" from ").unwrap();
        let (dx, dy) = parse_coords(coords_str);
        get_point(points, a_name);
        get_point(points, b_name);
        let (a, b) = (&points[a_name], &points[b_name]);
        ParsedRule {
            raw: line.to_string(),
            expr: Bool::and(&[a.x.eq(&b.x + real(dx)), a.y.eq(&b.y + real(dy))]),
            kind: RuleKind::Hard,
        }
    } else {
        panic!("Unrecognized line format: {line}");
    }
}

pub fn process(input: &str) -> ((f64, f64), (f64, f64)) {
    let opt = Optimize::new();
    let mut points: HashMap<String, Point2D> = HashMap::new();
    let mut soft_rules: Vec<ParsedRule> = Vec::new();

    for line in input.lines().map(str::trim).filter(|l| !l.is_empty()) {
        let rule = parse_rule(line, &mut points);
        match rule.kind {
            RuleKind::Hard => opt.assert(&rule.expr),
            RuleKind::Soft(weight) => {
                opt.assert_soft(&rule.expr, weight, None);
                soft_rules.push(rule);
            }
        }
    }

    assert_eq!(
        opt.check(&[]),
        SatResult::Sat,
        "Hard rules contain a contradiction!"
    );
    let model = opt.get_model().unwrap();

    let mut x_candidates = vec![points["X"].eval(&model)];

/*     // Ask Z3 if there is ANY OTHER solution for X with the exact same optimal soft-rule score
    loop {
        let last = *x_candidates.last().unwrap();
        opt.assert(&Bool::or(&[
            points["X"]
                .x
                .eq(Real::from_rational(last.0.0, last.0.1))
                .not(),
            points["X"]
                .y
                .eq(Real::from_rational(last.1.0, last.1.1))
                .not(),
        ]));

        if opt.check(&[]) == SatResult::Sat && x_candidates.len() < 5 {
            let m = opt.get_model().unwrap();
            x_candidates.push(points["X"].eval(&m));
        } else {
            break;
        }
    }
 
    let displayed_candidates: Vec<_> = x_candidates
        .iter()
        .map(|&(x, y)| (rational_as_f64(x), rational_as_f64(y)))
        .collect();
    println!("Possible optimal X coordinates: {:?}", displayed_candidates);
*/
    let (shovel_x, shovel_y) = points["SHOVEL"].eval(&model);
    let (x, y) = points["X"].eval(&model);
    (
        (rational_as_f64(shovel_x), rational_as_f64(shovel_y)),
        (rational_as_f64(x), rational_as_f64(y)),
    )
}

fn main() {
    let input = std::fs::read_to_string("input.txt").expect("Failed to read input.txt");

    let mut devtime = DevTime::new_simple();

    let bench_result = run_benchmark(10, |_| { process(&input); }); bench_result.print_stats();

    devtime.start();
    let (shovel, x) = process(&input);
    devtime.stop();

    println!("SHOVEL: ({}.{})", shovel.0 as i64, shovel.1 as i64);
    println!("X: ({},{})", x.0 as i64,x.1 as i64);

    println!("Total time {} us",devtime.time_in_micros().unwrap());
}

#[cfg(test)]
mod tests {
    use super::process;

    #[test]
    fn accepts_fractional_coordinates() {
        let result =
            process("A is at 0,0\nB is at 1,1\nX is between A and B\nSHOVEL is between A and B");

        assert_eq!(result, ((0.5, 0.5), (0.5, 0.5)));
    }
}
/*
Possible optimal X coordinates: [(8616, 13916), (13567, 11179), (-645, 13917), (13565, 13915), (13566, 3518)]
SHOVEL: (13048, 18671)
X: (8616, 13916)
*/
