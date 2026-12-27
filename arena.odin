package main

import "base:runtime"
import "core:mem/virtual"

/*
Memory is never freed piece by piece, it goes away with its arena:

	permanent_arena          until odin-prover ends: files, types, logs, results
	Package.arena            everything about one package
	context.temp_allocator   with begin_scratch() until the end of a block, or until the main process waits for the next job.
	                         So nothing that is kept can be made with fmt.tprintf.
*/

permanent_arena: virtual.Arena
permanent_allocator: runtime.Allocator

start_arenas :: proc() {
	if virtual.arena_init_growing(&permanent_arena) != nil do panic("out of memory")
	permanent_allocator = virtual.arena_allocator(&permanent_arena)
}

// Everything that is allocated with context.temp_allocator from here to the end of the block is gone after it.
@(deferred_out = end_scratch)
begin_scratch :: proc() -> runtime.Arena_Temp { return runtime.default_temp_allocator_temp_begin() }
end_scratch :: proc(scratch: runtime.Arena_Temp) { runtime.default_temp_allocator_temp_end(scratch) }
