import std;
import io_frame from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for want in 6 { for available in 6 { for limit in 6 { for eof in 2 {
        var bytes: u8[7] = [0, want as u8, 97, 98, 99, 100, 101]; var d = io_frame::Decoder { .. };
        var p = 0; var out = str("*");
        let rc = io_frame::read_frame(d, bytes[0..2 + available], p, eof == 1, limit, out);
        let success = want <= limit && want <= available;
        let waits = want <= limit && want > available && eof == 0;
        let code = if success { 1 } else { if waits { 0 } else { if want > limit { -2 } else { -3 } } };
        var expected = str("*"); if success { expected.append("abcde"[0..want]); }
        let expected_pos = if success { 2 + want } else { if waits { 2 + available } else { 0 } };
        let plen = io_frame::peek_frame_len(bytes[0..2 + available]);
        let idle_ok = io_frame::is_idle(d) == !waits;
        law(k, success, rc == 1, rc == code && p == expected_pos && out[..] == expected[..] && io_frame::pending_len(d) == (if waits { available } else { 0 }) && idle_ok && plen == want && io_frame::encoded_len(want) == want + 2); k += 1;
    } } } }
}
