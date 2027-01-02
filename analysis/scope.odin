package analysis

import "../lexing"
import "../parsing"
import "core:mem"

Analyzed_Type :: union {
	^Struct,
}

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

define_type :: proc(state: ^State, type: Type) {
	identifier := get_type_identifier(type)
	key := identifier.source
	original, duplicate := state.current_scope.types[key]
	if duplicate {
		err := Duplicate_Identifier_Error {
			original  = get_type_identifier(original),
			duplicate = identifier,
		}
		error(state, err)
		return
	}
	switch type in type {
	case Non_Analyzed_Type:
		state.current_scope.non_analyzed_types[key] = type
	case Analyzed_Type:
		delete_key(&state.current_scope.non_analyzed_types, key)
	}
	state.current_scope.types[key] = type
}

get_type_identifier :: proc(type: Type) -> ^lexing.Token {
	switch type in type {
	case Non_Analyzed_Type:
		switch type in type {
		case ^parsing.Struct:
			return type.identifier
		}
	case Analyzed_Type:
		switch type in type {
		case ^Struct:
			return type.ast.identifier
		}
	}
	panic("unreachable")
}

get_analyzed_type :: proc(state: ^State, name: string) -> (Analyzed_Type, bool) {
	type, ok := state.current_scope.types[name]
	if !ok do return nil, false
	switch type in type {
	case Analyzed_Type:
		return type, true
	case Non_Analyzed_Type:
		analyzed_type := analyze_non_analyzed_type(state, type)
		define_type(state, analyzed_type)
		return analyzed_type, true
	}
	panic("unreachable")
}

analyze_non_analyzed_type :: proc(state: ^State, type: Non_Analyzed_Type) -> Analyzed_Type {
	switch type in type {
	case ^parsing.Struct:
		return analyze_struct(state, type)
	}
	panic("unreachable")
}
