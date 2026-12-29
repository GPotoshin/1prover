package main

import "base:runtime"
import "core:fmt"
import "core:mem"
import "core:mem/virtual"
import "core:os"
import "core:slice"
// gp: ok, reviewed
/*
Memory is never freed piece by piece, it goes away with its arena:

	permanent_arena          until odin-prover ends: files, logs, results
	type_arena               a fixed gigabyte of address space for the types, see below
	Package.arena            everything about one package
	context.temp_allocator   with begin_scratch() until the end of a block, or until the main process waits for the next job.
	                         So nothing that is kept can be made with fmt.tprintf.
*/

permanent_arena: virtual.Arena
permanent_allocator: runtime.Allocator

types_arena: virtual.Arena
type_arena_allocator: runtime.Allocator

@(deferred_out=destroy_arenas)
start_arenas :: proc() {
	if virtual.arena_init_growing(&permanent_arena) != nil {
		fmt.eprintln("failed to start main permanent arena")
		os.exit(1)
	}
	permanent_allocator = virtual.arena_allocator(&permanent_arena)

	if virtual.arena_init_static(&types_arena, TYPE_ARENA_BYTES, TYPE_ARENA_COMMIT) != nil {
		fmt.eprintln("failed to start type arena")
		os.exit(1)
	}
	type_arena_allocator = virtual.arena_allocator(&types_arena)
}

destroy_arenas :: proc() {
	virtual.arena_destroy(&permanent_arena)
	virtual.arena_destroy(&types_arena)
}

// Everything that is allocated with context.temp_allocator from here to the end of the block is gone after it.
@(deferred_out = end_scratch)
begin_scratch :: proc() -> runtime.Arena_Temp { return runtime.default_temp_allocator_temp_begin() }
end_scratch :: proc(scratch: runtime.Arena_Temp) { runtime.default_temp_allocator_temp_end(scratch) }

TYPE_ARENA_BYTES :: 1 << 30 // 1 GB of address space, and that is the limit: what doesn't fit doesn't exist
TYPE_ARENA_COMMIT :: 1 << 20 // how much of it a write commits before it needs more

// The types, one after another, in the order they were made. How many there are comes from what the arena says it has given out,
// because the block's own 'used' is only brought up to date when a block changes, see core:mem/virtual.
types_in_arena :: proc() -> []Type {
	if types_arena.curr_block == nil do return nil
	return slice.from_ptr(cast(^Type)types_arena.curr_block.base, int(virtual.arena_total_used(&types_arena)) / size_of(Type))
}

// A type where it stays: one after another in the arena, so that the pointer is the identity and the types can be counted. The
// check in front is only there to say what happened: 'new' would panic with nothing but a failed allocation.
add_type_to_arena :: proc(type: Type) -> ^Type {
	if virtual.arena_total_used(&types_arena) + uint(size_of(Type)) > TYPE_ARENA_BYTES {
		fmt.eprintfln("odin-prover can't keep more types: the %d MB of the arena for them are used up, after %d of them", TYPE_ARENA_BYTES >> 20, len(types_in_arena()))
		os.exit(1)
	}
	added := new(Type, type_arena_allocator)
	added^ = type
	return added
}
