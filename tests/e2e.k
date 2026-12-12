import std;
import mem_slab from "..";
fn main() {
    var pool = mem_slab::Pool { .. }; assert(!mem_slab::init(pool, 7, 3, 3, 1));
    assert(mem_slab::init(pool, 7, 8, 3, 1));
    var a = mem_slab::Slot { .. }; var b = mem_slab::Slot { .. }; var c = mem_slab::Slot { .. };
    assert(mem_slab::alloc_slot(pool, 0, a) == 1);
    assert(mem_slab::alloc_slot(pool, 7, a) == 0 && mem_slab::write(pool, a, "abcdefg"));
    assert(mem_slab::alloc_slot(pool, 2, b) == 0 && b.offset == 8);
    assert(mem_slab::alloc_slot(pool, 6, c) == 0 && c.offset == 16);
    assert(mem_slab::slab_diagnostic(mem_slab::alloc_slot(pool, 1, a)) == "exhausted");
    assert(mem_slab::release(pool, b) == 0 && mem_slab::release(pool, b) == 3);
    assert(mem_slab::alloc_slot(pool, 2, c) == 0 && c.offset == b.offset);
    assert(!mem_slab::write(pool, b, "ab") && mem_slab::release(pool, b) == 3);
    var out = str(""); assert(mem_slab::read(pool, c, out) && out[..] == "\0\0");
    out.clear(); assert(mem_slab::read(pool, a, out) && out[..] == "abcdefg" && pool.peak == 3);
    var other = mem_slab::Pool { .. }; assert(mem_slab::init(other, 7, 8, 3, 2) && !mem_slab::read(other, a, out));
    print("E2E OK");
}
