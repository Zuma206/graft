package analyzer

import "../lexing"
import "../parsing"
import "core:mem"

Analyzer :: struct {
	arena_allocator: mem.Allocator,
	current_scope:   ^Scope,
}

analyzer_make :: proc(arena_allocator: mem.Allocator) -> Analyzer {
	return {arena_allocator = arena_allocator, current_scope = scope_make(arena_allocator, nil)}
}

Analyzed_Type :: union {}

Non_Analyzed_Type :: union {
	^parsing.Struct,
}

Type :: union {
	Non_Analyzed_Type,
	Analyzed_Type,
}

Scope :: struct {
	non_analyzed_types: map[string]struct{},
	types:              map[string]Type,
	parent_scope:       ^Scope,
}

@(require_results)
scope_make :: proc(arena_allocator: mem.Allocator, parent_scope: ^Scope) -> ^Scope {
	scope := new(Scope, arena_allocator)
	scope.types = make(map[string]Type, arena_allocator)
	scope.parent_scope = parent_scope
	return scope
}

Duplicate_Identifier_Error :: struct {
	identifier: ^lexing.Token,
}

Error :: union {
	Duplicate_Identifier_Error,
}

@(require_results)
define_type :: proc(a: ^Analyzer, identifier: ^lexing.Token, type: Type) -> Error {
	key := identifier.source
	_, duplicate := a.current_scope.types[key]
	if duplicate do return Duplicate_Identifier_Error{identifier = identifier}
	switch type in type {
	case Non_Analyzed_Type:
		a.current_scope.non_analyzed_types[key] = {}
		return nil
	case Analyzed_Type:
		delete_key(&a.current_scope.non_analyzed_types, key)
	}
	a.current_scope.types[key] = type
	return nil
}
