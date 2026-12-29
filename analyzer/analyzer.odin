package analyzer

import "core:mem"

Analyzer :: struct {
	arena_allocator: mem.Allocator,
	current_scope:   ^Scope,
}

analyzer_make :: proc(arena_allocator: mem.Allocator) -> Analyzer {
	return {arena_allocator = arena_allocator, current_scope = scope_make(arena_allocator, nil)}
}

Type :: union {}

Scope :: struct {
	parent_scope: ^Scope,
	types:        map[string]Type,
}

scope_make :: proc(arena_allocator: mem.Allocator, parent_scope: ^Scope) -> ^Scope {
	scope := new(Scope, arena_allocator)
	scope.types = make(map[string]Type, arena_allocator)
	scope.parent_scope = parent_scope
	return scope
}
