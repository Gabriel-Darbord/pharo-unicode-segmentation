//! Reads the strings that UnicodeImplementationComparison wrote, and prints the
//! boundaries that the crate unicode-segmentation finds in each of them. The
//! crate has no line breaks: leave out the lines that begin with L.
//! See docs/testing.md.

use std::io::{self, BufRead, BufWriter, Write};
use unicode_segmentation::UnicodeSegmentation;

fn main() -> io::Result<()> {
    let mut out = BufWriter::new(io::stdout().lock());
    for line in io::stdin().lock().lines() {
        let line = line?;
        let mut fields = line.split_whitespace();
        let kind = fields.next().expect("a kind");
        let text: String = fields
            .map(|field| char::from_u32(u32::from_str_radix(field, 16).unwrap()).unwrap())
            .collect();
        let segments: Vec<&str> = match kind {
            "G" => text.graphemes(true).collect(),
            "W" => text.split_word_bounds().collect(),
            "S" => text.split_sentence_bounds().collect(),
            _ => panic!("unknown kind {kind}"),
        };
        let mut index = 1;
        let mut found = Vec::new();
        for segment in segments {
            index += segment.chars().count();
            found.push(index.to_string());
        }
        writeln!(out, "{}", found.join(" "))?;
    }
    Ok(())
}
