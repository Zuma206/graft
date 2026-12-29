package analyzer

import "../lexing"
import "../parsing"
import "core:mem"

Analyzer :: struct {
	arena_allocator: mem.Allocator,
	current_scope:   ^Scope,
	errors:          [dynamic]Error,
}

Error :: union {
	Duplicate_Identifier_Error,
}

analyzer_make :: proc(arena_allocator: mem.Allocator) -> Analyzer {
	return {
		arena_allocator = arena_allocator,
		current_scope = scope_make(arena_allocator, nil),
		errors = make([dynamic]Error, arena_allocator),
	}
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
	non_analyzed_types: map[string]Non_Analyzed_Type,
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
	original:  ^lexing.Token,
	duplicate: ^lexing.Token,
}

define_type :: proc(a: ^Analyzer, type: Type) {
	identifier := get_type_identifier(type)
	key := identifier.source
	original, duplicate := a.current_scope.types[key]
	if duplicate {
		err := Duplicate_Identifier_Error {
			original  = get_type_identifier(original),
			duplicate = identifier,
		}
		append(&a.errors, err)
		return
	}
	switch type in type {
	case Non_Analyzed_Type:
		a.current_scope.non_analyzed_types[key] = type
	case Analyzed_Type:
		delete_key(&a.current_scope.non_analyzed_types, key)
	}
	a.current_scope.types[key] = type
}

get_type_identifier :: proc(type: Type) -> ^lexing.Token {
	switch type in type {
	case Non_Analyzed_Type:
		switch type in type {
		case ^parsing.Struct:
			return type.identifier
		}
	case Analyzed_Type:
		switch type in type {}
	}
	panic("unreachable")
}
