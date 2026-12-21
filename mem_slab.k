namespace mem_slab;
import std;
struct Slot { pool: i64 = 0, index: i64 = 0, generation: i64 = 0, offset: i64 = 0, size: i64 = 0 }
struct Pool {
    id:          i64     = 0, width: i64 = 0, stride: i64 = 0, capacity: i64 = 0, used: i64 = 0, peak: i64 = 0,
    generations: i64[64] = [0; 64], sizes: i64[64] = [0; 64], data: u8[4096] = [0; 4096],
}
inline fn init(p: Pool&, width: i64, alignment: i64, count: i64, id: i64) -> bool {
    if p.id != 0 || id <= 0 || width < 1 || width > 4096 || count < 1 || count > 64 { return false; }
    if alignment < 1 || alignment > 4096 || (alignment & (alignment - 1)) != 0 { return false; }
    let stride = (width + alignment - 1) / alignment * alignment;
    if stride * count > 4096 { return false; }
    p = Pool { id: id, width: width, stride: stride, capacity: count, .. }; return true;
}
inline fn slab_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid size"; } if rc == 2 { return "exhausted"; } return "stale slot";
}
fn alloc_slot(p: Pool&, n: i64, out: Slot&) -> i64 {
    if n < 1 || n > p.width { return 1; }
    for i in p.capacity {
        if p.sizes[i] != 0 || p.generations[i] == 9223372036854775807 { continue; }
        p.generations[i] += 1; p.sizes[i] = n; p.used += 1; p.peak = max(p.peak, p.used);
        out = Slot { p.id, i, p.generations[i], i * p.stride, n }; return 0;
    }
    return 2;
}
fn valid(p: const Pool&, s: Slot) -> bool {
    return p.id == s.pool && s.index >= 0 && s.index < p.capacity && s.generation == p.generations[s.index] && s.offset == s.index * p.stride && s.size > 0 && s.size == p.sizes[s.index];
}
fn read(p: const Pool&, s: Slot, out: u8[>..]&) -> bool {
    if !valid(p, s) { return false; } out.append(p.data[s.offset..s.offset + s.size]); return true;
}
fn write(p: Pool&, s: Slot, bytes: const u8[:]) -> bool {
    if !valid(p, s) || bytes.len != s.size { return false; }
    for i in s.size { p.data[s.offset + i] = bytes[i]; } return true;
}
fn release(p: Pool&, s: Slot) -> i64 {
    if !valid(p, s) { return 3; }
    for i in s.size { p.data[s.offset + i] = 0; }
    p.sizes[s.index] = 0; p.used -= 1; return 0;
}
