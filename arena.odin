package main

import "base:runtime"
import "core:fmt"
import "core:mem/virtual"
import "core:os"
import "core:reflect"
import "core:slice"
import "core:strings"
// gp: ok, reviewed
/*
Memory is never freed piece by piece, it goes away with its arena:

	permanent_arena          until 1prover ends: files, logs, results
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

// Whatever may be taken back works on slots and elements of its own, so the copy that was made before stays as it was. A map is only a
// pointer to its slots and a count, so without this what was added would still be in there, but not counted. And an array that is cut and
// filled again would have the new elements in the old one.
own_storage :: proc(place: rawptr, type: typeid) {
	#partial switch info in reflect.type_info_base(type_info_of(type)).variant {
	case ^runtime.Type_Info_Struct:
		for i in 0..<info.field_count do own_storage(rawptr(uintptr(place) + info.offsets[i]), info.types[i].id)
	case ^runtime.Type_Info_Map:
		slots := (^runtime.Raw_Map)(place)
		if slots.data == 0 do return
		own, error := runtime.map_alloc_dynamic(info.map_info, runtime.map_log2_cap(slots^), context.allocator)
		if error != nil do panic("out of memory")
		runtime.map_rehash_dynamic(slots^, &own, info.map_info)
		own.len = slots.len
		slots^ = own
	case runtime.Type_Info_Dynamic_Array:
		elements := (^runtime.Raw_Dynamic_Array)(place)
		if elements.len == 0 do return
		own, error := runtime.mem_alloc_bytes(elements.len * info.elem_size, info.elem.align, context.allocator)
		if error != nil do panic("out of memory")
		runtime.mem_copy(raw_data(own), elements.data, len(own))
		elements^ = {raw_data(own), elements.len, elements.len, context.allocator}
	}
}

// The same for strings and slices, so that a report can outlive what it is about.
own_strings :: proc(place: rawptr, type: typeid, allocator: runtime.Allocator) {
	#partial switch info in reflect.type_info_base(type_info_of(type)).variant {
	case runtime.Type_Info_String:
		text := (^string)(place)
		text^ = strings.clone(text^, allocator)
	case runtime.Type_Info_Struct:
		for i in 0..<info.field_count do own_strings(rawptr(uintptr(place) + info.offsets[i]), info.types[i].id, allocator)
	case runtime.Type_Info_Slice:
		all := (^runtime.Raw_Slice)(place)
		if all.len == 0 do return
		own, error := runtime.mem_alloc_bytes(all.len * info.elem_size, info.elem.align, allocator)
		if error != nil do panic("out of memory")
		runtime.mem_copy(raw_data(own), all.data, len(own))
		all.data = raw_data(own)
		for i in 0..<all.len do own_strings(rawptr(uintptr(all.data) + uintptr(i * info.elem_size)), info.elem.id, allocator)
	}
}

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
		fmt.eprintfln("1prover can't keep more types: the %d MB of the arena for them are used up, after %d of them", TYPE_ARENA_BYTES >> 20, len(types_in_arena()))
		os.exit(1)
	}
	added := new(Type, type_arena_allocator)
	added^ = type
	return added
}
