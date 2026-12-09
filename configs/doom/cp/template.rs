#![allow(unused_imports, dead_code)]
use std::collections::*;
use std::io::{self, BufWriter, Read, Write};

const MOD: u64 = 1_000_000_007;

struct Scanner<'a> {
    it: std::str::SplitAsciiWhitespace<'a>,
}

impl<'a> Scanner<'a> {
    fn next<T: std::str::FromStr>(&mut self) -> T {
        self.it.next().unwrap().parse().ok().unwrap()
    }
}

fn solve<W: Write>(sc: &mut Scanner, out: &mut W) {
    let _ = (sc, out);
}

fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    let mut sc = Scanner { it: input.split_ascii_whitespace() };
    let mut out = BufWriter::new(io::stdout().lock());
    let t = 1;
    // let t: usize = sc.next();
    for _ in 0..t {
        solve(&mut sc, &mut out);
    }
}
