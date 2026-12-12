namespace io_frame;
import std;
root struct Decoder { header: i64 = 0, seen: i64 = 0, data: u8[>..] = [], }
fn frame_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid input"; } if rc == -2 { return "frame too large"; } if rc == -3 { return "truncated"; } if rc == 0 { return "need input"; } return "ok";
}
fn read_frame(d: Decoder&, src: const u8[:], pos: i64&, eof: bool, limit: i64, out: u8[>..]&) -> i64 {
    if pos < 0 || pos > src.len || limit < 0 || limit > 65535 || d.seen < 0 || d.seen > 2 || d.header < 0 || d.header > 65535 || d.data.len > d.header { return -1; }
    var header = d.header; var seen = d.seen; var i = pos;
    while seen < 2 && i < src.len { header = header * 256 + src[i]; seen += 1; i += 1; }
    if seen == 2 && header > limit { return -2; }
    let need = header - d.data.len;
    if seen == 2 && need <= src.len - i {
        out.append(d.data); out.append(src[i..i + need]); pos = i + need; d.header = 0; d.seen = 0; d.data.resize(0); return 1;
    }
    if eof { return -3; }
    d.header = header; d.seen = seen; d.data.append(src[i..]); pos = src.len; return 0;
}
fn write_frame(data: const u8[:], out: u8[>..]&) -> bool {
    if data.len > 65535 { return false; } out.push((data.len / 256) as u8); out.push((data.len % 256) as u8); out.append(data); return true;
}
