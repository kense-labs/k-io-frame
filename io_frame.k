namespace io_frame;
import std;
root struct Decoder { header: i64 = 0, seen: i64 = 0, data: u8[>..] = [], }
inline fn frame_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid input"; } if rc == -2 { return "frame too large"; } if rc == -3 { return "truncated"; } if rc == 0 { return "need input"; } return "ok";
}
inline fn read_frame(d: Decoder&, src: const u8[:], pos: i64&, eof: bool, limit: i64, out: u8[>..]&) -> i64 {
    let p0 = pos;
    if p0 < 0 || p0 > src.len || limit < 0 || limit > 65535 || d.seen < 0 || d.seen > 2 || d.header < 0 || d.header > 65535 || d.data.len > d.header { return -1; }
    let view = src[p0..];
    var header = d.header; var seen = d.seen; var i = 0;
    while seen < 2 && i < view.len { header = (header << 8) + view[i]; seen += 1; i += 1; }
    if seen == 2 && header > limit { return -2; }
    let off = i;
    let need = header - d.data.len;
    let end = off + need;
    if seen == 2 && off >= 0 && off <= end && end <= view.len {
        out.append(d.data); out.append(view[off..end]); pos = p0 + end; d.header = 0; d.seen = 0; d.data.resize(0); return 1;
    }
    if eof { return -3; }
    if off >= 0 && off <= view.len { d.data.append(view[off..]); }
    d.header = header; d.seen = seen; pos = src.len; return 0;
}
inline fn write_frame(data: const u8[:], out: u8[>..]&) -> bool {
    if data.len > 65535 { return false; } out.push((data.len >> 8) as u8); out.push((data.len & 255) as u8); out.append(data); return true;
}
inline fn reset(d: Decoder&) { d.header = 0; d.seen = 0; d.data.resize(0); }
inline fn pending_len(d: const Decoder&) -> i64 { return d.data.len; }
inline fn is_idle(d: const Decoder&) -> bool { return d.seen == 0 && d.data.len == 0; }
inline fn encoded_len(payload_len: i64) -> i64 {
    if payload_len < 0 || payload_len > 65535 { return -1; }
    return payload_len + 2;
}
inline fn peek_frame_len(src: const u8[:]) -> i64 {
    if src.len < 2 { return -1; }
    return ((src[0] as i64) << 8) | src[1];
}
