import std;
import mem_slab from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for mask in 32 { for n in 7 {
        var p = mem_slab::Pool { .. }; assert(mem_slab::init(p, 5, 4, 5, 7));
        var slots: mem_slab::Slot[5] = [mem_slab::Slot { .. }; 5];
        for i in 5 { assert(mem_slab::alloc_slot(p, 3, slots[i]) == 0); }
        var free = -1; var old = 5;
        for i in 5 {
            if (mask & (1 << i)) != 0 {
                if free < 0 { free = i; } old -= 1; assert(mem_slab::release(p, slots[i]) == 0);
            }
        }
        var s = mem_slab::Slot { offset: 99, .. }; let ok = mem_slab::alloc_slot(p, n, s) == 0;
        var post = s.offset == 99 && p.used == old;
        if ok {
            post = s.offset == free * 8 && p.used == old + 1 && mem_slab::release(p, slots[free]) == 3 && mem_slab::release(p, s) == 0 && p.used == old;
        }
        law(k, mask != 0 && n >= 1 && n <= 5, ok, post && p.peak == 5); k += 1;
    } }
}
