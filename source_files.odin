package main

import "core:crypto/sha2"
import "core:encoding/hex"
import "core:fmt"
import "core:odin/ast"
import "core:odin/tokenizer"

Code_Token :: struct {
	text: string,
	offset, line: int,
}

// Without the comments. A new line that ends a statement is the same as a semicolon.
code_tokens :: proc(file: ^ast.File) -> []Code_Token {
	tokens: [dynamic]Code_Token
	t: tokenizer.Tokenizer
	tokenizer.init(&t, file.src, file.fullpath)
	for {
		token := tokenizer.scan(&t)
		if token.kind == .EOF do return tokens[:]
		if token.kind == .Comment || token.kind == .File_Tag do continue
		append(&tokens, Code_Token{";" if token.kind == .Semicolon else token.text, token.pos.offset, token.pos.line})
	}
}

// Of each text also the length, so that the next one can't be mistaken for a part of it.
hash_of :: proc(texts: ..string) -> string {
	h: sha2.Context_256
	sha2.init_256(&h)
	for text in texts {
		buffer: [32]byte
		sha2.update(&h, transmute([]byte)fmt.bprintf(buffer[:], "%d:", len(text)))
		sha2.update(&h, transmute([]byte)text)
	}
	digest: [sha2.DIGEST_SIZE_256]byte
	sha2.final(&h, digest[:])
	text, _ := hex.encode(digest[:], context.allocator)
	return string(text)
}

tokens_between :: proc(tokens: []Code_Token, from, to: int) -> []Code_Token {
	first_from :: proc(tokens: []Code_Token, offset: int) -> int {
		low, high := 0, len(tokens)
		for low < high {
			middle := (low + high) / 2
			if tokens[middle].offset < offset do low = middle + 1
			else do high = middle
		}
		return low
	}
	start := first_from(tokens, from)
	return tokens[start:max(start, first_from(tokens, to))]
}

hash_of_code :: proc(tokens: []Code_Token, from, to: int) -> string {
	texts: [dynamic]string
	for token in tokens_between(tokens, from, to) do append(&texts, token.text)
	return hash_of(..texts[:])[:16]
}

hash_of_line :: proc(tokens: []Code_Token, line: int) -> string {
	from, to := -1, -1
	for token in tokens do if token.line == line && token.text != ";" {
		if from < 0 do from = token.offset
		to = token.offset + 1
	}
	return "" if from < 0 else hash_of_code(tokens, from, to)
}

hash_of_procedure :: proc(tokens: []Code_Token, theorem: ^Theorem) -> string {
	return hash_of_code(tokens, theorem.offset, theorem.lit.end.offset)
}
