// Fastest run 
// HP 

//use std::fs;
//use devtimer::DevTime;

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

    fn eval(&self, model: &z3::Model) -> (f64, f64) {
        let x = model.eval(&self.x, true).unwrap().as_f64().unwrap();
        let y = model.eval(&self.y, true).unwrap().as_f64().unwrap();
        (x, y)
    }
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

fn parse_coords(s: &str) -> (f64, f64) {
    let (x_str, y_str) = s.trim().split_once(',').unwrap();
    (x_str.parse().unwrap(), y_str.parse().unwrap())
}

fn parse_rule(line: &str, points: &mut HashMap<String, Point2D>) -> ParsedRule {
    if let Some((a_name, rest)) = line.split_once(" is at ") {
        let (x, y) = parse_coords(rest);
        let a = get_point(points, a_name);
        ParsedRule {
            raw: line.to_string(),
            expr: Bool::and(&[a.x.eq(Real::from_f64(x)), a.y.eq(Real::from_f64(y))]),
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
            expr: Bool::and(&[(&a.x * 2).eq(&b.x + &c.x), (&a.y * 2).eq(&b.y + &c.y)]),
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
            expr: Bool::and(&[a.x.eq(&b.x + dx), a.y.eq(&b.y + dy)]),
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

    let shovel_val = points["SHOVEL"].eval(&model);
    let mut x_candidates = vec![points["X"].eval(&model)];

    /*
    // Ask Z3 if there is ANY OTHER solution for X with the exact same optimal soft-rule score
    loop {
        let last = *x_candidates.last().unwrap();
        opt.assert(&Bool::or(&[
            points["X"].x.eq(Real::from_f64(last.0)).not(),
            points["X"].y.eq(Real::from_f64(last.1)).not(),
        ]));

        if opt.check(&[]) == SatResult::Sat && x_candidates.len() < 5 {
            let m = opt.get_model().unwrap();
            x_candidates.push(points["X"].eval(&m));
        } else {
            break;
        }
    }
        */

    println!("Possible optimal X coordinates: {:?}", x_candidates);

    (points["SHOVEL"].eval(&model), points["X"].eval(&model))
}

fn main() {
    let input = std::fs::read_to_string("input.txt").expect("Failed to read input.txt");
    let (shovel, x) = process(&input);
    println!("SHOVEL: {:?}", shovel);
    println!("X: {:?}", x);
}
/*
Possible optimal X coordinates: [(8616, 13916), (13567, 11179), (-645, 13917), (13565, 13915), (13566, 3518)]
SHOVEL: (13048, 18671)
X: (8616, 13916)
*/
