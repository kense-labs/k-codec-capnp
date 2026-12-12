import std;
import codec_capnp from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for size in 1..6 { for data in 4 { for pointers in 3 { for gap in 3 {
        var s = str("\x00\x00\x00\x00"); s.push(size as u8); s.append("\x00\x00\x00"); s.push((gap * 4) as u8); s.append("\x00\x00\x00"); s.push(data as u8); s.push(0); s.push(pointers as u8); s.push(0); for j in 1..size { s.append("12345678"); }
        var v = codec_capnp::Layout { start: 99, .. }; var off = 0; let rc = codec_capnp::read_struct(s, v, off);
        let valid = 1 + gap + data + pointers <= size;
        let ok = if valid { v.start == 16 + gap * 8 && v.pointers == v.start + data * 8 && v.stop == v.pointers + pointers * 8 && v.end == s.len } else { rc == 2 && v.start == 99 && off == 8 };
        law(k, valid, rc == 0, ok); k += 1;
    } } } }
}
