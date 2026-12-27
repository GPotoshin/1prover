odin-prover: $(wildcard *.odin learning/* running/*) built_in.odin-prover z3/z3.odin Makefile
	odin build . -extra-linker-flags:"-lc++" -out:odin-prover
	codesign -s - -f ./odin-prover

# Takes a lot longer to build, and loads the files three times as fast. The proofs take as long, that is mostly Z3.
.PHONY: release
release:
	odin build . -o:speed -extra-linker-flags:"-lc++" -out:odin-prover
	codesign -s - -f ./odin-prover

# Everything in test/wrong whose name ends with _wrong is false. So whatever is printed here is a bug in odin-prover. Once with everything that a proof can use,
# and once without examples: an example that is found early would hide that there is a proof too.
.PHONY: wrong
wrong: odin-prover
	@! ( ./odin-prover test/wrong -no-cache -all; ./odin-prover test/wrong -no-cache -all -without:examples; ./odin-prover test/wrong -no-cache -all -without:examples,lemmas ) | grep "_wrong  *proved"
