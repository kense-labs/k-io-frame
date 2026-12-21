import std;
import io_frame from "..";
fn main() {
    let inputs = ["", "A\0B", "K"]; var wire = str("");
    for part in inputs { assert(io_frame::write_frame(part, wire)); }
    assert(wire[..] == "\0\0\0\x03A\0B\0\x01K");
    for mask in 512 {
        var d = io_frame::Decoder { .. }; var n = 0; var start = 0;
        for j in wire.len {
            if j + 1 < wire.len && (mask & (1 << j)) == 0 { continue; }
            var pos = 0; var out = str("");
            assert(io_frame::read_frame(d, "", pos, false, 3, out) == 0);
            let chunk = wire[start..j + 1];
            while pos < chunk.len {
                let rc = io_frame::read_frame(d, chunk, pos, j + 1 == wire.len, 3, out);
                if rc == 0 { break; }
                assert(rc == 1 && n < 3 && out[..] == inputs[n]); n += 1; out.resize(0);
            }
            assert(pos == chunk.len && d.data.len <= 3); start = j + 1;
        }
        assert(n == 3 && d.data.len == 0 && d.seen == 0);
    }
    var d = io_frame::Decoder { .. }; var pos = 0; var out = str("!");
    assert(io_frame::read_frame(d, "\0\x03a", pos, false, 3, out) == 0); pos = 0;
    assert(io_frame::frame_diagnostic(io_frame::read_frame(d, "bcZ", pos, true, 2, out)) == "frame too large" && d.data[..] == "a" && pos == 0);
    assert(io_frame::read_frame(d, "b", pos, true, 3, out) == -3 && out[..] == "!");
    assert(io_frame::read_frame(d, "bcZ", pos, true, 3, out) == 1 && out[..] == "!abc" && pos == 2);
    assert(io_frame::is_idle(d) && io_frame::pending_len(d) == 0);
    assert(io_frame::encoded_len(3) == 5 && io_frame::encoded_len(65536) == -1);
    assert(io_frame::peek_frame_len("\x01\x02") == 258 && io_frame::peek_frame_len("\x01") == -1);
    pos = 0;
    assert(io_frame::read_frame(d, "\0\x04ab", pos, false, 4, out) == 0 && !io_frame::is_idle(d) && io_frame::pending_len(d) == 2);
    io_frame::reset(d);
    assert(io_frame::is_idle(d) && io_frame::pending_len(d) == 0);
    print("E2E OK");
}
