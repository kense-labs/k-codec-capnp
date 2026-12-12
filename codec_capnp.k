namespace codec_capnp;
import std;
import .internal.text_utf8;
struct Layout { start: i64 = 0, pointers: i64 = 0, stop: i64 = 0, base: i64 = 0, end: i64 = 0 }
struct Slice { start: i64 = 0, stop: i64 = 0 }
fn capnp_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "short read"; } if rc == 2 { return "invalid pointer"; } if rc == 3 { return "invalid frame"; } if rc == 4 { return "unsupported pointer"; } if rc == 5 { return "invalid text"; } return "invalid field"; }
fn word(s: const u8[:], p: i64) -> i64 {
    var v = 0; for i in 4 { v |= (s[p + i] as i64) << (8 * i); } return v;
}
fn target(p: i64, w: i64) -> i64 { var rel = w >> 2; if rel >= 536870912 { rel -= 1073741824; } return p + 8 + 8 * rel; }
fn read_struct(s: const u8[:], out: Layout&, off: i64&) -> i64 {
    off = 0; if s.len < 8 { return 1; }
    let count = word(s, 0) + 1; let header = ((count + 2) / 2) * 8;
    if header > s.len { return 1; } var base = header; var end = header; var pos = header; var seg = 0;
    let size = word(s, 4) * 8; if size == 0 { return 3; } if size > s.len - header { return 1; }
    let root = word(s, pos);
    if (root & 3) == 2 {
        if (root & 4) != 0 { return 4; } seg = word(s, pos + 4); if seg >= count { return 2; }
    }
    var cursor = header;
    for j in count {
        off = 4 + 4 * j; let bytes = word(s, off) * 8; if bytes > s.len - cursor { return 1; }
        if j == seg { base = cursor; end = cursor + bytes; } cursor += bytes;
    }
    if cursor != s.len { return 3; }
    if (root & 3) == 2 { pos = base + (root >> 3) * 8; if pos > end - 8 { return 2; } }
    off = pos; let a = word(s, pos); let b = word(s, pos + 4); if (a & 3) != 0 { return 4; }
    let first = target(pos, a); let ptr = first + 8 * (b & 65535); let stop = ptr + 8 * (b >> 16);
    if first < base || stop > end || (first < pos + 8 && stop > pos && first != stop) { return 2; }
    out = Layout { start: first, pointers: ptr, stop: stop, base: base, end: end }; return 0;
}
fn valid(s: const u8[:], v: Layout) -> bool { return v.base >= 0 && v.base <= v.start && v.start <= v.pointers && v.pointers <= v.stop && v.stop <= v.end && v.end <= s.len; }
fn scalar(s: const u8[:], v: Layout, byte: i64, width: i64, mask: u64, out: u64&) -> i64 {
    if !valid(s, v) || byte < 0 || (width != 1 && width != 2 && width != 4 && width != 8) || byte % width != 0 { return 6; }
    var bits = mask;
    if byte <= v.pointers - v.start - width { for j in width { bits ^= (s[v.start + byte + j] as u64) << (8 * j); } }
    out = bits; return 0;
}
fn text_field(s: const u8[:], v: Layout, index: i64, out: Slice&) -> i64 {
    if !valid(s, v) || index < 0 { return 6; }
    if index >= (v.stop - v.pointers) / 8 { out = Slice { .. }; return 0; }
    let p = v.pointers + 8 * index; let a = word(s, p); let b = word(s, p + 4);
    if a == 0 && b == 0 { out = Slice { .. }; return 0; }
    if (a & 3) != 1 || (b & 7) != 2 { return 4; }
    let first = target(p, a); let len = b >> 3;
    if first < v.base || len == 0 || first > v.end - len { return 2; }
    let last = first + len - 1; if s[last] != 0 || !text_utf8::valid(s[first..last]) { return 5; }
    out = Slice { start: first, stop: last }; return 0;
}
