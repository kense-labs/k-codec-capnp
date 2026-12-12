import std;
import codec_capnp from "..";
fn main() {
    // pycapnp 2.2.4 struct R { id @0 :Int32; ok @1 :Bool; title @2 :Text; }
    let s = "\x00\x00\x00\x00\x04\x00\x00\x00\x00\x00\x00\x00\x01\x00\x01\x00\xd4\xfe\xff\xff\x01\x00\x00\x00\x01\x00\x00\x00\x22\x00\x00\x00\xe8\x8c\xb6\x00\x00\x00\x00\x00"; let empty = "\x00\x00\x00\x00\x01\x00\x00\x00\xfc\xff\xff\xff\x00\x00\x00\x00";
    var v = codec_capnp::Layout { .. }; var off = 0; var bits: u64 = 0; var text = codec_capnp::Slice { .. };
    assert(codec_capnp::read_struct(empty, v, off) == 0 && v.start == v.stop);
    assert(codec_capnp::scalar(empty, v, 0, 4, 42, bits) == 0 && bits == 42);
    assert(codec_capnp::read_struct(s, v, off) == 0 && codec_capnp::scalar(s, v, 0, 4, 0, bits) == 0 && bits == 4294966996);
    assert(codec_capnp::text_field(s, v, 0, text) == 0 && s[text.start..text.stop] == "茶");
    assert(codec_capnp::text_field(s, v, 5, text) == 0 && text.stop == 0);
    for i in s.len { assert(codec_capnp::read_struct(s[0..i], v, off) != 0 && v.start == 16 && off <= i); }
    var bad = str(s); bad[35] = 1; assert(codec_capnp::capnp_diagnostic(codec_capnp::text_field(bad, v, 0, text)) == "invalid text");
    let far = "\x01\x00\x00\x00\x01\x00\x00\x00\x02\x00\x00\x00\x00\x00\x00\x00\x02\x00\x00\x00\x01\x00\x00\x00\x00\x00\x00\x00\x01\x00\x00\x00abcdefgh";
    assert(codec_capnp::read_struct(far, v, off) == 0 && v.start == 32 && v.stop == 40);
    assert(codec_capnp::read_struct(s, v, off) == 0 && codec_capnp::text_field(s, v, 0, text) == 0 && text.start == 32); print("E2E OK");
}
